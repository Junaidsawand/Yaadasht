import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:yaadasht_app/app/app.dart';
import 'package:yaadasht_app/core/database/app_database.dart';
import 'package:yaadasht_app/core/database/profile_repository.dart';
import 'package:yaadasht_app/core/providers/app_providers.dart';
import 'package:yaadasht_app/features/assessments/memory/memory_trial_generator.dart';
import 'package:yaadasht_app/features/assessments/shared/assessment_l10n_helper.dart';
import 'package:yaadasht_app/core/l10n/app_localizations.dart';

void main() {
  setUpAll(() {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  });

  Future<({AppDatabase db, SharedPreferences prefs})> setupProfileEnv() async {
    SharedPreferences.setMockInitialValues({
      PrefKeys.onboardingDone: true,
      PrefKeys.activeProfileId: 'p-mem',
      PrefKeys.localeCode: 'en',
    });
    final prefs = await SharedPreferences.getInstance();
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    await ProfileRepository(db).createProfile(
      id: 'p-mem',
      displayName: 'Bilquis',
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
    'Memory Object Recall completes 8 trials with exact, partial, and timeout handling',
    (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      const seed = 42;
      final plan = MemoryTrialGenerator.generateObjectRecallPlan(seed);
      final env = await setupProfileEnv();
      addTearDown(env.db.close);

      await tester.pumpWidget(buildApp(env.db, env.prefs, seed));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Cognitive Activities'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Everyday Object Recall'));
      await tester.pumpAndSettle();

      // Ungraded practice step: select Cup -> Confirm -> Begin Activity.
      await tester.tap(find.text('Cup'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Confirm'));
      await tester.pumpAndSettle();
      expect(find.text('Correct! You are ready to begin.'), findsOneWidget);

      await tester.tap(find.text('Begin Activity'));
      await tester.pumpAndSettle();

      final l10n = AppLocalizations.of(
        tester.element(find.byType(Scaffold).first),
      );

      for (var i = 0; i < plan.trials.length; i++) {
        final trial = plan.trials[i];
        final studyMs = trial.payload['studyMs'] as int;
        final retentionMs = trial.payload['retentionMs'] as int;
        final targets = List<String>.from(trial.payload['targetIds'] as List);
        final options = List<String>.from(trial.payload['optionIds'] as List);

        // Advance through study + retention intervals.
        await tester.pump(Duration(milliseconds: studyMs + 50));
        await tester.pump(Duration(milliseconds: retentionMs + 50));
        await tester.pumpAndSettle();

        if (i == 0) {
          // Trial 0: partial selection (only 1 of 2 targets) -> incorrect exact match, 0.5 partial.
          final firstTargetLabel = AssessmentL10n.objectLabel(
            l10n,
            targets.first,
          );
          await tester.tap(find.text(firstTargetLabel));
          await tester.pumpAndSettle();
          await tester.tap(find.text('Confirm'));
          await tester.pumpAndSettle();
        } else if (i == 1) {
          // Trial 1: tap 1 item then allow response window to time out (timeout_before_confirm).
          final distractor = options.firstWhere((o) => !targets.contains(o));
          await tester.tap(
            find.text(AssessmentL10n.objectLabel(l10n, distractor)),
          );
          await tester.pump();
          await tester.pump(Duration(milliseconds: trial.responseWindowMs + 100));
          await tester.pumpAndSettle();
        } else {
          // Remaining 6 trials: select exact targets and confirm.
          for (final id in targets) {
            await tester.tap(find.text(AssessmentL10n.objectLabel(l10n, id)));
            await tester.pump();
          }
          await tester.tap(find.text('Confirm'));
          await tester.pumpAndSettle();
        }
      }

      // Completion screen displays descriptive metrics.
      expect(find.text('Activity Complete'), findsOneWidget);
      expect(find.text('75.0%'), findsOneWidget); // 6 / 8 exact match
      expect(find.text('Partial Item Recall'), findsOneWidget);
      expect(find.text('Research Prototype Notice'), findsOneWidget);

      await unmountFlush(tester);
    },
  );

  testWidgets('Memory Pair Match completes 6 randomized layout trials', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    const seed = 101;
    final plan = MemoryTrialGenerator.generatePairMatchPlan(seed);
    final env = await setupProfileEnv();
    addTearDown(env.db.close);

    await tester.pumpWidget(buildApp(env.db, env.prefs, seed));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Cognitive Activities'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Visual Pair Association'));
    await tester.pumpAndSettle();

    // Ungraded practice: tap Cup.
    await tester.tap(find.text('Cup'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Begin Activity'));
    await tester.pumpAndSettle();

    for (var i = 0; i < plan.trials.length; i++) {
      final trial = plan.trials[i];
      final studyMs = trial.payload['studyMs'] as int;
      final targetSlot = trial.payload['targetSlotIndex'] as int;

      await tester.pump(Duration(milliseconds: studyMs + 50));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(ValueKey('pair_slot_$targetSlot')));
      await tester.pumpAndSettle();
    }

    expect(find.text('Activity Complete'), findsOneWidget);
    expect(find.text('100.0%'), findsOneWidget);

    await unmountFlush(tester);
  });
}
