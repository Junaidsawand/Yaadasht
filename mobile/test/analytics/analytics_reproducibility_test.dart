import 'dart:convert';

import 'package:drift/drift.dart' show Value, driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yaadasht_app/core/database/app_database.dart';
import 'package:yaadasht_app/core/database/profile_repository.dart';
import 'package:yaadasht_app/features/analytics/analysis_result_model.dart';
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

  Map<String, Object?> payloadForTrial(
    String activityCode,
    PlannedTrial t,
    int idx,
  ) {
    return switch (activityCode) {
      ActivityCodes.memoryObjectRecall => {
        'tier': t.tier,
        'partialRecallRatio': idx.isEven ? 1.0 : 0.5,
        'hits': idx.isEven ? 2 : 1,
        'omissions': idx.isEven ? 0 : 1,
        'falsePositives': 0,
      },
      ActivityCodes.attentionTargetScan => {
        'tier': t.tier,
        'partialHitRatio': idx.isEven ? 1.0 : 0.5,
        'hits': idx.isEven ? 2 : 1,
        'omissions': idx.isEven ? 0 : 1,
        'commissionErrors': 0,
      },
      ActivityCodes.executiveCueSwitch => {
        'tier': t.tier,
        'transitionType': t.payload['transitionType'],
        'selectedChoice': t.payload['expectedChoice'],
      },
      ActivityCodes.executiveStepSequencing => {
        'tier': t.tier,
        'positionalMatchRatio': idx.isEven ? 1.0 : 0.5,
        'firstResponseLatencyMs': 310,
        'distractorIntrusionCount': 0,
      },
      ActivityCodes.visuospatialPatternMatrix => {
        'tier': t.tier,
        'hits': idx.isEven ? 3 : 2,
        'omissions': idx.isEven ? 0 : 1,
        'falseAlarms': 0,
        'partialPatternRatio': idx.isEven ? 1.0 : 0.5,
        'jaccardOverlap': idx.isEven ? 1.0 : 0.5,
      },
      ActivityCodes.visuospatialMentalRotation => {
        'tier': t.tier,
        'complexityBlocks': t.payload['complexityBlocks'],
        'angularDisparityDeg': t.payload['angularDisparityDeg'],
        'selectedRole': idx.isEven ? 'target' : 'mirror',
        'pickedMirrorError': !idx.isEven,
      },
      _ => {'tier': t.tier},
    };
  }

  test(
    'CanonicalJsonCodec passes NIST vectors, handles numbers/escaping, and rejects NaN/Inf/non-String keys',
    () {
      expect(
        CanonicalJsonCodec.sha256Hex(utf8.encode('')),
        'e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855',
      );
      expect(
        CanonicalJsonCodec.sha256Hex(utf8.encode('abc')),
        'ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad',
      );

      // -0.0, 0.0, integer-valued doubles vs int parity across VM/JS.
      final a = {
        'z': -0.0,
        'a': {'d': 1, 'b': 2},
      };
      final b = {
        'a': {'b': 2, 'd': 1},
        'z': 0.0,
      };
      final c = {
        'a': {'b': 2, 'd': 1},
        'z': 0,
      };
      expect(CanonicalJsonCodec.encode(a), '{"a":{"b":2,"d":1},"z":0}');
      expect(CanonicalJsonCodec.encode(b), CanonicalJsonCodec.encode(a));
      expect(CanonicalJsonCodec.encode(c), CanonicalJsonCodec.encode(a));
      expect(
        CanonicalJsonCodec.sha256HexOfJson(a),
        CanonicalJsonCodec.sha256HexOfJson(b),
      );
      expect(
        CanonicalJsonCodec.encode({'whole': 100.0, 'neg': -42.0}),
        '{"neg":-42,"whole":100}',
      );

      // Fractional, extreme finite, nested collections, null/bool, Unicode, and control chars.
      final complex = {
        'small': 1e-12,
        'large': 9007199254740991.0,
        'frac': 68.75,
        'flags': [true, false, null],
        'text': 'یادداشت\t\n"quoted"\\\u0007سنڌي',
        'nested': [
          {'k2': 2, 'k1': 1},
        ],
      };
      final encoded = CanonicalJsonCodec.encode(complex);
      expect(encoded, contains('"frac":68.75'));
      expect(encoded, contains('"flags":[true,false,null]'));
      expect(encoded, contains('"large":9007199254740991'));
      expect(encoded, contains('\\t\\n\\"quoted\\"\\\\\\u0007'));

      // Non-finite doubles fail predictably with CanonicalSerializationException.
      for (final badDouble in [
        double.nan,
        double.infinity,
        double.negativeInfinity,
      ]) {
        expect(
          () => CanonicalJsonCodec.encode({'x': badDouble}),
          throwsA(isA<CanonicalSerializationException>()),
        );
      }

      // Non-String map keys fail explicitly rather than turning values into null.
      expect(
        () => CanonicalJsonCodec.encode({1: 'one'}),
        throwsA(isA<CanonicalSerializationException>()),
      );

      // MetricObservation withholds non-finite doubles cleanly before canonical JSON.
      final nonFiniteObs = MetricObservation(
        metricId: 'test.metric',
        category: MetricCategory.accuracy,
        value: double.nan,
        unit: '%',
        isExploratory: false,
        eligibility: MetricEligibility(
          metricId: 'test.metric',
          status: EligibilityStatus.eligible,
          validObservationCount: 1,
          requiredMinimumObservations: 1,
        ),
        sourceField: 'test',
        formulaId: 'FORMULA_TEST',
      );
      expect(nonFiniteObs.isAvailable, isFalse);
      expect(nonFiniteObs.value, isNull);
      expect(
        nonFiniteObs.eligibility.reasonCode,
        AnalyticsConstants.eligNonFiniteValue,
      );
      expect(() => CanonicalJsonCodec.encode(nonFiniteObs.toJson()), returnsNormally);
    },
  );

  Future<void> seedProfileSession(
    AppDatabase db, {
    required String profileId,
    required String sessionId,
    required SessionPlan plan,
    required int startedAt,
    required List<int> responseInsertOrder,
  }) async {
    await db.into(db.assessmentSessions).insert(
      AssessmentSessionsCompanion.insert(
        id: sessionId,
        profileId: profileId,
        assessmentTypeId: ActivityCodes.domainFor(plan.activityCode),
        activityCode: Value(plan.activityCode),
        activityVersion: Value(plan.activityVersion),
        trialSeed: Value(plan.trialSeed),
        sessionPlanJson: Value(plan.toJsonString()),
        activeElapsedMs: const Value(12000),
        localeUsed: 'en',
        assistedByCaregiver: const Value(false),
        status: const Value('completed'),
        startedAt: startedAt,
        completedAt: Value(startedAt + 12000),
        totalDurationMs: const Value(12000),
      ),
    );

    await db.batch((batch) {
      batch.insertAll(db.assessmentResponses, [
        for (final idx in responseInsertOrder)
          AssessmentResponsesCompanion.insert(
            id: '${sessionId}_$idx',
            sessionId: sessionId,
            trialKey: plan.trials[idx].trialKey,
            sequenceOrder: plan.trials[idx].sequenceOrder,
            attemptNumber: const Value(1),
            isCorrect: idx.isEven,
            isMissed: const Value(false),
            responseTimeMs: 800 + idx * 75,
            responsePayloadJson: Value(
              jsonEncode(
                payloadForTrial(plan.activityCode, plan.trials[idx], idx),
              ),
            ),
            respondedAt: startedAt + 1000 + idx * 500,
          ),
      ]);
    });
  }

  test(
    'Drift end-to-end persistence guarantees bit-identical canonical JSON across insertion order & timestamps and enforces profile isolation',
    () async {
      final db1 = AppDatabase.forTesting(NativeDatabase.memory());
      final db2 = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db1.close);
      addTearDown(db2.close);

      for (final db in [db1, db2]) {
        await ProfileRepository(db).createProfile(
          id: 'p-alpha',
          displayName: 'Alpha',
          role: 'older_adult',
          preferredLocale: 'ur',
          largeTextEnabled: false,
        );
        await ProfileRepository(db).createProfile(
          id: 'p-beta',
          displayName: 'Beta',
          role: 'older_adult',
          preferredLocale: 'sd',
          largeTextEnabled: false,
        );
      }

      final plans = [
        MemoryTrialGenerator.generateObjectRecallPlan(11),
        AttentionTrialGenerator.generateTargetScanPlan(12),
        ExecutiveTrialGenerator.generateCueSwitchPlan(2),
        VisuospatialTrialGenerator.generateMentalRotationPlan(14),
      ];

      for (var i = 0; i < plans.length; i++) {
        final order = List.generate(plans[i].trials.length, (k) => k);
        await seedProfileSession(
          db1,
          profileId: 'p-alpha',
          sessionId: 'alpha-s-$i',
          plan: plans[i],
          startedAt: 10000 + i * 50000,
          responseInsertOrder: order,
        );
      }
      await seedProfileSession(
        db1,
        profileId: 'p-beta',
        sessionId: 'beta-only-session',
        plan: plans.first,
        startedAt: 999999,
        responseInsertOrder: List.generate(plans.first.trials.length, (k) => k),
      );

      for (var i = plans.length - 1; i >= 0; i--) {
        final reverseOrder =
            List.generate(plans[i].trials.length, (k) => k).reversed.toList();
        await seedProfileSession(
          db2,
          profileId: 'p-alpha',
          sessionId: 'alpha-s-$i',
          plan: plans[i],
          startedAt: 10000 + i * 50000,
          responseInsertOrder: reverseOrder,
        );
      }

      final svc1 = AnalyticsService(
        AnalyticsRepository(db1),
        nowEpochMs: () => 1700000001000,
      );
      final svc2 = AnalyticsService(
        AnalyticsRepository(db2),
        nowEpochMs: () => 1800000009999,
      );

      final bundle1 = await svc1.analyzeProfile('p-alpha');
      final bundle2 = await svc2.analyzeProfile('p-alpha');

      expect(bundle1.metadata.generatedAtEpochMs, 1700000001000);
      expect(bundle2.metadata.generatedAtEpochMs, 1800000009999);
      expect(
        bundle1.payload.toCanonicalJson(),
        equals(bundle2.payload.toCanonicalJson()),
      );
      expect(
        CanonicalJsonCodec.sha256Hex(
          utf8.encode(bundle1.payload.toCanonicalJson()),
        ),
        equals(
          CanonicalJsonCodec.sha256Hex(
            utf8.encode(bundle2.payload.toCanonicalJson()),
          ),
        ),
      );
      expect(
        bundle1.payload.sessionAnalyses.any(
          (s) => s.sessionId == 'beta-only-session',
        ),
        isFalse,
      );

      final betaBundle = await svc1.analyzeProfile('p-beta');
      expect(betaBundle.payload.sessionAnalyses.map((s) => s.sessionId), [
        'beta-only-session',
      ]);
    },
  );

  test(
    'analyzeSnapshot sorts unsorted sessions deterministically by (startedAt, completedAt ?? -1, id) before exposure & longitudinal analysis',
    () async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);
      final service = AnalyticsService(
        AnalyticsRepository(db),
        nowEpochMs: () => 1700000000000,
      );

      final p1 = ExecutiveTrialGenerator.generateCueSwitchPlan(2);
      final p2 = ExecutiveTrialGenerator.generateCueSwitchPlan(3);

      PersistedSessionTelemetry buildEntry({
        required String id,
        required SessionPlan plan,
        required int startedAt,
        required int? completedAt,
        required String status,
        required bool assisted,
        required int rtMs,
        bool withResponses = true,
      }) {
        return PersistedSessionTelemetry(
          session: AssessmentSessionRecord(
            id: id,
            profileId: 'p-order',
            assessmentTypeId: 'executive',
            activityCode: plan.activityCode,
            activityVersion: plan.activityVersion,
            trialSeed: plan.trialSeed,
            sessionPlanJson: plan.toJsonString(),
            activeElapsedMs: status == 'completed' ? 12000 : 0,
            localeUsed: 'en',
            assistedByCaregiver: assisted,
            status: status,
            startedAt: startedAt,
            completedAt: completedAt,
            totalDurationMs: status == 'completed' ? 12000 : null,
          ),
          responses:
              withResponses
                  ? [
                    for (var i = 0; i < plan.trials.length; i++)
                      AssessmentResponseRecord(
                        id: '${id}_$i',
                        sessionId: id,
                        trialKey: plan.trials[i].trialKey,
                        sequenceOrder: plan.trials[i].sequenceOrder,
                        attemptNumber: 1,
                        isCorrect: true,
                        isMissed: false,
                        responseTimeMs: rtMs,
                        responsePayloadJson: jsonEncode(
                          payloadForTrial(
                            plan.activityCode,
                            plan.trials[i],
                            i,
                          ),
                        ),
                        respondedAt: startedAt + i * 500,
                      ),
                  ]
                  : const [],
        );
      }

      // Equal startedAt = 10000: incomplete (completedAt: null -> -1) MUST precede completed (15000).
      final sTieIncomplete = buildEntry(
        id: 'z-tie-inc',
        plan: p1,
        startedAt: 10000,
        completedAt: null,
        status: 'abandoned',
        assisted: false,
        rtMs: 1000,
        withResponses: false,
      );
      final sTieCompleted = buildEntry(
        id: 'a-tie-done',
        plan: p1,
        startedAt: 10000,
        completedAt: 15000,
        status: 'completed',
        assisted: true,
        rtMs: 1100,
      );
      final sLater = buildEntry(
        id: 'm-later',
        plan: p2,
        startedAt: 50000,
        completedAt: 62000,
        status: 'completed',
        assisted: false,
        rtMs: 850,
      );

      final chronBundle = service.analyzeSnapshot(
        ProfileTelemetrySnapshot(
          profileId: 'p-order',
          sessions: [sTieIncomplete, sTieCompleted, sLater],
        ),
      );
      final shuffledBundle = service.analyzeSnapshot(
        ProfileTelemetrySnapshot(
          profileId: 'p-order',
          sessions: [sLater, sTieCompleted, sTieIncomplete],
        ),
      );

      expect(
        shuffledBundle.payload.toCanonicalJson(),
        equals(chronBundle.payload.toCanonicalJson()),
      );
      expect(
        shuffledBundle.payload.sessionAnalyses.map((s) => s.sessionId).toList(),
        ['z-tie-inc', 'a-tie-done', 'm-later'],
      );

      final latest = shuffledBundle.payload.sessionAnalyses.last;
      expect(latest.priorSessionRecordCount, 2);
      expect(latest.priorSessionsWithRecordedTrialsCount, 1);
      expect(latest.priorCompletedSessionCount, 1);
      expect(latest.priorAssistedWithRecordedTrialsCount, 1);

      final prevCmp =
          shuffledBundle
              .payload
              .comparisonsByActivity[ActivityCodes.executiveCueSwitch]!
              .firstWhere(
                (c) =>
                    c.comparisonRole == ComparisonRole.previousSession &&
                    c.metricId == 'session.mean_rt_ms',
              );
      expect(prevCmp.baselineSessionId, 'a-tie-done');
      expect(prevCmp.comparisonSessionId, 'm-later');
      expect(prevCmp.absoluteDelta, closeTo(-250.0, 1e-6));
    },
  );

  test(
    '100-session offline Drift benchmark executes cleanly in memory',
    () async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);
      await ProfileRepository(db).createProfile(
        id: 'p-bench',
        displayName: 'Bench',
        role: 'researcher',
        preferredLocale: 'en',
        largeTextEnabled: false,
      );

      final plan = ExecutiveTrialGenerator.generateCueSwitchPlan(4);
      await db.batch((batch) {
        for (var i = 0; i < 100; i++) {
          batch.insert(
            db.assessmentSessions,
            AssessmentSessionsCompanion.insert(
              id: 'bench-$i',
              profileId: 'p-bench',
              assessmentTypeId: 'executive',
              activityCode: Value(plan.activityCode),
              activityVersion: const Value(1),
              trialSeed: Value(plan.trialSeed),
              sessionPlanJson: Value(plan.toJsonString()),
              activeElapsedMs: const Value(10000),
              localeUsed: 'en',
              assistedByCaregiver: const Value(false),
              status: const Value('completed'),
              startedAt: 1000 + i * 20000,
              completedAt: Value(11000 + i * 20000),
              totalDurationMs: const Value(10000),
            ),
          );
          for (final t in plan.trials) {
            batch.insert(
              db.assessmentResponses,
              AssessmentResponsesCompanion.insert(
                id: 'bench-${i}_${t.sequenceOrder}',
                sessionId: 'bench-$i',
                trialKey: t.trialKey,
                sequenceOrder: t.sequenceOrder,
                attemptNumber: const Value(1),
                isCorrect: true,
                isMissed: const Value(false),
                responseTimeMs: 750 + (i % 5) * 40,
                responsePayloadJson: Value(
                  jsonEncode(
                    payloadForTrial(plan.activityCode, t, t.sequenceOrder),
                  ),
                ),
                respondedAt: 2000 + i * 20000 + t.sequenceOrder * 500,
              ),
            );
          }
        }
      });

      final sw = Stopwatch()..start();
      final bundle = await AnalyticsService(
        AnalyticsRepository(db),
        nowEpochMs: () => 1700000000000,
      ).analyzeProfile('p-bench');
      sw.stop();

      expect(bundle.payload.sessionAnalyses.length, 100);
      expect(sw.elapsedMilliseconds, lessThan(5000));
    },
  );
}
