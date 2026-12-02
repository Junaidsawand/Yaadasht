import 'dart:convert';

import 'package:drift/drift.dart' show Value, driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:yaadasht_app/app/app.dart';
import 'package:yaadasht_app/core/database/app_database.dart';
import 'package:yaadasht_app/core/database/profile_repository.dart';
import 'package:yaadasht_app/core/l10n/app_localizations.dart';
import 'package:yaadasht_app/core/providers/app_providers.dart';
import 'package:yaadasht_app/features/analytics/analysis_result_model.dart';
import 'package:yaadasht_app/features/analytics/analytics_repository.dart';
import 'package:yaadasht_app/features/analytics/analytics_service.dart';
import 'package:yaadasht_app/features/analytics/progress_visualization_model.dart';
import 'package:yaadasht_app/features/analytics/trend_line_chart.dart';
import 'package:yaadasht_app/features/assessments/executive/executive_trial_generator.dart';
import 'package:yaadasht_app/features/assessments/shared/assessment_models.dart';

void main() {
  setUpAll(() {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  });

  Future<void> seedE1Session(
    AppDatabase db, {
    required String profileId,
    required String sessionId,
    required SessionPlan plan,
    required int startedAt,
    required int rtMs,
    String status = 'completed',
    bool assisted = false,
    bool omitPlan = false,
    bool forceZeroValidRt = false,
    String locale = 'en',
  }) async {
    await db.into(db.assessmentSessions).insert(
      AssessmentSessionsCompanion.insert(
        id: sessionId,
        profileId: profileId,
        assessmentTypeId: 'executive',
        activityCode: Value(plan.activityCode),
        activityVersion: Value(plan.activityVersion),
        trialSeed: Value(plan.trialSeed),
        sessionPlanJson: Value(omitPlan ? null : plan.toJsonString()),
        activeElapsedMs: const Value(12000),
        localeUsed: locale,
        assistedByCaregiver: Value(assisted),
        status: Value(status),
        startedAt: startedAt,
        completedAt:
            status == 'completed' ? Value(startedAt + 12000) : const Value.absent(),
        totalDurationMs:
            status == 'completed' ? const Value(12000) : const Value.absent(),
      ),
    );
    await db.batch((batch) {
      batch.insertAll(db.assessmentResponses, [
        for (final t in plan.trials)
          AssessmentResponsesCompanion.insert(
            id: '${sessionId}_${t.sequenceOrder}',
            sessionId: sessionId,
            trialKey: t.trialKey,
            sequenceOrder: t.sequenceOrder,
            attemptNumber: const Value(1),
            isCorrect: !forceZeroValidRt,
            isMissed: Value(forceZeroValidRt),
            responseTimeMs: forceZeroValidRt ? 12000 : rtMs,
            responsePayloadJson: Value(
              jsonEncode({
                'tier': t.tier,
                'transitionType': t.payload['transitionType'],
                'selectedChoice':
                    forceZeroValidRt ? null : t.payload['expectedChoice'],
                if (forceZeroValidRt) 'timeoutReason': 'timeout_no_input',
              }),
            ),
            respondedAt: startedAt + 500 + t.sequenceOrder * 500,
          ),
      ]);
    });
  }

  test(
    'ProgressVisualizationSelector enforces cfg_v1 comparability, exclusions, withheld metrics, and single-session gates',
    () async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);
      await ProfileRepository(db).createProfile(
        id: 'p-prog',
        displayName: 'Tariq',
        role: 'older_adult',
        preferredLocale: 'en',
        largeTextEnabled: false,
      );
      final service = AnalyticsService(AnalyticsRepository(db));

      // 1. No recorded sessions for M1
      var bundle = await service.analyzeProfile('p-prog');
      final noSess = ProgressVisualizationSelector.selectSeries(
        bundle.payload,
        activityCode: ActivityCodes.memoryObjectRecall,
        metricId: 'session.scheduled_accuracy_pct',
      );
      expect(noSess.state, ProgressTrendState.noRecordedSessions);
      expect(noSess.points, isEmpty);

      // 2. Only incomplete/abandoned session -> allSessionsExcluded
      final pBase = ExecutiveTrialGenerator.generateCueSwitchPlan(2);
      await seedE1Session(
        db,
        profileId: 'p-prog',
        sessionId: 'e1-abandoned',
        plan: pBase,
        startedAt: 10000,
        rtMs: 1000,
        status: 'abandoned',
      );
      bundle = await service.analyzeProfile('p-prog');
      final exclOnly = ProgressVisualizationSelector.selectSeries(
        bundle.payload,
        activityCode: ActivityCodes.executiveCueSwitch,
        metricId: 'session.scheduled_accuracy_pct',
      );
      expect(exclOnly.state, ProgressTrendState.allSessionsExcluded);
      expect(exclOnly.incompleteOrBlockedCount, 1);

      // 3. Add 1 valid session with zero valid timed RTs -> accuracy is singleEligibleSession, median_rt is metricMissingOrWithheld
      await seedE1Session(
        db,
        profileId: 'p-prog',
        sessionId: 'e1-valid-zero-rt',
        plan: pBase,
        startedAt: 20000,
        rtMs: 0,
        forceZeroValidRt: true,
      );
      bundle = await service.analyzeProfile('p-prog');
      final singleAcc = ProgressVisualizationSelector.selectSeries(
        bundle.payload,
        activityCode: ActivityCodes.executiveCueSwitch,
        metricId: 'session.scheduled_accuracy_pct',
      );
      expect(singleAcc.state, ProgressTrendState.singleEligibleSession);
      expect(singleAcc.points.length, 1);
      expect(singleAcc.incompleteOrBlockedCount, 1);

      final withheldRt = ProgressVisualizationSelector.selectSeries(
        bundle.payload,
        activityCode: ActivityCodes.executiveCueSwitch,
        metricId: 'session.median_rt_ms',
      );
      expect(withheldRt.state, ProgressTrendState.metricMissingOrWithheld);
      expect(withheldRt.withheldReasonCode, AnalyticsConstants.eligNoValidRt);

      // 4. Add a second valid cfg_v1 session with a different activityVersion/cohort -> must NOT merge into trend!
      final alteredPlan = SessionPlan(
        activityCode: pBase.activityCode,
        activityVersion: 2,
        trialSeed: 99,
        trials: pBase.trials,
      );
      await seedE1Session(
        db,
        profileId: 'p-prog',
        sessionId: 'e1-altered-cfg',
        plan: alteredPlan,
        startedAt: 30000,
        rtMs: 950,
      );
      bundle = await service.analyzeProfile('p-prog');
      final mismatch = ProgressVisualizationSelector.selectSeries(
        bundle.payload,
        activityCode: ActivityCodes.executiveCueSwitch,
        metricId: 'session.scheduled_accuracy_pct',
      );
      expect(mismatch.state, ProgressTrendState.noComparableSessions);
      expect(mismatch.points.length, 1);
      expect(mismatch.otherCohortMismatchCount, 1);
      expect(
        mismatch.incomparabilityReasonCode,
        AnalyticsConstants.cmpIncompatibleActivityVersion,
      );

      // 5. Add a second valid session matching alteredPlan's cfg_v1 cohort (with caregiver assistance) -> 2 comparable points!
      await seedE1Session(
        db,
        profileId: 'p-prog',
        sessionId: 'e1-altered-cfg-2',
        plan: alteredPlan,
        startedAt: 40000,
        rtMs: 850,
        assisted: true,
      );
      bundle = await service.analyzeProfile('p-prog');
      final validTrend = ProgressVisualizationSelector.selectSeries(
        bundle.payload,
        activityCode: ActivityCodes.executiveCueSwitch,
        metricId: 'session.median_rt_ms',
      );
      expect(validTrend.state, ProgressTrendState.comparableTrendAvailable);
      expect(validTrend.points.length, 2);
      expect(validTrend.points[0].value, 950.0);
      expect(validTrend.points[1].value, 850.0);
      expect(validTrend.points[1].assistedByCaregiver, isTrue);
      expect(validTrend.incompleteOrBlockedCount, 1);
      expect(validTrend.otherCohortMismatchCount, 1);
    },
  );

  for (final code in const ['en', 'ur', 'sd']) {
    testWidgets(
      'Dashboard -> Progress Charts flow renders localized states, TrendLineChart in LTR, and zero overflow on 360x640 largeText in locale=$code',
      (tester) async {
        tester.view.physicalSize = const Size(360, 640);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        final errors = <String>[];
        final prevErr = FlutterError.onError;
        FlutterError.onError = (d) {
          errors.add(d.exceptionAsString());
          prevErr?.call(d);
        };
        addTearDown(() => FlutterError.onError = prevErr);

        SharedPreferences.setMockInitialValues({
          PrefKeys.onboardingDone: true,
          PrefKeys.activeProfileId: 'p-viz-$code',
          PrefKeys.localeCode: code,
        });
        final prefs = await SharedPreferences.getInstance();
        final db = AppDatabase.forTesting(NativeDatabase.memory());
        addTearDown(db.close);

        await ProfileRepository(db).createProfile(
          id: 'p-viz-$code',
          displayName: 'Salma $code',
          role: 'older_adult',
          preferredLocale: code,
          largeTextEnabled: true,
        );

        final planA = ExecutiveTrialGenerator.generateCueSwitchPlan(2);
        final planB = ExecutiveTrialGenerator.generateCueSwitchPlan(3);
        await seedE1Session(
          db,
          profileId: 'p-viz-$code',
          sessionId: 'v1-$code',
          plan: planA,
          startedAt: 10000,
          rtMs: 1150,
          locale: code,
        );
        await seedE1Session(
          db,
          profileId: 'p-viz-$code',
          sessionId: 'v2-$code',
          plan: planB,
          startedAt: 50000,
          rtMs: 920,
          assisted: true,
          locale: code,
        );

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              sharedPreferencesProvider.overrideWithValue(prefs),
              appDatabaseProvider.overrideWithValue(db),
            ],
            child: const YaadashtApp(),
          ),
        );
        await tester.pumpAndSettle();

        // Dashboard -> Profile Analytics
        final analyticsIcon = find.byIcon(Icons.insights_rounded);
        await tester.ensureVisible(analyticsIcon);
        await tester.tap(analyticsIcon);
        await tester.pumpAndSettle();

        // Profile Analytics -> View Progress Charts
        final chartsBtn = find.byIcon(Icons.show_chart_rounded);
        await tester.ensureVisible(chartsBtn);
        await tester.tap(chartsBtn);
        await tester.pumpAndSettle();

        final l10n = AppLocalizations.of(
          tester.element(find.byType(Scaffold).first),
        );
        expect(find.text(l10n.progressVizTitle), findsOneWidget);
        expect(find.byType(TrendLineChart), findsOneWidget);

        // Chart coordinate area stays LTR even in ur/sd RTL locales.
        final chartDirs =
            tester
                .widgetList<Directionality>(
                  find.descendant(
                    of: find.byType(TrendLineChart),
                    matching: find.byType(Directionality),
                  ),
                )
                .toList();
        expect(chartDirs.first.textDirection, TextDirection.ltr);

        // Switch metric chip to Median Response Time (ms)
        final rtChip = find.byKey(
          const ValueKey('progress_metric_session.median_rt_ms'),
        );
        await tester.ensureVisible(rtChip);
        await tester.tap(rtChip);
        await tester.pumpAndSettle();
        expect(find.textContaining(l10n.progressUnitMs), findsOneWidget);

        // Switch activity chip to Memory Object Recall (zero recorded sessions -> empty state)
        final m1Chip = find.byKey(
          const ValueKey('progress_act_memory_object_recall'),
        );
        await tester.ensureVisible(m1Chip);
        await tester.tap(m1Chip);
        await tester.pumpAndSettle();
        expect(find.text(l10n.progressEmptyNoSessions), findsOneWidget);
        expect(find.byType(TrendLineChart), findsNothing);

        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump(const Duration(milliseconds: 20));

        expect(
          errors,
          isEmpty,
          reason: 'Layout errors in $code: ${errors.join('; ')}',
        );
      },
    );
  }
}
