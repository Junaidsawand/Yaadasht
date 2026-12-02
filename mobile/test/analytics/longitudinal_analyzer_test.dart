import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:yaadasht_app/core/database/app_database.dart';
import 'package:yaadasht_app/features/analytics/analysis_result_model.dart';
import 'package:yaadasht_app/features/analytics/analytics_repository.dart';
import 'package:yaadasht_app/features/analytics/analytics_service.dart';
import 'package:yaadasht_app/features/analytics/data_quality_validator.dart';
import 'package:yaadasht_app/features/assessments/attention/attention_trial_generator.dart';
import 'package:yaadasht_app/features/assessments/executive/executive_trial_generator.dart';
import 'package:yaadasht_app/features/assessments/memory/memory_trial_generator.dart';
import 'package:yaadasht_app/features/assessments/shared/assessment_models.dart';
import 'package:yaadasht_app/features/assessments/visuospatial/visuospatial_trial_generator.dart';

void main() {
  List<AssessmentResponseRecord> fullResponses(
    String sessionId,
    SessionPlan plan, {
    int rtMs = 1000,
    bool correct = true,
  }) {
    return [
      for (final t in plan.trials)
        AssessmentResponseRecord(
          id: '${sessionId}_${t.sequenceOrder}',
          sessionId: sessionId,
          trialKey: t.trialKey,
          sequenceOrder: t.sequenceOrder,
          attemptNumber: 1,
          isCorrect: correct,
          isMissed: false,
          responseTimeMs: rtMs,
          responsePayloadJson: jsonEncode({
            'tier': t.tier,
            'transitionType': t.payload['transitionType'],
            'positionalMatchRatio': correct ? 1.0 : 0.5,
            'firstResponseLatencyMs': 300,
            'distractorIntrusionCount': 0,
          }),
          respondedAt: 5000 + t.sequenceOrder * 1000,
        ),
    ];
  }

  AssessmentSessionRecord completedSession(
    String id,
    SessionPlan plan, {
    required int startedAt,
    String? planJsonOverride,
    bool includePlan = true,
    int? activityVersion,
  }) {
    return AssessmentSessionRecord(
      id: id,
      profileId: 'p1',
      assessmentTypeId: ActivityCodes.domainFor(plan.activityCode),
      activityCode: plan.activityCode,
      activityVersion: activityVersion ?? plan.activityVersion,
      trialSeed: plan.trialSeed,
      sessionPlanJson: includePlan ? (planJsonOverride ?? plan.toJsonString()) : null,
      activeElapsedMs: 15000,
      localeUsed: 'en',
      assistedByCaregiver: false,
      status: 'completed',
      startedAt: startedAt,
      completedAt: startedAt + 15000,
      totalDurationMs: 15000,
    );
  }

  test('CanonicalConfigSignatureBuilder validates all 8 live activity plans', () {
    final plans = [
      MemoryTrialGenerator.generateObjectRecallPlan(42),
      MemoryTrialGenerator.generatePairMatchPlan(42),
      AttentionTrialGenerator.generateTargetScanPlan(42),
      AttentionTrialGenerator.generateRuleDiscriminationPlan(42),
      ExecutiveTrialGenerator.generateCueSwitchPlan(42),
      ExecutiveTrialGenerator.generateStepSequencingPlan(42),
      VisuospatialTrialGenerator.generatePatternMatrixPlan(42),
      VisuospatialTrialGenerator.generateMentalRotationPlan(42),
    ];

    for (final p in plans) {
      final sig = CanonicalConfigSignatureBuilder.build(p);
      expect(sig.configSignatureValid, isTrue, reason: p.activityCode);
      expect(sig.baseSignatureHash, isNotNull);
      expect(sig.strictSignatureHash, isNotNull);
    }
  });

  test(
    'Blocker 3 E1 fixture: Template A & B share base hash, differ in strict hash, compare with warning, and reject altered stimulus schedules',
    () {
      final planA = ExecutiveTrialGenerator.generateCueSwitchPlan(2); // Template A
      final planB = ExecutiveTrialGenerator.generateCueSwitchPlan(3); // Template B

      final sigA = CanonicalConfigSignatureBuilder.build(planA);
      final sigB = CanonicalConfigSignatureBuilder.build(planB);
      expect(sigA.configSignatureValid, isTrue);
      expect(sigB.configSignatureValid, isTrue);
      expect(sigA.baseSignatureHash, sigB.baseSignatureHash);
      expect(sigA.strictSignatureHash, isNot(sigB.strictSignatureHash));
      expect(sigA.counterbalanceVariant, 'template_A');
      expect(sigB.counterbalanceVariant, 'template_B');

      // Altered schedule preserving 6/6 cue totals & 3x4 stimuli overall,
      // but breaking stimulus-per-transition balance -> rejected!
      final alteredTrials = List<PlannedTrial>.from(planA.trials);
      // Swap stimulus between Trial 0 (baseline large_circle) and Trial 1 (repeat small_circle).
      final t0Payload = Map<String, Object?>.from(alteredTrials[0].payload);
      final t1Payload = Map<String, Object?>.from(alteredTrials[1].payload);
      final t0Size = t0Payload['stimulusSize'];
      t0Payload['stimulusSize'] = t1Payload['stimulusSize'];
      t1Payload['stimulusSize'] = t0Size;
      alteredTrials[0] = PlannedTrial(
        trialKey: alteredTrials[0].trialKey,
        sequenceOrder: 0,
        tier: alteredTrials[0].tier,
        responseWindowMs: alteredTrials[0].responseWindowMs,
        payload: t0Payload,
      );
      alteredTrials[1] = PlannedTrial(
        trialKey: alteredTrials[1].trialKey,
        sequenceOrder: 1,
        tier: alteredTrials[1].tier,
        responseWindowMs: alteredTrials[1].responseWindowMs,
        payload: t1Payload,
      );
      final alteredSig = CanonicalConfigSignatureBuilder.build(
        SessionPlan(
          activityCode: planA.activityCode,
          activityVersion: planA.activityVersion,
          trialSeed: 99,
          trials: alteredTrials,
        ),
      );
      expect(alteredSig.configSignatureValid, isFalse);
      expect(alteredSig.baseSignatureHash, isNull);

      final service = AnalyticsService(_FakeRepo(), nowEpochMs: () => 1);
      final bundle = service.analyzeSnapshot(
        ProfileTelemetrySnapshot(
          profileId: 'p1',
          sessions: [
            PersistedSessionTelemetry(
              session: completedSession('a', planA, startedAt: 1000),
              responses: fullResponses('a', planA, rtMs: 1000),
            ),
            PersistedSessionTelemetry(
              session: completedSession('b', planB, startedAt: 50000),
              responses: fullResponses('b', planB, rtMs: 900),
            ),
          ],
        ),
      );
      final cmp =
          bundle.payload.comparisonsByActivity[ActivityCodes.executiveCueSwitch]!
              .firstWhere((c) => c.metricId == 'session.mean_rt_ms');
      expect(cmp.comparability, ComparabilityStatus.comparableWithWarnings);
      expect(
        cmp.warningCodes,
        contains(AnalyticsConstants.cmpWarnCounterbalancedTemplateShift),
      );
    },
  );

  test(
    'Blocker 4 E2 keeps distinct numeral sets separate while normalizing shuffled tilePositions',
    () {
      final p1 = ExecutiveTrialGenerator.generateStepSequencingPlan(10);
      final p2 = ExecutiveTrialGenerator.generateStepSequencingPlan(99);
      final sig1 = CanonicalConfigSignatureBuilder.build(p1);
      final sig2 = CanonicalConfigSignatureBuilder.build(p2);
      expect(sig1.baseSignatureHash, sig2.baseSignatureHash);

      // Modify expectedSequence of trial 0 to [1, 2, 3, 5] while maintaining rule validity ->
      // baseSignatureHash MUST differ!
      final modTrials = List<PlannedTrial>.from(p1.trials);
      final tp = Map<String, Object?>.from(modTrials[0].payload);
      tp['tilePositions'] = {'0': 5, '1': 2, '2': 1, '3': 3};
      tp['expectedSequence'] = [1, 2, 3, 5];
      modTrials[0] = PlannedTrial(
        trialKey: modTrials[0].trialKey,
        sequenceOrder: 0,
        tier: 1,
        responseWindowMs: 25000,
        payload: tp,
      );
      final sigMod = CanonicalConfigSignatureBuilder.build(
        SessionPlan(
          activityCode: p1.activityCode,
          activityVersion: 1,
          trialSeed: 10,
          trials: modTrials,
        ),
      );
      expect(sigMod.configSignatureValid, isTrue);
      expect(sigMod.baseSignatureHash, isNot(sig1.baseSignatureHash));
    },
  );

  test(
    'baseline selection never substitutes blocked intermediate sessions and empty abandoned prior session does not trigger exposure caveat',
    () {
      final e2a = ExecutiveTrialGenerator.generateStepSequencingPlan(11);
      final e2b = ExecutiveTrialGenerator.generateStepSequencingPlan(22);

      // Session 0: empty abandoned (0 responses) -> MUST NOT trigger familiarity caveat!
      final s0EmptyAbandoned = AssessmentSessionRecord(
        id: 's0-abandoned',
        profileId: 'p1',
        assessmentTypeId: 'executive',
        activityCode: ActivityCodes.executiveStepSequencing,
        activityVersion: 1,
        trialSeed: 5,
        sessionPlanJson: e2a.toJsonString(),
        activeElapsedMs: 0,
        localeUsed: 'en',
        assistedByCaregiver: false,
        status: 'abandoned',
        startedAt: 500,
        completedAt: null,
        totalDurationMs: null,
      );

      // Session 1: valid completed baseline.
      final s1 = completedSession('s1', e2a, startedAt: 10000);
      // Session 2: completed without plan (missing plan makes it notComparable!).
      final s2MissingPlan = completedSession(
        's2-noplan',
        e2b,
        startedAt: 20000,
        includePlan: false,
      );
      // Session 3: valid completed target.
      final s3 = completedSession('s3', e2b, startedAt: 30000);

      final service = AnalyticsService(_FakeRepo(), nowEpochMs: () => 1);
      final bundle = service.analyzeSnapshot(
        ProfileTelemetrySnapshot(
          profileId: 'p1',
          sessions: [
            PersistedSessionTelemetry(session: s0EmptyAbandoned, responses: const []),
            PersistedSessionTelemetry(session: s1, responses: fullResponses('s1', e2a, rtMs: 2000)),
            PersistedSessionTelemetry(session: s2MissingPlan, responses: fullResponses('s2-noplan', e2b, rtMs: 1800)),
            PersistedSessionTelemetry(session: s3, responses: fullResponses('s3', e2b, rtMs: 1500)),
          ],
        ),
      );

      final s1Analytics = bundle.payload.sessionAnalyses.firstWhere((s) => s.sessionId == 's1');
      expect(s1Analytics.exposureStatus, ExposureEvidenceStatus.unverifiedPriorAttemptOnly);
      expect(s1Analytics.priorSessionRecordCount, 1);
      expect(s1Analytics.priorSessionsWithRecordedTrialsCount, 0);

      final cmps = bundle.payload.comparisonsByActivity[ActivityCodes.executiveStepSequencing]!;
      // Primary previous_session compares s2MissingPlan -> s3 -> notComparable!
      final prevAcc = cmps.firstWhere(
        (c) =>
            c.comparisonRole == ComparisonRole.previousSession &&
            c.metricId == 'session.scheduled_accuracy_pct',
      );
      expect(prevAcc.comparability, ComparabilityStatus.notComparable);
      expect(prevAcc.incomparabilityReasonCode, AnalyticsConstants.cmpMissingSessionPlan);

      // Secondary cohortAdjacent compares s1 -> s3 cleanly (skipping s2).
      final cohortAdj = cmps.firstWhere(
        (c) =>
            c.comparisonRole == ComparisonRole.cohortAdjacent &&
            c.metricId == 'session.mean_rt_ms',
      );
      expect(cohortAdj.baselineSessionId, 's1');
      expect(cohortAdj.skippedInterveningCompletedCount, 1);
      expect(cohortAdj.absoluteDelta, closeTo(-500.0, 1e-6));
      expect(cohortAdj.relativeDeltaPct, closeTo(-25.0, 1e-6));
      expect(cohortAdj.direction, ChangeDirection.decreased);

      // Earliest valid baseline is s1 -> s3 too.
      final earliest = cmps.firstWhere(
        (c) =>
            c.comparisonRole == ComparisonRole.earliestValidBaseline &&
            c.metricId == 'session.mean_rt_ms',
      );
      expect(earliest.baselineSessionId, 's1');
      expect(earliest.warningCodes, contains(AnalyticsConstants.cmpWarnRepeatedExposure));
    },
  );

  test(
    'Audit 1 & 6 matrix: handles single valid session (no fabricated baseline ID), [S1, S2, S3 Blocked, S4], version mismatch, invalid sig, intermediate metric gap, skipped incomplete counts, and zero-response completed vs assisted prior exposure',
    () {
      final service = AnalyticsService(_FakeRepo(), nowEpochMs: () => 1);
      final e1a = ExecutiveTrialGenerator.generateCueSwitchPlan(2);
      final e1b = ExecutiveTrialGenerator.generateCueSwitchPlan(3);

      // A. Single valid completed session -> earliestValidBaseline uses CMP_NO_PRIOR_COMPARABLE_SESSION with baselineSessionId == null.
      final singleBundle = service.analyzeSnapshot(
        ProfileTelemetrySnapshot(
          profileId: 'p1',
          sessions: [
            PersistedSessionTelemetry(
              session: completedSession('solo', e1a, startedAt: 1000),
              responses: fullResponses('solo', e1a, rtMs: 1000),
            ),
          ],
        ),
      );
      final soloCmps =
          singleBundle.payload.comparisonsByActivity[ActivityCodes.executiveCueSwitch]!;
      expect(
        soloCmps.any((c) => c.comparisonRole == ComparisonRole.previousSession),
        isFalse,
      );
      final soloBase = soloCmps.firstWhere(
        (c) =>
            c.comparisonRole == ComparisonRole.earliestValidBaseline &&
            c.metricId == 'session.mean_rt_ms',
      );
      expect(soloBase.comparability, ComparabilityStatus.notComparable);
      expect(
        soloBase.incomparabilityReasonCode,
        AnalyticsConstants.cmpNoPriorComparableSession,
      );
      expect(soloBase.baselineSessionId, isNull);
      expect(soloBase.baselineStartedAtEpochMs, isNull);

      // B. Exact Audit 1 trace: [S1 Valid, S2 Valid, S3 Blocked (duplicate row), S_abandoned, S4 Valid]
      final s3BlockedResponses = [
        ...fullResponses('s3-blk', e1a, rtMs: 900),
        fullResponses('s3-blk', e1a, rtMs: 900).first, // duplicate trialKey -> blocking DQ error
      ];
      final sAbandoned = AssessmentSessionRecord(
        id: 's-abandoned-mid',
        profileId: 'p1',
        assessmentTypeId: 'executive',
        activityCode: ActivityCodes.executiveCueSwitch,
        activityVersion: 1,
        trialSeed: 99,
        sessionPlanJson: e1a.toJsonString(),
        activeElapsedMs: 1000,
        localeUsed: 'en',
        assistedByCaregiver: false,
        status: 'abandoned',
        startedAt: 35000,
        completedAt: null,
        totalDurationMs: null,
      );
      final audit1Bundle = service.analyzeSnapshot(
        ProfileTelemetrySnapshot(
          profileId: 'p1',
          sessions: [
            PersistedSessionTelemetry(
              session: completedSession('s1', e1a, startedAt: 10000),
              responses: fullResponses('s1', e1a, rtMs: 1200),
            ),
            PersistedSessionTelemetry(
              session: completedSession('s2', e1b, startedAt: 20000),
              responses: fullResponses('s2', e1b, rtMs: 1100),
            ),
            PersistedSessionTelemetry(
              session: completedSession('s3-blk', e1a, startedAt: 30000),
              responses: s3BlockedResponses,
            ),
            PersistedSessionTelemetry(
              session: sAbandoned,
              responses: [fullResponses('s-abandoned-mid', e1a, rtMs: 950).first],
            ),
            PersistedSessionTelemetry(
              session: completedSession('s4', e1a, startedAt: 40000),
              responses: fullResponses('s4', e1a, rtMs: 900),
            ),
          ],
        ),
      );
      final a1Cmps =
          audit1Bundle.payload.comparisonsByActivity[ActivityCodes.executiveCueSwitch]!;
      final prevS4 = a1Cmps.firstWhere(
        (c) =>
            c.comparisonRole == ComparisonRole.previousSession &&
            c.metricId == 'session.mean_rt_ms',
      );
      expect(prevS4.baselineSessionId, 's3-blk');
      expect(prevS4.comparability, ComparabilityStatus.notComparable);
      expect(prevS4.incomparabilityReasonCode, AnalyticsConstants.cmpBlockingDqError);
      expect(prevS4.isAdjacentCompletedSession, isTrue);
      expect(prevS4.skippedIncompleteAttemptCount, 1);

      final adjS4 = a1Cmps.firstWhere(
        (c) =>
            c.comparisonRole == ComparisonRole.cohortAdjacent &&
            c.metricId == 'session.mean_rt_ms',
      );
      expect(adjS4.baselineSessionId, 's2');
      expect(adjS4.skippedInterveningCompletedCount, 1);
      expect(adjS4.skippedIncompleteAttemptCount, 1);

      final baseS4 = a1Cmps.firstWhere(
        (c) =>
            c.comparisonRole == ComparisonRole.earliestValidBaseline &&
            c.metricId == 'session.mean_rt_ms',
      );
      expect(baseS4.baselineSessionId, 's1');
      expect(baseS4.skippedInterveningCompletedCount, 2);

      // C. Version mismatch + invalid config signature + intermediate metric shortfall (no skipping back).
      final badSigPlan = SessionPlan(
        activityCode: ActivityCodes.executiveCueSwitch,
        activityVersion: 1,
        trialSeed: 1,
        trials: [e1a.trials.first], // invalid 1-trial plan
      );
      final e2a = ExecutiveTrialGenerator.generateStepSequencingPlan(11);
      final mismatchBundle = service.analyzeSnapshot(
        ProfileTelemetrySnapshot(
          profileId: 'p1',
          sessions: [
            PersistedSessionTelemetry(
              session: completedSession('v1-old', e1a, startedAt: 1000, activityVersion: 1),
              responses: fullResponses('v1-old', e1a, rtMs: 1000),
            ),
            PersistedSessionTelemetry(
              session: completedSession('v2-new', e1a, startedAt: 2000, activityVersion: 2),
              responses: fullResponses('v2-new', e1a, rtMs: 900),
            ),
            // Intermediate E2 session with only 1 valid RT -> consistency withheld; S3 compares against S2 -> insufficientData!
            PersistedSessionTelemetry(
              session: completedSession('e2-1', e2a, startedAt: 1000),
              responses: fullResponses('e2-1', e2a, rtMs: 1000),
            ),
            PersistedSessionTelemetry(
              session: completedSession('e2-2-1rt', e2a, startedAt: 2000),
              responses: [fullResponses('e2-2-1rt', e2a, rtMs: 1000).first],
            ),
            PersistedSessionTelemetry(
              session: completedSession('e2-3', e2a, startedAt: 3000),
              responses: fullResponses('e2-3', e2a, rtMs: 850),
            ),
            // M1 invalid config signature preceding valid V1/M1? Let's test badSig -> goodSig E1 under diff profile or activity below.
          ],
        ),
      );
      final v2Prev =
          mismatchBundle.payload.comparisonsByActivity[ActivityCodes.executiveCueSwitch]!
              .firstWhere(
                (c) =>
                    c.comparisonRole == ComparisonRole.previousSession &&
                    c.metricId == 'session.mean_rt_ms',
              );
      expect(v2Prev.comparability, ComparabilityStatus.notComparable);
      expect(
        v2Prev.incomparabilityReasonCode,
        AnalyticsConstants.cmpIncompatibleActivityVersion,
      );

      final e2PrevCons =
          mismatchBundle.payload.comparisonsByActivity[ActivityCodes.executiveStepSequencing]!
              .firstWhere(
                (c) =>
                    c.comparisonRole == ComparisonRole.previousSession &&
                    c.metricId == 'session.response_consistency_index',
              );
      expect(e2PrevCons.baselineSessionId, 'e2-2-1rt');
      expect(e2PrevCons.comparability, ComparabilityStatus.insufficientData);
      expect(
        e2PrevCons.incomparabilityReasonCode,
        AnalyticsConstants.cmpInsufficientObservations,
      );

      // Invalid config signature on prior completed session -> CMP_INVALID_CONFIG_SIGNATURE.
      final badSigBundle = service.analyzeSnapshot(
        ProfileTelemetrySnapshot(
          profileId: 'p2',
          sessions: [
            PersistedSessionTelemetry(
              session: AssessmentSessionRecord(
                id: 'bad-sig',
                profileId: 'p2',
                assessmentTypeId: 'executive',
                activityCode: ActivityCodes.executiveCueSwitch,
                activityVersion: 1,
                trialSeed: 1,
                sessionPlanJson: badSigPlan.toJsonString(),
                activeElapsedMs: 5000,
                localeUsed: 'en',
                assistedByCaregiver: false,
                status: 'completed',
                startedAt: 1000,
                completedAt: 6000,
                totalDurationMs: 5000,
              ),
              responses: fullResponses('bad-sig', badSigPlan, rtMs: 900),
            ),
            PersistedSessionTelemetry(
              session: AssessmentSessionRecord(
                id: 'good-after-bad',
                profileId: 'p2',
                assessmentTypeId: 'executive',
                activityCode: ActivityCodes.executiveCueSwitch,
                activityVersion: 1,
                trialSeed: 2,
                sessionPlanJson: e1a.toJsonString(),
                activeElapsedMs: 12000,
                localeUsed: 'en',
                assistedByCaregiver: false,
                status: 'completed',
                startedAt: 10000,
                completedAt: 22000,
                totalDurationMs: 12000,
              ),
              responses: fullResponses('good-after-bad', e1a, rtMs: 900),
            ),
          ],
        ),
      );
      final badPrev =
          badSigBundle.payload.comparisonsByActivity[ActivityCodes.executiveCueSwitch]!
              .firstWhere(
                (c) =>
                    c.comparisonRole == ComparisonRole.previousSession &&
                    c.metricId == 'session.mean_rt_ms',
              );
      expect(
        badPrev.incomparabilityReasonCode,
        AnalyticsConstants.cmpInvalidConfigSignature,
      );

      // D. Completed 0-response session prior to valid session: counts in priorCompletedSessionCount
      //    but NOT priorSessionsWithRecordedTrialsCount, yielding unverifiedPriorAttemptOnly & no exposure caveat.
      final zeroCompBundle = service.analyzeSnapshot(
        ProfileTelemetrySnapshot(
          profileId: 'p3',
          sessions: [
            PersistedSessionTelemetry(
              session: completedSession('comp-0-resp', e1a, startedAt: 1000),
              responses: const [],
            ),
            PersistedSessionTelemetry(
              session: completedSession('comp-next', e1a, startedAt: 10000),
              responses: fullResponses('comp-next', e1a, rtMs: 900),
            ),
          ],
        ),
      );
      final nextSess = zeroCompBundle.payload.sessionAnalyses.last;
      expect(nextSess.priorCompletedSessionCount, 1);
      expect(nextSess.priorSessionsWithRecordedTrialsCount, 0);
      expect(nextSess.exposureStatus, ExposureEvidenceStatus.unverifiedPriorAttemptOnly);
      expect(
        nextSess.explanations.any((e) => e.category == 'repeated_exposure_caveat'),
        isFalse,
      );
    },
  );
}

class _FakeRepo implements AnalyticsRepository {
  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}
