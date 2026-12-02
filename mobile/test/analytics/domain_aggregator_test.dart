import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:yaadasht_app/core/database/app_database.dart';
import 'package:yaadasht_app/features/analytics/analysis_result_model.dart';
import 'package:yaadasht_app/features/analytics/analytics_repository.dart';
import 'package:yaadasht_app/features/analytics/analytics_service.dart';
import 'package:yaadasht_app/features/assessments/executive/executive_trial_generator.dart';
import 'package:yaadasht_app/features/assessments/memory/memory_trial_generator.dart';
import 'package:yaadasht_app/features/assessments/shared/assessment_models.dart';

void main() {
  List<AssessmentResponseRecord> exactResponses(
    String sessionId,
    SessionPlan plan,
  ) {
    return [
      for (final t in plan.trials)
        AssessmentResponseRecord(
          id: '${sessionId}_${t.sequenceOrder}',
          sessionId: sessionId,
          trialKey: t.trialKey,
          sequenceOrder: t.sequenceOrder,
          attemptNumber: 1,
          isCorrect: true,
          isMissed: false,
          responseTimeMs: 950,
          responsePayloadJson: jsonEncode({
            'tier': t.tier,
            'transitionType': t.payload['transitionType'],
            'partialRecallRatio': 1.0,
            'hits': 2,
            'omissions': 0,
            'falsePositives': 0,
            'positionalMatchRatio': 1.0,
            'firstResponseLatencyMs': 350,
            'distractorIntrusionCount': 0,
          }),
          respondedAt: 10000 + t.sequenceOrder * 1000,
        ),
    ];
  }

  test(
    'separates latestValidCompletedSession from blocked/incomplete latestChronologicalSession and never blends domain scores',
    () {
      final exec1Plan = ExecutiveTrialGenerator.generateCueSwitchPlan(2);
      final exec2Plan = ExecutiveTrialGenerator.generateCueSwitchPlan(4);
      final memPlan = MemoryTrialGenerator.generateObjectRecallPlan(42);

      // Session 1 (E1 valid), Session 2 (E1 valid), Session 3 (E1 duplicate-blocked!), Session M1 (valid partial memory).
      final s1 = AssessmentSessionRecord(
        id: 's-e1-1',
        profileId: 'p1',
        assessmentTypeId: 'executive',
        activityCode: ActivityCodes.executiveCueSwitch,
        activityVersion: 1,
        trialSeed: 2,
        sessionPlanJson: exec1Plan.toJsonString(),
        activeElapsedMs: 12000,
        localeUsed: 'en',
        assistedByCaregiver: false,
        status: 'completed',
        startedAt: 1000,
        completedAt: 13000,
        totalDurationMs: 12000,
      );
      final s2 = AssessmentSessionRecord(
        id: 's-e1-2',
        profileId: 'p1',
        assessmentTypeId: 'executive',
        activityCode: ActivityCodes.executiveCueSwitch,
        activityVersion: 1,
        trialSeed: 4,
        sessionPlanJson: exec2Plan.toJsonString(),
        activeElapsedMs: 11000,
        localeUsed: 'en',
        assistedByCaregiver: false,
        status: 'completed',
        startedAt: 20000,
        completedAt: 31000,
        totalDurationMs: 11000,
      );
      final s3Blocked = AssessmentSessionRecord(
        id: 's-e1-3-blocked',
        profileId: 'p1',
        assessmentTypeId: 'executive',
        activityCode: ActivityCodes.executiveCueSwitch,
        activityVersion: 1,
        trialSeed: 6,
        sessionPlanJson: exec2Plan.toJsonString(),
        activeElapsedMs: 10000,
        localeUsed: 'en',
        assistedByCaregiver: false,
        status: 'completed',
        startedAt: 40000,
        completedAt: 50000,
        totalDurationMs: 10000,
      );
      final s3ResponsesWithDup = [
        ...exactResponses('s-e1-3-blocked', exec2Plan),
        // Duplicate sequenceOrder/trialKey -> blocking DQ error!
        exactResponses('s-e1-3-blocked', exec2Plan).first,
      ];

      final sMem = AssessmentSessionRecord(
        id: 's-m1-1',
        profileId: 'p1',
        assessmentTypeId: 'memory',
        activityCode: ActivityCodes.memoryObjectRecall,
        activityVersion: 1,
        trialSeed: 42,
        sessionPlanJson: memPlan.toJsonString(),
        activeElapsedMs: 15000,
        localeUsed: 'en',
        assistedByCaregiver: false,
        status: 'completed',
        startedAt: 60000,
        completedAt: 75000,
        totalDurationMs: 15000,
      );

      final service = AnalyticsService(
        _FakeRepo(),
        nowEpochMs: () => 999999,
      );
      final bundle = service.analyzeSnapshot(
        ProfileTelemetrySnapshot(
          profileId: 'p1',
          sessions: [
            PersistedSessionTelemetry(
              session: s1,
              responses: exactResponses('s-e1-1', exec1Plan),
            ),
            PersistedSessionTelemetry(
              session: s2,
              responses: exactResponses('s-e1-2', exec2Plan),
            ),
            PersistedSessionTelemetry(
              session: s3Blocked,
              responses: s3ResponsesWithDup,
            ),
            PersistedSessionTelemetry(
              session: sMem,
              responses: exactResponses('s-m1-1', memPlan),
            ),
          ],
        ),
      );

      final execDom = bundle.payload.domainAnalyses['executive']!;
      expect(execDom.isConstructValidated, isFalse);
      expect(execDom.coverageStatus, DomainCoverageStatus.partialCoverage);
      expect(execDom.coveredActivityCodes, [ActivityCodes.executiveCueSwitch]);
      expect(execDom.missingActivityCodes, [
        ActivityCodes.executiveStepSequencing,
      ]);
      expect(execDom.validCompletedSessionCount, 2);
      expect(
        execDom.blockedOrIncompleteCountByActivity[ActivityCodes.executiveCueSwitch],
        1,
      );
      // Session 2 remains latestValidCompleted; Session 3 is flagged cleanly in latestChronological!
      expect(
        execDom.latestValidCompletedSessionByActivity[ActivityCodes.executiveCueSwitch]!
            .sessionId,
        's-e1-2',
      );
      final latestChron =
          execDom.latestChronologicalSessionStatusByActivity[ActivityCodes.executiveCueSwitch]!;
      expect(latestChron.sessionId, 's-e1-3-blocked');
      expect(latestChron.hasBlockingErrors, isTrue);
      expect(latestChron.isSupersededByOlderValidSession, isTrue);

      final visDom = bundle.payload.domainAnalyses['visuospatial']!;
      expect(visDom.coverageStatus, DomainCoverageStatus.empty);

      final memDom = bundle.payload.domainAnalyses['memory']!;
      expect(memDom.coverageStatus, DomainCoverageStatus.partialCoverage);
      expect(memDom.missingActivityCodes, [ActivityCodes.memoryPairMatch]);

      // Incomplete (abandoned) latest session supersedes valid session status cleanly without overwriting valid analytics.
      final sMemAbandoned = AssessmentSessionRecord(
        id: 's-m1-2-abandoned',
        profileId: 'p1',
        assessmentTypeId: 'memory',
        activityCode: ActivityCodes.memoryObjectRecall,
        activityVersion: 1,
        trialSeed: 42,
        sessionPlanJson: memPlan.toJsonString(),
        activeElapsedMs: 2000,
        localeUsed: 'en',
        assistedByCaregiver: false,
        status: 'abandoned',
        startedAt: 90000,
        completedAt: null,
        totalDurationMs: null,
      );
      final abBundle = service.analyzeSnapshot(
        ProfileTelemetrySnapshot(
          profileId: 'p1',
          sessions: [
            PersistedSessionTelemetry(
              session: sMem,
              responses: exactResponses('s-m1-1', memPlan),
            ),
            PersistedSessionTelemetry(
              session: sMemAbandoned,
              responses: const [],
            ),
          ],
        ),
      );
      final memDomAb = abBundle.payload.domainAnalyses['memory']!;
      expect(
        memDomAb.latestValidCompletedSessionByActivity[ActivityCodes.memoryObjectRecall]!
            .sessionId,
        's-m1-1',
      );
      final memChron =
          memDomAb.latestChronologicalSessionStatusByActivity[ActivityCodes.memoryObjectRecall]!;
      expect(memChron.sessionId, 's-m1-2-abandoned');
      expect(memChron.status, 'abandoned');
      expect(memChron.isSupersededByOlderValidSession, isTrue);
    },
  );
}

class _FakeRepo implements AnalyticsRepository {
  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}
