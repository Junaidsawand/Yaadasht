import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:yaadasht_app/app/app.dart';
import 'package:yaadasht_app/core/database/app_database.dart';
import 'package:yaadasht_app/core/providers/app_providers.dart';

void main() {
  setUpAll(() {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  });

  Future<({AppDatabase db, SharedPreferences prefs})> createTestEnv([
    Map<String, Object> initialPrefs = const {},
  ]) async {
    SharedPreferences.setMockInitialValues(initialPrefs);
    final prefs = await SharedPreferences.getInstance();
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    return (db: db, prefs: prefs);
  }

  Widget buildApp(AppDatabase db, SharedPreferences prefs) {
    return ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        appDatabaseProvider.overrideWithValue(db),
      ],
      child: const YaadashtApp(),
    );
  }

  Future<void> scrollAndTap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    final center = tester.getCenter(finder);
    if (center.dy > 560) {
      final scrollables = find.byType(SingleChildScrollView);
      if (scrollables.evaluate().isNotEmpty) {
        await tester.drag(scrollables.first, const Offset(0, -250));
        await tester.pumpAndSettle();
      }
    }
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Future<void> unmountAndFlushDriftTimers(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 10));
  }

  testWidgets('onboarding, language switching (en/ur/sd RTL), and navigation', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final env = await createTestEnv();
    addTearDown(env.db.close);

    await tester.pumpWidget(buildApp(env.db, env.prefs));
    await tester.pumpAndSettle();

    // Starts on Onboarding in English LTR.
    expect(find.text('Welcome to Yaadasht'), findsOneWidget);

    // Switch to Sindhi and verify RTL + localized text.
    await scrollAndTap(tester, find.text('سنڌي (Sindhi)'));
    expect(find.text('يادداشت ۾ ڀليڪار'), findsOneWidget);
    expect(
      tester.widgetList<Directionality>(find.byType(Directionality)).any(
        (d) => d.textDirection == TextDirection.rtl,
      ),
      isTrue,
    );

    // Switch to Urdu and verify persistence.
    await scrollAndTap(tester, find.text('اردو (Urdu)'));
    expect(find.text('یادداشت میں خوش آمدید'), findsOneWidget);
    expect(env.prefs.getString(PrefKeys.localeCode), 'ur');

    // Switch back to English and continue to dashboard.
    await scrollAndTap(tester, find.text('English'));
    await scrollAndTap(tester, find.text('Get Started'));

    // Dashboard shows empty active profile prompt.
    expect(find.text('No profile selected'), findsOneWidget);

    // Navigate to Assessments (upcoming notice) and back.
    await scrollAndTap(tester, find.text('Cognitive Activities'));
    expect(find.text('Assessment Categories'), findsOneWidget);
    expect(find.text('Memory'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    // Navigate to History, Reports, and Settings.
    await scrollAndTap(tester, find.text('Assessment History'));
    expect(find.text('No Completed Sessions Yet'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    await scrollAndTap(tester, find.text('PDF Reports'));
    expect(find.text('Offline Reports'), findsOneWidget);
    expect(find.text('No profile selected'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.settings_outlined));
    await tester.pumpAndSettle();
    expect(find.text('Settings & Privacy'), findsOneWidget);

    await unmountAndFlushDriftTimers(tester);
  });

  testWidgets(
    'profile validation, creation, edit, restart persistence, and deletion',
    (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final env = await createTestEnv({PrefKeys.onboardingDone: true});
      addTearDown(env.db.close);

      await tester.pumpWidget(buildApp(env.db, env.prefs));
      await tester.pumpAndSettle();

      // Open Profiles from empty active profile banner.
      await scrollAndTap(tester, find.text('Profiles'));
      expect(find.text('No Local Profiles Yet'), findsOneWidget);

      // Tap Create Profile.
      await scrollAndTap(tester, find.text('Create Profile').first);

      // Trigger validation error on empty name.
      await scrollAndTap(tester, find.text('Save'));
      expect(
        find.text('Please enter a name (at least 2 characters).'),
        findsOneWidget,
      );

      // Enter valid name and save.
      await tester.enterText(find.byType(TextFormField), 'Sajjad Ali');
      await scrollAndTap(tester, find.text('Save'));

      expect(find.text('Sajjad Ali'), findsOneWidget);
      expect(find.text('Active'), findsOneWidget);

      // Edit profile name.
      await scrollAndTap(tester, find.text('Edit'));
      await tester.enterText(find.byType(TextFormField), 'Sajjad Ali Shah');
      await scrollAndTap(tester, find.text('Save'));
      expect(find.text('Sajjad Ali Shah'), findsOneWidget);

      // Simulate app restart with same DB + SharedPreferences.
      await unmountAndFlushDriftTimers(tester);
      await tester.pumpWidget(buildApp(env.db, env.prefs));
      await tester.pumpAndSettle();

      // Dashboard greets active profile after restart.
      expect(find.text('Welcome, Sajjad Ali Shah'), findsOneWidget);

      // Go to Profiles and delete with confirmation.
      await scrollAndTap(tester, find.text('Switch Profile'));
      await scrollAndTap(tester, find.text('Delete'));
      expect(find.text('Delete Profile?'), findsOneWidget);

      // Confirm delete inside dialog.
      await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
      await tester.pumpAndSettle();

      expect(find.text('No Local Profiles Yet'), findsOneWidget);
      expect(env.prefs.getString(PrefKeys.activeProfileId), isNull);

      await unmountAndFlushDriftTimers(tester);
    },
  );
}
