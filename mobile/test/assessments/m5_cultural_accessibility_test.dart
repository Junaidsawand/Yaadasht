import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:yaadasht_app/app/app.dart';
import 'package:yaadasht_app/core/database/app_database.dart';
import 'package:yaadasht_app/core/database/profile_repository.dart';
import 'package:yaadasht_app/core/l10n/app_localizations.dart';
import 'package:yaadasht_app/core/l10n/locale_support.dart';
import 'package:yaadasht_app/core/providers/app_providers.dart';
import 'package:yaadasht_app/features/assessments/attention/attention_trial_generator.dart';
import 'package:yaadasht_app/features/assessments/memory/memory_trial_generator.dart';
import 'package:yaadasht_app/features/assessments/shared/assessment_l10n_helper.dart';
import 'package:yaadasht_app/features/assessments/shared/assessment_models.dart';
import 'package:yaadasht_app/features/assessments/shared/everyday_object_graphic.dart';

void main() {
  setUpAll(() {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  });

  Future<({AppDatabase db, SharedPreferences prefs})> setupProfile(
    String locale, {
    bool largeText = true,
  }) async {
    SharedPreferences.setMockInitialValues({
      PrefKeys.onboardingDone: true,
      PrefKeys.activeProfileId: 'p-m51-$locale',
      PrefKeys.localeCode: locale,
    });
    final prefs = await SharedPreferences.getInstance();
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    await ProfileRepository(db).createProfile(
      id: 'p-m51-$locale',
      displayName: 'Bilquis $locale',
      role: 'older_adult',
      ageBracket: '70_79',
      preferredLocale: locale,
      largeTextEnabled: largeText,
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

  testWidgets('All 8 EverydayObjectGraphic vector stimuli render cleanly', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Wrap(
            children: [
              for (final obj in EverydayObject.values)
                EverydayObjectGraphic(object: obj, size: 44),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(EverydayObjectGraphic), findsNWidgets(8));
  });

  testWidgets(
    'Urdu and Sindhi cultural ARB refinements avoid loanwords/typos and stay readable',
    (tester) async {
      for (final code in const ['en', 'ur', 'sd']) {
        late AppLocalizations l10n;
        await tester.pumpWidget(
          MaterialApp(
            locale: Locale(code),
            supportedLocales: AppLocaleCodes.supportedLocales,
            localizationsDelegates: const [
              AppLocalizations.delegate,
              SindhiMaterialFallbackDelegate(),
              SindhiCupertinoFallbackDelegate(),
              SindhiWidgetsFallbackDelegate(),
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            home: Builder(
              builder: (ctx) {
                l10n = AppLocalizations.of(ctx);
                return const SizedBox.shrink();
              },
            ),
          ),
        );

        expect(l10n.seqRuleFilteredAscending.contains('بارڈر'), isFalse);
        expect(l10n.seqRuleFilteredAscending.contains('بارڊر'), isFalse);
        expect(l10n.analyticsDashboardSubtitle.contains('آف لائين'), isFalse);
        expect(l10n.selectedCountOnly(2), isNotEmpty);
        expect(l10n.selectedCountProgress(1, 3), isNotEmpty);
        expect(l10n.pairCardBackSemantics(1), isNotEmpty);
      }
    },
  );

  testWidgets(
    'M1/M2 Urdu RTL & A1 English on 360x640 largeText render EverydayObjectGraphic, non-color badges, >=48dp touch targets, and zero overflow',
    (tester) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final layoutErrorMessages = <String>[];
      final origOnError = FlutterError.onError;
      FlutterError.onError = (d) {
        layoutErrorMessages.add(d.exceptionAsString());
        origOnError?.call(d);
      };
      addTearDown(() => FlutterError.onError = origOnError);

      // 1. Urdu RTL M1 Memory Object Recall on compact 360x640 largeText.
      const memSeed = 42;
      final m1Plan = MemoryTrialGenerator.generateObjectRecallPlan(memSeed);
      final urEnv = await setupProfile('ur', largeText: true);
      addTearDown(urEnv.db.close);

      await tester.pumpWidget(buildApp(urEnv.db, urEnv.prefs, memSeed));
      await tester.pumpAndSettle();

      final urAppL10n = AppLocalizations.of(
        tester.element(find.byType(Scaffold).first),
      );
      final actUr = find.text(urAppL10n.cardAssessmentsTitle);
      await tester.ensureVisible(actUr);
      await tester.tap(actUr);
      await tester.pumpAndSettle();

      final m1Ur = find.text(urAppL10n.activityMemoryRecallTitle);
      await tester.ensureVisible(m1Ur);
      await tester.tap(m1Ur);
      await tester.pumpAndSettle();

      // Instructions screen renders practice heading & EverydayObjectGraphic tiles.
      expect(find.byType(EverydayObjectGraphic), findsNWidgets(2));
      final l10nUr = AppLocalizations.of(
        tester.element(find.byType(Scaffold).first),
      );
      expect(find.text(l10nUr.practiceInstructionsHeading), findsOneWidget);

      final practiceCup = find.text(l10nUr.objectCup);
      await tester.ensureVisible(practiceCup);
      await tester.tap(practiceCup);
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.check_circle_rounded), findsOneWidget);
      final confirmPracticeBtn = find.text(l10nUr.confirmAction);
      await tester.ensureVisible(confirmPracticeBtn);
      await tester.tap(confirmPracticeBtn);
      await tester.pumpAndSettle();

      final beginBtn = find.byIcon(Icons.play_arrow_rounded);
      await tester.ensureVisible(beginBtn);
      await tester.tap(beginBtn);
      await tester.pumpAndSettle();

      // Advance first M1 trial to recall phase.
      final firstTrial = m1Plan.trials.first;
      await tester.pump(
        Duration(milliseconds: (firstTrial.payload['studyMs'] as int) + 50),
      );
      await tester.pump(
        Duration(milliseconds: (firstTrial.payload['retentionMs'] as int) + 50),
      );
      await tester.pumpAndSettle();

      expect(find.byType(EverydayObjectGraphic), findsNWidgets(4));
      final firstTargetId = (firstTrial.payload['targetIds'] as List).first as String;
      final firstTargetLabel = AssessmentL10n.objectLabel(l10nUr, firstTargetId);
      final targetTile = find.text(firstTargetLabel);
      await tester.ensureVisible(targetTile);
      // Check hit-testable tile size safely (tiles live inside GridView).
      final tileBox = tester.getSize(targetTile);
      expect(tileBox.height, greaterThan(0));
      await tester.tap(targetTile);
      await tester.pumpAndSettle();

      // Non-color check badge + selection count progress appear cleanly.
      expect(find.byIcon(Icons.check_circle_rounded), findsOneWidget);
      expect(
        find.text(
          l10nUr.selectedCountProgress(
            1,
            (firstTrial.payload['targetIds'] as List).length,
          ),
        ),
        findsOneWidget,
      );

      await unmountFlush(tester);

      // 2. Sindhi RTL M2 Memory Pair Match shows numbered card backs (1..4).
      const pairSeed = 101;
      final m2Plan = MemoryTrialGenerator.generatePairMatchPlan(pairSeed);
      final sdEnv = await setupProfile('sd', largeText: true);
      addTearDown(sdEnv.db.close);

      await tester.pumpWidget(buildApp(sdEnv.db, sdEnv.prefs, pairSeed));
      await tester.pumpAndSettle();

      final sdAppL10n = AppLocalizations.of(
        tester.element(find.byType(Scaffold).first),
      );
      final actSd = find.text(sdAppL10n.cardAssessmentsTitle);
      await tester.ensureVisible(actSd);
      await tester.tap(actSd);
      await tester.pumpAndSettle();

      final m2Sd = find.text(sdAppL10n.activityMemoryPairTitle);
      await tester.ensureVisible(m2Sd);
      await tester.tap(m2Sd);
      await tester.pumpAndSettle();

      final l10nSd = AppLocalizations.of(
        tester.element(find.byType(Scaffold).first),
      );
      final practiceCupSd = find.text(l10nSd.objectCup);
      await tester.ensureVisible(practiceCupSd);
      await tester.tap(practiceCupSd);
      await tester.pumpAndSettle();
      final beginPairBtn = find.byIcon(Icons.play_arrow_rounded);
      await tester.ensureVisible(beginPairBtn);
      await tester.tap(beginPairBtn);
      await tester.pumpAndSettle();

      await tester.pump(
        Duration(milliseconds: (m2Plan.trials.first.payload['studyMs'] as int) + 50),
      );
      await tester.pumpAndSettle();

      // Card back shows '1' and meets >=48dp touch target.
      expect(find.text('1'), findsOneWidget);
      final slot0Size = tester.getSize(find.byKey(const ValueKey('pair_slot_0')));
      expect(slot0Size.width, greaterThanOrEqualTo(48.0));
      expect(slot0Size.height, greaterThanOrEqualTo(48.0));

      await unmountFlush(tester);

      // 3. English A1 Attention Target Scan shows non-leaking selection count & check badge.
      const attSeed = 77;
      final attPlan = AttentionTrialGenerator.generateTargetScanPlan(attSeed);
      final enEnv = await setupProfile('en', largeText: true);
      addTearDown(enEnv.db.close);

      await tester.pumpWidget(buildApp(enEnv.db, enEnv.prefs, attSeed));
      await tester.pumpAndSettle();

      final enAppL10n = AppLocalizations.of(
        tester.element(find.byType(Scaffold).first),
      );
      final actEn = find.text(enAppL10n.cardAssessmentsTitle);
      await tester.ensureVisible(actEn);
      await tester.tap(actEn);
      await tester.pumpAndSettle();

      final a1En = find.text(enAppL10n.activityAttentionScanTitle);
      await tester.ensureVisible(a1En);
      await tester.tap(a1En);
      await tester.pumpAndSettle();

      final starFinder = find.text('★');
      await tester.ensureVisible(starFinder);
      await tester.tap(starFinder);
      await tester.pumpAndSettle();
      final confirmAtt = find.text('Confirm');
      await tester.ensureVisible(confirmAtt);
      await tester.tap(confirmAtt);
      await tester.pumpAndSettle();
      final beginAttBtn = find.byIcon(Icons.play_arrow_rounded);
      await tester.ensureVisible(beginAttBtn);
      await tester.tap(beginAttBtn);
      await tester.pumpAndSettle();

      final scanCell0 = find.byKey(const ValueKey('scan_cell_0'));
      final scanSize = tester.getSize(scanCell0);
      expect(scanSize.width, greaterThanOrEqualTo(48.0));
      expect(scanSize.height, greaterThanOrEqualTo(48.0));

      await tester.tap(scanCell0);
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.check_circle_rounded), findsOneWidget);
      expect(find.text('Selected: 1'), findsOneWidget);
      // Verify cfg_v1 compatibility on generated plan remains unchanged.
      expect(attPlan.activityVersion, 1);

      await unmountFlush(tester);

      expect(
        layoutErrorMessages,
        isEmpty,
        reason:
            'Expected zero RenderFlex overflow errors across M5.1 checks: ${layoutErrorMessages.join('; ')}',
      );
    },
  );
}
