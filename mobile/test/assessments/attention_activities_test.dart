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
import 'package:yaadasht_app/features/assessments/attention/attention_trial_generator.dart';

void main() {
  setUpAll(() {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  });

  Future<({AppDatabase db, SharedPreferences prefs})> setupProfileEnv({
    String locale = 'en',
  }) async {
    SharedPreferences.setMockInitialValues({
      PrefKeys.onboardingDone: true,
      PrefKeys.activeProfileId: 'p-att',
      PrefKeys.localeCode: locale,
    });
    final prefs = await SharedPreferences.getInstance();
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    await ProfileRepository(db).createProfile(
      id: 'p-att',
      displayName: 'Tariq',
      role: 'older_adult',
      ageBracket: '60_69',
      preferredLocale: locale,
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
    'Attention Target Scan completes 10 trials with exact, partial, and timeout steps',
    (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      const seed = 77;
      final plan = AttentionTrialGenerator.generateTargetScanPlan(seed);
      final env = await setupProfileEnv();
      addTearDown(env.db.close);

      await tester.pumpWidget(buildApp(env.db, env.prefs, seed));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Cognitive Activities'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Selective Target Identification'));
      await tester.pumpAndSettle();

      // Practice step: tap Star -> Confirm -> Begin Activity.
      await tester.tap(find.text('★'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Confirm'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Begin Activity'));
      await tester.pumpAndSettle();

      for (var i = 0; i < plan.trials.length; i++) {
        final trial = plan.trials[i];
        final targets = List<int>.from(trial.payload['targetIndices'] as List);

        if (i == 0) {
          // Trial 0: timeout without tapping.
          await tester.pump(Duration(milliseconds: trial.responseWindowMs + 100));
          await tester.pumpAndSettle();
        } else if (i == 9) {
          // Trial 9 (3 targets): select only 1 target (partial response) -> Confirm.
          await tester.tap(find.byKey(ValueKey('scan_cell_${targets.first}')));
          await tester.pumpAndSettle();
          await tester.tap(find.text('Confirm'));
          await tester.pumpAndSettle();
        } else {
          for (final idx in targets) {
            await tester.tap(find.byKey(ValueKey('scan_cell_$idx')));
            await tester.pump();
          }
          await tester.tap(find.text('Confirm'));
          await tester.pumpAndSettle();
        }
      }

      expect(find.text('Activity Complete'), findsOneWidget);
      expect(find.text('80.0%'), findsOneWidget); // 8 / 10 exact match
      expect(find.text('Partial Item Recall'), findsOneWidget);

      await unmountFlush(tester);
    },
  );

  testWidgets(
    'Attention Rule Discrimination includes comprehension check and 12 balanced trials',
    (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      const seed = 999;
      final plan = AttentionTrialGenerator.generateRuleDiscriminationPlan(seed);
      final env = await setupProfileEnv();
      addTearDown(env.db.close);

      await tester.pumpWidget(buildApp(env.db, env.prefs, seed));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Cognitive Activities'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Rule-Based Symbol-Digit Check'));
      await tester.pumpAndSettle();

      expect(find.text('Rule Comprehension Check'), findsOneWidget);
      // Wrong answer on check 1 gives try-again feedback.
      await tester.tap(find.text('Different'));
      await tester.pumpAndSettle();
      expect(
        find.text('Not quite—take a moment and try this practice step again.'),
        findsOneWidget,
      );

      // Correct check 1 ('5' -> Match), then check 2 ('3 | 7' -> Different).
      await tester.tap(find.text('Match'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Different'));
      await tester.pumpAndSettle();
      expect(find.text('Correct! You are ready to begin.'), findsOneWidget);

      await tester.tap(find.text('Begin Activity'));
      await tester.pumpAndSettle();

      for (final trial in plan.trials) {
        final expectedMatch = trial.payload['expectedMatch'] as bool;
        await tester.tap(
          find.byKey(
            ValueKey(expectedMatch ? 'rule_match_btn' : 'rule_different_btn'),
          ),
        );
        await tester.pumpAndSettle();
      }

      expect(find.text('Activity Complete'), findsOneWidget);
      expect(find.text('100.0%'), findsOneWidget);

      await unmountFlush(tester);
    },
  );

  testWidgets(
    'Urdu and Sindhi RTL rendering preserves RTL instructions and LTR grids/numbers',
    (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      // Test Sindhi RTL on Memory Object Recall practice + grid orientation.
      final sdEnv = await setupProfileEnv(locale: 'sd');
      addTearDown(sdEnv.db.close);

      await tester.pumpWidget(buildApp(sdEnv.db, sdEnv.prefs, 42));
      await tester.pumpAndSettle();

      await tester.tap(find.text('ذهني سرگرميون'));
      await tester.pumpAndSettle();
      expect(find.text('روزمره شين جي يادگيري'), findsOneWidget);

      await tester.tap(find.text('روزمره شين جي يادگيري'));
      await tester.pumpAndSettle();

      // Sindhi instructions, punctuation, and object labels render.
      expect(find.text('پيالو'), findsOneWidget);
      expect(find.text('چاٻي'), findsOneWidget);
      expect(
        tester.widgetList<Directionality>(find.byType(Directionality)).any(
          (d) => d.textDirection == TextDirection.rtl,
        ),
        isTrue,
      );

      await unmountFlush(tester);

      // Test Urdu RTL on Attention Rule Discrimination (LTR numeric display '3  |  7').
      final urEnv = await setupProfileEnv(locale: 'ur');
      addTearDown(urEnv.db.close);

      await tester.pumpWidget(buildApp(urEnv.db, urEnv.prefs, 999));
      await tester.pumpAndSettle();

      await tester.tap(find.text('ذہنی سرگرمیاں'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('اصول پر مبنی عدد و علامت جانچ'));
      await tester.pumpAndSettle();

      // Complete check 1 -> check 2 displays '3  |  7' inside explicit LTR Directionality.
      await tester.tap(find.text('درست'));
      await tester.pumpAndSettle();
      final pairFinder = find.text('3  |  7');
      expect(pairFinder, findsOneWidget);
      final enclosingDirs =
          tester
              .widgetList<Directionality>(
                find.ancestor(
                  of: pairFinder,
                  matching: find.byType(Directionality),
                ),
              )
              .toList();
      expect(enclosingDirs.first.textDirection, TextDirection.ltr);

      await unmountFlush(tester);
    },
  );
}
