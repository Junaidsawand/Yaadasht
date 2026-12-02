import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:yaadasht_app/app/app.dart';
import 'package:yaadasht_app/core/database/app_database.dart';
import 'package:yaadasht_app/core/database/assessment_repository.dart';
import 'package:yaadasht_app/core/database/profile_repository.dart';
import 'package:yaadasht_app/core/providers/app_providers.dart';
import 'package:yaadasht_app/features/assessments/memory/memory_trial_generator.dart';

void main() {
  setUpAll(() {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  });

  Future<({AppDatabase db, SharedPreferences prefs})> setupProfileEnv() async {
    SharedPreferences.setMockInitialValues({
      PrefKeys.onboardingDone: true,
      PrefKeys.activeProfileId: 'p-rec',
      PrefKeys.localeCode: 'en',
    });
    final prefs = await SharedPreferences.getInstance();
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    await ProfileRepository(db).createProfile(
      id: 'p-rec',
      displayName: 'Akram',
      role: 'older_adult',
      ageBracket: '70_79',
      preferredLocale: 'en',
      largeTextEnabled: false,
    );
    return (db: db, prefs: prefs);
  }

  Widget buildApp(AppDatabase db, SharedPreferences prefs, int seed) {
    return ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        appDatabaseProvider.overrideWithValue(db),
        trialSeedFactoryProvider.overrideWithValue(() => seed),
      ],
      child: const YaadashtApp(),
    );
  }

  Future<void> unmountFlush(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 20));
  }

  testWidgets(
    'pause hides stimulus, crash mid-trial 3 resumes at step 3, and completes without duplicates',
    (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      const seed = 202;
      final plan = MemoryTrialGenerator.generatePairMatchPlan(seed);
      final env = await setupProfileEnv();
      addTearDown(env.db.close);

      await tester.pumpWidget(buildApp(env.db, env.prefs, seed));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Cognitive Activities'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Visual Pair Association'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Cup'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Begin Activity'));
      await tester.pumpAndSettle();

      // Complete trials 0 and 1.
      for (var i = 0; i < 2; i++) {
        final t = plan.trials[i];
        await tester.pump(Duration(milliseconds: (t.payload['studyMs'] as int) + 50));
        await tester.pumpAndSettle();
        await tester.tap(
          find.byKey(ValueKey('pair_slot_${t.payload['targetSlotIndex']}')),
        );
        await tester.pumpAndSettle();
      }

      // Now on Step 3 of 6 (unfinished trial 2): pause and verify overlay hides board.
      expect(find.text('Step 3 of 6'), findsOneWidget);
      await tester.tap(find.text('Pause'));
      await tester.pumpAndSettle();
      expect(find.text('Activity Paused'), findsOneWidget);
      expect(find.byKey(const ValueKey('pair_slot_0')), findsNothing);

      // Simulate app restart/crash while paused on unfinished trial 3.
      await unmountFlush(tester);
      await tester.pumpWidget(buildApp(env.db, env.prefs, seed));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Cognitive Activities'));
      await tester.pumpAndSettle();

      // Recovery banner shows 2 of 6 saved.
      expect(find.text('Unfinished Activity Found'), findsOneWidget);
      expect(find.textContaining('2 of 6 steps saved'), findsOneWidget);

      // Tap Resume -> restarts at Step 3 of 6.
      await tester.tap(find.text('Resume'));
      await tester.pumpAndSettle();
      expect(find.text('Step 3 of 6'), findsOneWidget);

      // Complete remaining trials 2..5.
      for (var i = 2; i < plan.trials.length; i++) {
        final t = plan.trials[i];
        await tester.pump(Duration(milliseconds: (t.payload['studyMs'] as int) + 50));
        await tester.pumpAndSettle();
        await tester.tap(
          find.byKey(ValueKey('pair_slot_${t.payload['targetSlotIndex']}')),
        );
        await tester.pumpAndSettle();
      }

      expect(find.text('Activity Complete'), findsOneWidget);
      expect(find.text('100.0%'), findsOneWidget);

      // Verify exact 6 responses in SQLite with zero duplicates.
      final repo = AssessmentRepository(env.db);
      final sessions = await env.db.select(env.db.assessmentSessions).get();
      expect(sessions.length, 1);
      final responses = await repo.getSessionResponses(sessions.first.id);
      expect(responses.length, 6);

      await unmountFlush(tester);
    },
  );

  testWidgets('abandoning a session via exit dialog prevents recovery', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    const seed = 303;
    final env = await setupProfileEnv();
    addTearDown(env.db.close);

    await tester.pumpWidget(buildApp(env.db, env.prefs, seed));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Cognitive Activities'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Visual Pair Association'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cup'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Begin Activity'));
    await tester.pumpAndSettle();

    // Tap close button -> confirm Leave Activity.
    await tester.tap(find.byIcon(Icons.close_rounded));
    await tester.pumpAndSettle();
    expect(find.text('Leave Activity?'), findsOneWidget);
    await tester.tap(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.text('Leave Activity'),
      ),
    );
    await tester.pumpAndSettle();

    // Returned to Assessment Categories with no recovery banner.
    expect(find.text('Assessment Categories'), findsOneWidget);
    expect(find.text('Unfinished Activity Found'), findsNothing);
    expect(
      await AssessmentRepository(env.db).getRecoverableSession('p-rec'),
      isNull,
    );

    await unmountFlush(tester);
  });
}
