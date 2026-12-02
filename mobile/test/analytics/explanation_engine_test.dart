import 'dart:convert';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yaadasht_app/core/database/app_database.dart';
import 'package:yaadasht_app/core/l10n/app_localizations.dart';
import 'package:yaadasht_app/core/l10n/app_localizations_en.dart';
import 'package:yaadasht_app/core/l10n/app_localizations_sd.dart';
import 'package:yaadasht_app/core/l10n/app_localizations_ur.dart';
import 'package:yaadasht_app/features/analytics/analysis_result_model.dart';
import 'package:yaadasht_app/features/analytics/analytics_l10n.dart';
import 'package:yaadasht_app/features/analytics/analytics_repository.dart';
import 'package:yaadasht_app/features/analytics/analytics_service.dart';
import 'package:yaadasht_app/features/assessments/attention/attention_trial_generator.dart';
import 'package:yaadasht_app/features/assessments/executive/executive_trial_generator.dart';
import 'package:yaadasht_app/features/assessments/memory/memory_trial_generator.dart';
import 'package:yaadasht_app/features/assessments/shared/assessment_models.dart';
import 'package:yaadasht_app/features/assessments/visuospatial/visuospatial_trial_generator.dart';

void main() {
  setUpAll(() {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  });

  const closedTemplateAllowlist = <String>{
    'expSessionCompleted',
    'expSessionCompletedWithTimeouts',
    'expSessionZeroValid',
    'expSessionIncomplete',
    'expAccuracyDescriptive',
    'expRtSummary',
    'expConsistencyAvailable',
    'expMemoryPartialRecall',
    'expAttentionScanPartial',
    'expExecSwitchCost',
    'expExecSeqPositional',
    'expVisMatrixOverlap',
    'expVisRotationErrors',
    'expVisRotationDisparity',
    'expDomainPartialCoverage',
    'expDomainFullCoverage',
    'expDomainEmpty',
    'expDomainMissingActivity',
    'expLongitudinalDiffPct',
    'expLongitudinalDiffRt',
    'expLongitudinalNoDiff',
    'expInsufficientDataForMetric',
    'expSessionsNotComparable',
    'expRepeatedExposureCaveat',
    'expRepeatedExposureAssistedCaveat',
    'expQualityCaregiverAssisted',
    'expQualityInterruptionUnknown',
    'expQualityMissingPlan',
    'expQualityFastRts',
    'expQualityDurationMismatch',
  };

  List<AssessmentResponseRecord> buildResponses(
    String sessionId,
    SessionPlan plan, {
    required bool allCorrect,
    required int rtMs,
    bool withTimeouts = false,
    bool withRotMirror = false,
  }) {
    final rows = <AssessmentResponseRecord>[];
    for (var i = 0; i < plan.trials.length; i++) {
      final t = plan.trials[i];
      final missed = withTimeouts && i == 0;
      rows.add(
        AssessmentResponseRecord(
          id: '${sessionId}_$i',
          sessionId: sessionId,
          trialKey: t.trialKey,
          sequenceOrder: t.sequenceOrder,
          attemptNumber: 1,
          isCorrect: missed ? false : allCorrect,
          isMissed: missed,
          responseTimeMs: missed ? 0 : rtMs + (i.isEven ? 120 : 0),
          responsePayloadJson: jsonEncode({
            'tier': t.tier,
            'transitionType': t.payload['transitionType'],
            'partialRecallRatio': allCorrect ? 1.0 : 0.25,
            'partialHitRatio': allCorrect ? 1.0 : 0.25,
            'hits': allCorrect ? 3 : 1,
            'omissions': allCorrect ? 0 : 2,
            'falsePositives': allCorrect ? 0 : 1,
            'commissionErrors': allCorrect ? 0 : 1,
            'positionalMatchRatio': allCorrect ? 1.0 : 0.0,
            'firstResponseLatencyMs': missed ? null : 320,
            'distractorIntrusionCount': allCorrect ? 0 : 1,
            'jaccardOverlap': allCorrect ? 1.0 : 0.2,
            'partialPatternRatio': allCorrect ? 1.0 : 0.4,
            'falseAlarms': allCorrect ? 0 : 1,
            'complexityBlocks': t.payload['complexityBlocks'],
            'angularDisparityDeg': t.payload['angularDisparityDeg'],
            'pickedMirrorError': !allCorrect && withRotMirror && i.isEven,
            'selectedRole': (!allCorrect && withRotMirror)
                ? (i.isEven ? 'mirror' : 'structural')
                : 'target',
          }),
          respondedAt: 10000 + i * 1000,
        ),
      );
    }
    return rows;
  }

  AssessmentSessionRecord buildSession(
    String id,
    SessionPlan plan, {
    required int startedAt,
    String status = 'completed',
    bool assisted = false,
    bool includePlan = true,
    bool durationMismatch = false,
    int? activityVersion,
  }) {
    return AssessmentSessionRecord(
      id: id,
      profileId: 'p1',
      assessmentTypeId: ActivityCodes.domainFor(plan.activityCode),
      activityCode: plan.activityCode,
      activityVersion: activityVersion ?? plan.activityVersion,
      trialSeed: plan.trialSeed,
      sessionPlanJson: includePlan ? plan.toJsonString() : null,
      activeElapsedMs: 14000,
      localeUsed: 'en',
      assistedByCaregiver: assisted,
      status: status,
      startedAt: startedAt,
      completedAt: status == 'completed' ? startedAt + 14000 : null,
      totalDurationMs: durationMismatch ? 19000 : 14000,
    );
  }

  test(
    'covers all 12 ExplanationCategory values, closed template allowlist, extreme outputs, and zero clinical claims in en/ur/sd',
    () async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);

      final m1 = MemoryTrialGenerator.generateObjectRecallPlan(42);
      final a1 = AttentionTrialGenerator.generateTargetScanPlan(42);
      final e1A = ExecutiveTrialGenerator.generateCueSwitchPlan(2);
      final e1B = ExecutiveTrialGenerator.generateCueSwitchPlan(3);
      final e2 = ExecutiveTrialGenerator.generateStepSequencingPlan(42);
      final v1 = VisuospatialTrialGenerator.generatePatternMatrixPlan(42);
      final v2 = VisuospatialTrialGenerator.generateMentalRotationPlan(42);

      final snapshot = ProfileTelemetrySnapshot(
        profileId: 'p1',
        sessions: [
          PersistedSessionTelemetry(
            session: buildSession('s-m1-1', m1, startedAt: 1000),
            responses: buildResponses('s-m1-1', m1, allCorrect: true, rtMs: 900),
          ),
          PersistedSessionTelemetry(
            session: buildSession(
              's-m1-2',
              m1,
              startedAt: 20000,
              assisted: true,
              durationMismatch: true,
            ),
            responses: buildResponses(
              's-m1-2',
              m1,
              allCorrect: false,
              rtMs: 40, // triggers fastRt warning + 0% accuracy + -100 pp drop
            ),
          ),
          PersistedSessionTelemetry(
            session: buildSession(
              's-m1-3-incomp',
              m1,
              startedAt: 30000,
              activityVersion: 2, // triggers incomparable_sessions
            ),
            responses: buildResponses('s-m1-3-incomp', m1, allCorrect: true, rtMs: 950),
          ),
          PersistedSessionTelemetry(
            session: buildSession('s-a1-1', a1, startedAt: 40000),
            responses: buildResponses(
              's-a1-1',
              a1,
              allCorrect: false,
              rtMs: 1100,
              withTimeouts: true,
            ),
          ),
          PersistedSessionTelemetry(
            session: buildSession('s-e1-1', e1A, startedAt: 60000),
            responses: buildResponses('s-e1-1', e1A, allCorrect: true, rtMs: 850),
          ),
          PersistedSessionTelemetry(
            session: buildSession('s-e1-2', e1B, startedAt: 80000),
            responses: buildResponses('s-e1-2', e1B, allCorrect: true, rtMs: 950),
          ),
          PersistedSessionTelemetry(
            session: buildSession('s-e2-1', e2, startedAt: 100000, includePlan: false),
            responses: buildResponses('s-e2-1', e2, allCorrect: true, rtMs: 1200),
          ),
          PersistedSessionTelemetry(
            session: buildSession('s-v1-1', v1, startedAt: 120000),
            responses: buildResponses('s-v1-1', v1, allCorrect: false, rtMs: 1050),
          ),
          PersistedSessionTelemetry(
            session: buildSession('s-v2-1', v2, startedAt: 140000),
            responses: buildResponses(
              's-v2-1',
              v2,
              allCorrect: false,
              rtMs: 1400,
              withRotMirror: true,
            ),
          ),
          PersistedSessionTelemetry(
            session: buildSession(
              's-v2-2-abandoned',
              v2,
              startedAt: 160000,
              status: 'abandoned',
            ),
            responses: const [],
          ),
        ],
      );

      final service = AnalyticsService(
        AnalyticsRepository(db),
        nowEpochMs: () => 1700000000000,
      );
      final bundle = service.analyzeSnapshot(snapshot);
      final allExplanations = <ExplanationItem>[
        for (final s in bundle.payload.sessionAnalyses) ...s.explanations,
        for (final d in bundle.payload.domainAnalyses.values) ...d.explanations,
      ];

      final categories = allExplanations.map((e) => e.category).toSet();
      expect(
        categories,
        containsAll(const [
          'session_completion',
          'accuracy',
          'reaction_time',
          'response_consistency',
          'activity_specific',
          'domain_summary',
          'longitudinal_difference',
          'insufficient_data',
          'missing_activity_data',
          'incomparable_sessions',
          'repeated_exposure_caveat',
          'data_quality_warning',
        ]),
      );

      // Every template key stays strictly inside the closed ARB allowlist.
      for (final item in allExplanations) {
        expect(
          closedTemplateAllowlist.contains(item.templateKey),
          isTrue,
          reason: 'Unexpected templateKey ${item.templateKey}',
        );
      }

      // Extreme output checks (0%, -100 pp drop, rot mirror/structural non-zero).
      final m1ZeroSession = bundle.payload.sessionAnalyses.firstWhere(
        (s) => s.sessionId == 's-m1-2',
      );
      expect(
        m1ZeroSession.commonMetrics['session.scheduled_accuracy_pct']?.value,
        0.0,
      );
      final v2Session = bundle.payload.sessionAnalyses.firstWhere(
        (s) => s.sessionId == 's-v2-1',
      );
      final rotErrItem = v2Session.explanations.firstWhere(
        (e) => e.templateKey == 'expVisRotationErrors',
      );
      expect(rotErrItem.measuredParameters['mirrorCount'], greaterThan(0));
      expect(rotErrItem.measuredParameters['structuralCount'], greaterThan(0));

      // Verify zero unresolved placeholders & zero clinical diagnostic claims in en/ur/sd.
      final locales = <AppLocalizations>[
        AppLocalizationsEn(),
        AppLocalizationsUr(),
        AppLocalizationsSd(),
      ];
      final forbiddenClaims = RegExp(
        r'\b(alzheimer|dementia|impaired|impairment|mci|cognitive decline|deficit|pathology|brain disease|healthy brain|normal for age|diagnosed with|diagnosis of|(?<!non-)diagnostic)\b|'
        r'(?<!غیر )تشخیصِ|(?<!غیر )تشخیصی|(?<!غیر )تشخیص|'
        r'(?<!غير )تشخيصِ|(?<!غير )تشخيصي|(?<!غير )تشخيص|'
        r'الزائمر|ڈیمینشیا|دماغی مرض|نقصان|ڊيمينشيا|دماغي بيماري',
        caseSensitive: false,
      );

      // Verify expRepeatedExposureAssistedCaveat is emitted when >= 1 prior response-backed assisted session exists.
      expect(
        allExplanations.any(
          (e) =>
              e.sourceSessionId == 's-m1-3-incomp' &&
              e.templateKey == 'expRepeatedExposureAssistedCaveat',
        ),
        isTrue,
      );
      final assistedCaveatItem = allExplanations.firstWhere(
        (e) =>
            e.sourceSessionId == 's-m1-3-incomp' &&
            e.templateKey == 'expRepeatedExposureAssistedCaveat',
      );
      for (final l10n in locales) {
        final assistedRendered = AnalyticsL10n.resolveExplanation(
          l10n,
          assistedCaveatItem,
        );
        expect(assistedRendered, contains('\u20661\u2069')); // priorAssisted
        expect(assistedRendered, contains('\u20662\u2069')); // priorTrials & priorCompleted
      }

      for (final l10n in locales) {
        // Legitimate non-diagnostic disclaimer in core localization must still be preserved.
        expect(l10n.researchDisclaimerBody.isNotEmpty, isTrue);

        for (final item in allExplanations) {
          final rendered = AnalyticsL10n.resolveExplanation(l10n, item);
          expect(rendered.trim().isNotEmpty, isTrue);
          expect(rendered, isNot(equals(item.templateKey)));
          expect(RegExp(r'\{[a-zA-Z0-9_]+\}').hasMatch(rendered), isFalse,
              reason: 'Unresolved placeholder in ${l10n.localeName}: $rendered');
          expect(
            forbiddenClaims.hasMatch(rendered),
            isFalse,
            reason:
                'Forbidden clinical claim detected in ${l10n.localeName}: $rendered',
          );
        }
      }
    },
  );
}
