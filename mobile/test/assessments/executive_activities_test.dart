import 'dart:convert';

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
import 'package:yaadasht_app/features/assessments/executive/executive_trial_generator.dart';

void main() {
  setUpAll(() {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  });

  Future<({AppDatabase db, SharedPreferences prefs})> setupProfileEnv() async {
    SharedPreferences.setMockInitialValues({
      PrefKeys.onboardingDone: true,
      PrefKeys.activeProfileId: 'p-exec',
      PrefKeys.localeCode: 'en',
    });
    final prefs = await SharedPreferences.getInstance();
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    await ProfileRepository(db).createProfile(
      id: 'p-exec',
      displayName: 'Salma',
      role: 'older_adult',
      ageBracket: '65_74',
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
    'Executive Cue Switch enforces 2-failure practice hint and completes 12 switch/repeat trials',
    (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      const seed = 42;
      final plan = ExecutiveTrialGenerator.generateCueSwitchPlan(seed);
      final env = await setupProfileEnv();
      addTearDown(env.db.close);

      await tester.pumpWidget(buildApp(env.db, env.prefs, seed));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Cognitive Activities'));
      await tester.pumpAndSettle();

      final cardFinder = find.text('Alternating Cue-Rule Check');
      await tester.ensureVisible(cardFinder);
      await tester.tap(cardFinder);
      await tester.pumpAndSettle();

      // Practice step 1 (Shape: large_circle -> expects circle).
      // Fail twice to trigger the guided button highlight + hint.
      await tester.tap(find.byKey(const ValueKey('practice_cue_choice_square')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('practice_cue_choice_square')));
      await tester.pumpAndSettle();
      expect(
        find.text(
          'Hint: Look at the highlighted choice matching the active rule above.',
        ),
        findsOneWidget,
      );

      // Now pass step 1 (circle) -> advances to step 2 (Size: small_square -> small).
      await tester.tap(find.byKey(const ValueKey('practice_cue_choice_circle')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('practice_cue_choice_small')));
      await tester.pumpAndSettle();

      final beginBtn = find.text('Begin Activity');
      await tester.ensureVisible(beginBtn);
      await tester.tap(beginBtn);
      await tester.pumpAndSettle();

      for (var i = 0; i < plan.trials.length; i++) {
        final trial = plan.trials[i];
        if (i == 0) {
          // Trial 0: let response window expire.
          await tester.pump(Duration(milliseconds: trial.responseWindowMs + 100));
          await tester.pumpAndSettle();
        } else {
          final expected = trial.payload['expectedChoice'] as String;
          await tester.pump(const Duration(milliseconds: 120));
          await tester.tap(find.byKey(ValueKey('cue_choice_$expected')));
          await tester.pumpAndSettle();
        }
      }

      expect(find.text('Activity Complete'), findsOneWidget);
      expect(find.textContaining('Exploratory Switch Cost'), findsOneWidget);

      final repo = AssessmentRepository(env.db);
      final sessions = await env.db.select(env.db.assessmentSessions).get();
      expect(sessions, hasLength(1));
      final responses = await repo.getSessionResponses(sessions.single.id);
      expect(responses, hasLength(12));
      expect(responses.first.isMissed, isTrue);

      final bundle = await repo.getCompletedBundle(sessions.single.id);
      final explanation =
          jsonDecode(bundle!.analysis.explanationJson) as Map<String, dynamic>;
      expect(explanation.containsKey('exploratorySwitchCostRtMs'), isTrue);

      await unmountFlush(tester);
    },
  );

  testWidgets(
    'Executive Step Sequencing ignores duplicate taps, allows silent distractors, and records partial timeouts',
    (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      const seed = 77;
      final plan = ExecutiveTrialGenerator.generateStepSequencingPlan(seed);
      final env = await setupProfileEnv();
      addTearDown(env.db.close);

      await tester.pumpWidget(buildApp(env.db, env.prefs, seed));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Cognitive Activities'));
      await tester.pumpAndSettle();

      final cardFinder = find.text('Rule-Ordered Tile Sequencing');
      await tester.ensureVisible(cardFinder);
      await tester.tap(cardFinder);
      await tester.pumpAndSettle();

      // Practice step: tap out of order (2 first) -> triggers gentle retry.
      await tester.tap(find.byKey(const ValueKey('practice_seq_tile_2')));
      await tester.pumpAndSettle();
      expect(
        find.text(
          'Not quite—take a moment and try this practice step again.',
        ),
        findsOneWidget,
      );

      // Complete practice in order [1, 2, 3].
      await tester.tap(find.byKey(const ValueKey('practice_seq_tile_1')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('practice_seq_tile_2')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('practice_seq_tile_3')));
      await tester.pumpAndSettle();

      final beginBtn = find.text('Begin Activity');
      await tester.ensureVisible(beginBtn);
      await tester.tap(beginBtn);
      await tester.pumpAndSettle();

      for (var i = 0; i < plan.trials.length; i++) {
        final trial = plan.trials[i];
        final expected = List<int>.from(trial.payload['expectedSequence'] as List);
        final distractors = List<int>.from(trial.payload['distractorIds'] as List);

        if (i == 0) {
          // Tap first expected tile twice (duplicate ignored), then 1 distractor if present,
          // then remaining expected tiles up to 4 unique selections.
          await tester.tap(find.byKey(ValueKey('seq_tile_${expected.first}')));
          await tester.pump();
          await tester.tap(find.byKey(ValueKey('seq_tile_${expected.first}')));
          await tester.pump();

          final toTap = <int>[
            if (distractors.isNotEmpty) distractors.first,
            expected[1],
            expected[2],
            if (distractors.isEmpty) expected[3],
          ];
          for (final id in toTap) {
            await tester.tap(find.byKey(ValueKey('seq_tile_$id')));
            await tester.pump();
          }
          await tester.pumpAndSettle();
        } else if (i == 5) {
          // Tier 3 filtered_ascending with distractors: tap 1 tile then let timer expire.
          await tester.tap(find.byKey(ValueKey('seq_tile_${expected.first}')));
          await tester.pump(Duration(milliseconds: trial.responseWindowMs + 100));
          await tester.pumpAndSettle();
        } else {
          for (final id in expected) {
            await tester.tap(find.byKey(ValueKey('seq_tile_$id')));
            await tester.pump(const Duration(milliseconds: 30));
          }
          await tester.pumpAndSettle();
        }
      }

      expect(find.text('Activity Complete'), findsOneWidget);
      expect(find.text('Positional Match'), findsOneWidget);
      expect(find.text('Mean First-Tap Latency'), findsOneWidget);

      final repo = AssessmentRepository(env.db);
      final sessions = await env.db.select(env.db.assessmentSessions).get();
      expect(sessions, hasLength(1));
      final responses = await repo.getSessionResponses(sessions.single.id);
      expect(responses, hasLength(6));

      final trial6Payload =
          jsonDecode(responses[5].responsePayloadJson!) as Map<String, dynamic>;
      expect(trial6Payload['timeoutReason'], 'timeout_partial_sequence');
      expect((trial6Payload['selectedSequence'] as List).length, 1);

      final bundle = await repo.getCompletedBundle(sessions.single.id);
      final explanation =
          jsonDecode(bundle!.analysis.explanationJson) as Map<String, dynamic>;
      expect(explanation['meanPositionalMatchPct'], isA<num>());

      await unmountFlush(tester);
    },
  );
}
