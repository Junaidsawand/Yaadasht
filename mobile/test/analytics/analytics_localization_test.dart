import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yaadasht_app/core/l10n/app_localizations.dart';
import 'package:yaadasht_app/core/l10n/locale_support.dart';
import 'package:yaadasht_app/features/analytics/analysis_result_model.dart';
import 'package:yaadasht_app/features/analytics/analytics_l10n.dart';
import 'package:yaadasht_app/features/assessments/shared/assessment_models.dart';

void main() {
  List<ExplanationItem> sampleAllTemplates() {
    ExplanationItem item(
      String templateKey, [
      Map<String, Object?> params = const {},
    ]) =>
        ExplanationItem(
          category: 'test',
          templateKey: templateKey,
          reasonCodes: const ['OK'],
          formulaSummaryCode: 'FORMULA_TEST',
          sourceSessionId: 's1',
          measuredParameters: params,
          limitationCodes: const [AnalyticsConstants.expNonDiagnosticNotice],
        );

    return [
      item('expSessionCompleted', {'attemptedCount': 8, 'scheduledCount': 8}),
      item('expSessionCompletedWithTimeouts', {
        'attemptedCount': 6,
        'scheduledCount': 8,
        'missedCount': 2,
      }),
      item('expSessionZeroValid', {'scheduledCount': 8}),
      item('expSessionIncomplete', {'status': 'abandoned'}),
      item('expAccuracyDescriptive', {
        'scheduledAccuracyPct': 75.0,
        'attemptedAccuracyPct': 85.7,
        'correctCount': 6,
        'attemptedCount': 7,
        'scheduledCount': 8,
      }),
      item('expRtSummary', {
        'validTimedCount': 7,
        'medianRtMs': 1120,
        'meanRtMs': 1185,
      }),
      item('expConsistencyAvailable', {
        'validTimedCount': 7,
        'consistencyScore': 82.5,
      }),
      item('expMemoryPartialRecall', {'meanPartialRecallPct': 78.0}),
      item('expAttentionScanPartial', {
        'meanPartialHitPct': 84.5,
        'commissionErrors': 2,
      }),
      item('expExecSwitchCost', {'switchCostMs': -145}),
      item('expExecSeqPositional', {'positionalMatchPct': 88.0}),
      item('expVisMatrixOverlap', {
        'jaccardPct': 67.5,
        'partialPatternPct': 80.0,
      }),
      item('expVisRotationErrors', {'mirrorCount': 3, 'structuralCount': 1}),
      item('expVisRotationDisparity', {'disparityDeltaMs': 240}),
      item('expDomainPartialCoverage', {
        'domainId': 'executive',
        'completedActivitiesCount': 1,
        'totalActivitiesCount': 2,
      }),
      item('expDomainFullCoverage', {
        'domainId': 'memory',
        'completedActivitiesCount': 2,
        'totalActivitiesCount': 2,
      }),
      item('expDomainEmpty', {'domainId': 'visuospatial'}),
      item('expDomainMissingActivity', {
        'domainId': 'attention',
        'missingActivityCode': ActivityCodes.attentionRuleDiscrimination,
      }),
      item('expLongitudinalDiffPct', {
        'metricId': 'session.scheduled_accuracy_pct',
        'earlierValue': 90.0,
        'laterValue': 65.0,
        'absDelta': -25.0,
        'direction': 'decreased',
      }),
      item('expLongitudinalDiffRt', {
        'metricId': 'session.median_rt_ms',
        'earlierValue': 1250,
        'laterValue': 980,
        'absDelta': -270,
        'direction': 'decreased',
      }),
      item('expLongitudinalNoDiff', {
        'metricId': 'session.scheduled_accuracy_pct',
        'earlierValue': 80.0,
        'laterValue': 82.0,
      }),
      item('expInsufficientDataForMetric', {
        'metricId': 'exec_switch.switch_cost_rt_ms',
        'observedCount': 1,
        'requiredMinimumCount': 2,
        'reasonCode': AnalyticsConstants.eligInsufficientRtForDispersion,
      }),
      item('expSessionsNotComparable', {
        'metricId': 'session.scheduled_accuracy_pct',
        'reasonCode': AnalyticsConstants.cmpConfigSignatureMismatch,
      }),
      item('expRepeatedExposureCaveat', {
        'priorCompletedSessionCount': 2,
        'priorSessionsWithRecordedTrialsCount': 3,
      }),
      item('expRepeatedExposureAssistedCaveat', {
        'priorAssistedWithRecordedTrialsCount': 1,
        'priorCompletedSessionCount': 2,
        'priorSessionsWithRecordedTrialsCount': 3,
      }),
      item('expQualityCaregiverAssisted'),
      item('expQualityInterruptionUnknown'),
      item('expQualityMissingPlan', {'recordedCount': 6}),
      item('expQualityFastRts', {'fastRtCount': 2}),
      item('expQualityDurationMismatch'),
    ];
  }

  for (final code in const ['en', 'ur', 'sd']) {
    testWidgets(
      'renders all 29 M4 explanation templates in locale=$code at 360x640 with 1.3x large text and zero overflow + LRI/PDI isolates',
      (tester) async {
        tester.view.physicalSize = const Size(360, 640);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        final errors = <FlutterErrorDetails>[];
        final prevHandler = FlutterError.onError;
        FlutterError.onError = (details) {
          errors.add(details);
        };
        addTearDown(() {
          FlutterError.onError = prevHandler;
        });

        final templates = sampleAllTemplates();
        final resolvedTexts = <String>[];

        await tester.pumpWidget(
          MaterialApp(
            locale: Locale(code),
            supportedLocales: AppLocaleCodes.supportedLocales,
            localizationsDelegates: const [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
              SindhiMaterialFallbackDelegate(),
              SindhiCupertinoFallbackDelegate(),
              SindhiWidgetsFallbackDelegate(),
            ],
            builder: (context, child) {
              return MediaQuery(
                data: MediaQuery.of(context).copyWith(
                  textScaler: const TextScaler.linear(1.3),
                ),
                child: Directionality(
                  textDirection:
                      AppLocaleCodes.isRtl(Locale(code))
                          ? TextDirection.rtl
                          : TextDirection.ltr,
                  child: child ?? const SizedBox.shrink(),
                ),
              );
            },
            home: Scaffold(
              body: Builder(
                builder: (context) {
                  final l10n = AppLocalizations.of(context);
                  resolvedTexts
                    ..clear()
                    ..addAll([
                      for (final item in templates)
                        AnalyticsL10n.resolveExplanation(l10n, item),
                    ]);
                  return ListView.builder(
                    itemCount: resolvedTexts.length,
                    itemBuilder: (context, i) => Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      child: Card(
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Text(resolvedTexts[i]),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(
          errors,
          isEmpty,
          reason:
              'Unexpected Flutter layout/overflow errors for $code: ${errors.map((e) => e.exceptionAsString()).join('; ')}',
        );
        expect(resolvedTexts.length, templates.length);

        // Signed negative deltas must always be wrapped in Unicode LRI/PDI isolates.
        final switchCostText = resolvedTexts[9];
        final diffPctText = resolvedTexts[18];
        final diffRtText = resolvedTexts[19];
        expect(switchCostText.contains('\u2066-145\u2069'), isTrue,
            reason: 'Missing LRI/PDI on -145 in $code: $switchCostText');
        expect(diffPctText.contains('\u2066-25.0\u2069'), isTrue,
            reason: 'Missing LRI/PDI on -25.0 in $code: $diffPctText');
        expect(diffRtText.contains('\u2066-270\u2069'), isTrue,
            reason: 'Missing LRI/PDI on -270 in $code: $diffRtText');

        // Also check RTL directionality is actually active for ur & sd.
        final dir = Directionality.of(
          tester.element(find.byType(ListView)),
        );
        expect(
          dir,
          (code == 'ur' || code == 'sd') ? TextDirection.rtl : TextDirection.ltr,
        );
      },
    );
  }
}
