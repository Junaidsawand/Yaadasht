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
import 'package:yaadasht_app/features/assessments/visuospatial/visuospatial_trial_generator.dart';

void main() {
  setUpAll(() {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  });

  Future<({AppDatabase db, SharedPreferences prefs})> setupProfileEnv() async {
    SharedPreferences.setMockInitialValues({
      PrefKeys.onboardingDone: true,
      PrefKeys.activeProfileId: 'p-vis',
      PrefKeys.localeCode: 'en',
    });
    final prefs = await SharedPreferences.getInstance();
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    await ProfileRepository(db).createProfile(
      id: 'p-vis',
      displayName: 'Kamran',
      role: 'older_adult',
      ageBracket: '60_69',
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
    'Visuospatial Pattern Matrix completes 8 trials including 4s study and timeout_before_confirm',
    (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      const seed = 314;
      final plan = VisuospatialTrialGenerator.generatePatternMatrixPlan(seed);
      final env = await setupProfileEnv();
      addTearDown(env.db.close);

      await tester.pumpWidget(buildApp(env.db, env.prefs, seed));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Cognitive Activities'));
      await tester.pumpAndSettle();

      final cardFinder = find.text('Grid Pattern Matrix Recall');
      await tester.ensureVisible(cardFinder);
      await tester.tap(cardFinder);
      await tester.pumpAndSettle();

      // Practice step: wait out 4s study -> tap cells 0 & 3 -> Confirm.
      await tester.pump(const Duration(milliseconds: 4050));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('practice_matrix_cell_0')));
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('practice_matrix_cell_3')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Confirm'));
      await tester.pumpAndSettle();

      final beginBtn = find.text('Begin Activity');
      await tester.ensureVisible(beginBtn);
      await tester.tap(beginBtn);
      await tester.pumpAndSettle();

      for (var i = 0; i < plan.trials.length; i++) {
        final trial = plan.trials[i];
        final targets = List<int>.from(trial.payload['targetCells'] as List);
        final studyMs = trial.payload['studyMs'] as int;
        final retentionMs = trial.payload['retentionMs'] as int;
        expect(studyMs, 4000);
        expect(retentionMs, 1000);

        await tester.pump(Duration(milliseconds: studyMs + 50));
        await tester.pump(Duration(milliseconds: retentionMs + 50));
        await tester.pumpAndSettle();

        if (i == 1) {
          // Select 1 target without confirming -> let response window expire.
          await tester.tap(
            find.byKey(ValueKey('matrix_cell_${targets.first}')),
          );
          await tester.pump(Duration(milliseconds: trial.responseWindowMs + 100));
          await tester.pumpAndSettle();
        } else {
          for (final cell in targets) {
            await tester.tap(find.byKey(ValueKey('matrix_cell_$cell')));
            await tester.pump();
          }
          await tester.pumpAndSettle();
          await tester.tap(find.text('Confirm'));
          await tester.pumpAndSettle();
        }
      }

      expect(find.text('Activity Complete'), findsOneWidget);
      expect(find.text('Mean Pattern Overlap (Jaccard)'), findsOneWidget);

      final repo = AssessmentRepository(env.db);
      final sessions = await env.db.select(env.db.assessmentSessions).get();
      expect(sessions, hasLength(1));
      final responses = await repo.getSessionResponses(sessions.single.id);
      expect(responses, hasLength(8));

      final trial2Payload =
          jsonDecode(responses[1].responsePayloadJson!) as Map<String, dynamic>;
      expect(trial2Payload['timeoutReason'], 'timeout_before_confirm');
      expect(responses[1].isMissed, isTrue);

      await unmountFlush(tester);
    },
  );

  testWidgets(
    'Visuospatial Mental Rotation completes 9 trials and separates mirror errors',
    (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      const seed = 2025;
      final plan = VisuospatialTrialGenerator.generateMentalRotationPlan(seed);
      final env = await setupProfileEnv();
      addTearDown(env.db.close);

      await tester.pumpWidget(buildApp(env.db, env.prefs, seed));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Cognitive Activities'));
      await tester.pumpAndSettle();

      final cardFinder = find.text('2D Shape Turn & Match');
      await tester.ensureVisible(cardFinder);
      await tester.tap(cardFinder);
      await tester.pumpAndSettle();

      // Practice step: tap option 0 (mirror) -> retry -> tap option 1 (rotated match).
      await tester.tap(find.byKey(const ValueKey('practice_rot_option_0')));
      await tester.pumpAndSettle();
      expect(
        find.text(
          'Not quite—take a moment and try this practice step again.',
        ),
        findsOneWidget,
      );
      await tester.tap(find.byKey(const ValueKey('practice_rot_option_1')));
      await tester.pumpAndSettle();

      final beginBtn = find.text('Begin Activity');
      await tester.ensureVisible(beginBtn);
      await tester.tap(beginBtn);
      await tester.pumpAndSettle();

      for (var i = 0; i < plan.trials.length; i++) {
        final trial = plan.trials[i];
        final options =
            (trial.payload['options'] as List)
                .map((e) => Map<String, dynamic>.from(e as Map))
                .toList();
        final expectedIdx = trial.payload['expectedOptionIndex'] as int;

        int chosenIdx = expectedIdx;
        if (i == 0) {
          chosenIdx = options.indexWhere((o) => o['role'] == 'mirror');
        } else if (i == 1) {
          chosenIdx = options.indexWhere((o) => o['role'] == 'structural');
        }

        await tester.pump(const Duration(milliseconds: 100));
        await tester.tap(find.byKey(ValueKey('vis_rot_option_$chosenIdx')));
        await tester.pumpAndSettle();
      }

      expect(find.text('Activity Complete'), findsOneWidget);
      expect(find.text('Mirror Distractor Errors'), findsOneWidget);
      expect(find.text('90° vs 180° RT Difference'), findsOneWidget);

      final repo = AssessmentRepository(env.db);
      final sessions = await env.db.select(env.db.assessmentSessions).get();
      expect(sessions, hasLength(1));
      final responses = await repo.getSessionResponses(sessions.single.id);
      expect(responses, hasLength(9));

      final bundle = await repo.getCompletedBundle(sessions.single.id);
      final explanation =
          jsonDecode(bundle!.analysis.explanationJson) as Map<String, dynamic>;
      expect(explanation['mirrorErrorCount'], 1);

      await unmountFlush(tester);
    },
  );
}
