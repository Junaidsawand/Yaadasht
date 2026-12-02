import 'dart:io';

import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:yaadasht_app/core/database/app_database.dart';
import 'package:yaadasht_app/core/database/assessment_repository.dart';
import 'package:yaadasht_app/core/database/profile_repository.dart';
import 'package:yaadasht_app/features/assessments/memory/memory_trial_generator.dart';
import 'package:yaadasht_app/features/assessments/shared/assessment_models.dart';

class _V1SchemaUser implements QueryExecutorUser {
  @override
  int get schemaVersion => 1;

  @override
  Future<void> beforeOpen(QueryExecutor executor, OpeningDetails details) async {}
}

void main() {
  setUpAll(() {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  });
  late AppDatabase db;
  late ProfileRepository profileRepo;
  late AssessmentRepository assessmentRepo;

  setUp(() async {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    profileRepo = ProfileRepository(db);
    assessmentRepo = AssessmentRepository(db);

    await profileRepo.createProfile(
      id: 'p-1',
      displayName: 'Test Elder',
      role: 'older_adult',
      ageBracket: '70_79',
      preferredLocale: 'ur',
      largeTextEnabled: true,
    );
  });

  tearDown(() async {
    await db.close();
  });

  test('rejects duplicate (sessionId, trialKey) response submissions', () async {
    final plan = MemoryTrialGenerator.generateObjectRecallPlan(12);
    final session = await assessmentRepo.createSession(
      profileId: 'p-1',
      plan: plan,
      localeUsed: 'en',
    );

    final firstTrial = plan.trials.first;
    await assessmentRepo.recordTrialResponse(
      sessionId: session.id,
      input: TrialResponseInput(
        trialKey: firstTrial.trialKey,
        sequenceOrder: firstTrial.sequenceOrder,
        isCorrect: true,
        isMissed: false,
        responseTimeMs: 1200,
        payload: {'hits': 2},
      ),
      activeElapsedMs: 6700,
    );

    await expectLater(
      () => assessmentRepo.recordTrialResponse(
        sessionId: session.id,
        input: TrialResponseInput(
          trialKey: firstTrial.trialKey,
          sequenceOrder: firstTrial.sequenceOrder,
          isCorrect: false,
          isMissed: false,
          responseTimeMs: 900,
          payload: {'hits': 1},
        ),
        activeElapsedMs: 7600,
      ),
      throwsA(isA<SqliteException>()),
    );
  });

  test('recovers session by persisted trialKeys and preserved activeElapsedMs', () async {
    final plan = MemoryTrialGenerator.generatePairMatchPlan(55);
    final session = await assessmentRepo.createSession(
      profileId: 'p-1',
      plan: plan,
      localeUsed: 'sd',
    );

    // Record trials 0 and 1, then simulate crash during trial 2 (unsubmitted).
    for (var i = 0; i < 2; i++) {
      final t = plan.trials[i];
      await assessmentRepo.recordTrialResponse(
        sessionId: session.id,
        input: TrialResponseInput(
          trialKey: t.trialKey,
          sequenceOrder: t.sequenceOrder,
          isCorrect: i == 0,
          isMissed: false,
          responseTimeMs: 1500 + i * 200,
          payload: {'tier': t.tier},
        ),
        activeElapsedMs: 10000 + i * 5000,
      );
    }

    final recovered = await assessmentRepo.getRecoverableSession('p-1');
    expect(recovered, isNotNull);
    expect(recovered!.id, session.id);
    expect(recovered.activeElapsedMs, 15000);

    final restoredPlan = SessionPlan.fromJsonString(recovered.sessionPlanJson!);
    final recordedResponses = await assessmentRepo.getSessionResponses(
      recovered.id,
    );
    final recordedKeys = recordedResponses.map((r) => r.trialKey).toSet();
    final remaining =
        restoredPlan.trials
            .where((t) => !recordedKeys.contains(t.trialKey))
            .toList();

    // Trial 2 (sequenceOrder == 2) was unfinished and must restart as first remaining.
    expect(remaining.length, 4);
    expect(remaining.first.sequenceOrder, 2);
    expect(remaining.first.trialKey, plan.trials[2].trialKey);
  });

  test('completion is idempotent and abandoned sessions cannot be resumed or completed', () async {
    final plan = MemoryTrialGenerator.generatePairMatchPlan(7);
    final session = await assessmentRepo.createSession(
      profileId: 'p-1',
      plan: plan,
      localeUsed: 'en',
    );

    for (final t in plan.trials) {
      await assessmentRepo.recordTrialResponse(
        sessionId: session.id,
        input: TrialResponseInput(
          trialKey: t.trialKey,
          sequenceOrder: t.sequenceOrder,
          isCorrect: true,
          isMissed: false,
          responseTimeMs: 1400,
          payload: {'tier': t.tier},
        ),
        activeElapsedMs: 25000,
      );
    }

    final firstBundle = await assessmentRepo.completeSession(
      sessionId: session.id,
      completionTimeMs: 26000,
    );
    final secondBundle = await assessmentRepo.completeSession(
      sessionId: session.id,
      completionTimeMs: 29999,
    );

    expect(firstBundle.features.id, secondBundle.features.id);
    expect(firstBundle.analysis.id, secondBundle.analysis.id);
    expect(secondBundle.features.completionTimeMs, 26000);
    expect(await assessmentRepo.getRecoverableSession('p-1'), isNull);

    // Abandoned session cannot be resumed or completed.
    final abandonedSession = await assessmentRepo.createSession(
      profileId: 'p-1',
      plan: plan,
      localeUsed: 'en',
    );
    await assessmentRepo.abandonSession(
      sessionId: abandonedSession.id,
      activeElapsedMs: 4200,
    );

    expect(await assessmentRepo.getRecoverableSession('p-1'), isNull);
    await expectLater(
      () => assessmentRepo.completeSession(
        sessionId: abandonedSession.id,
        completionTimeMs: 4200,
      ),
      throwsStateError,
    );
  });

  test('v1 to v2 migration preserves M1 user_profiles and updates schema safely', () async {
    final tempDir = await Directory.systemTemp.createTemp('yaadasht_mig_');
    addTearDown(() => tempDir.delete(recursive: true));
    final dbFile = File(p.join(tempDir.path, 'v1.sqlite'));

    // Create an authentic M1 schemaVersion=1 database via Drift QueryExecutor.
    final v1Executor = NativeDatabase(dbFile);
    await v1Executor.ensureOpen(_V1SchemaUser());
    await v1Executor.runCustom('PRAGMA user_version = 1;');
    await v1Executor.runCustom('''
      CREATE TABLE user_profiles (
        id TEXT NOT NULL PRIMARY KEY,
        display_name TEXT NOT NULL,
        role TEXT NOT NULL DEFAULT 'older_adult',
        age_bracket TEXT NULL,
        preferred_locale TEXT NOT NULL DEFAULT 'en',
        large_text_enabled INTEGER NOT NULL DEFAULT 1,
        created_at INTEGER NOT NULL,
        updated_at INTEGER NOT NULL
      );
    ''');
    await v1Executor.runCustom('''
      CREATE TABLE assessment_types (
        id TEXT NOT NULL PRIMARY KEY,
        domain_code TEXT NOT NULL UNIQUE,
        version INTEGER NOT NULL DEFAULT 1,
        default_trial_count INTEGER NOT NULL,
        is_active INTEGER NOT NULL DEFAULT 0,
        created_at INTEGER NOT NULL
      );
    ''');
    await v1Executor.runCustom('''
      CREATE TABLE assessment_sessions (
        id TEXT NOT NULL PRIMARY KEY,
        profile_id TEXT NOT NULL REFERENCES user_profiles(id) ON DELETE CASCADE,
        assessment_type_id TEXT NOT NULL REFERENCES assessment_types(id) ON DELETE RESTRICT,
        locale_used TEXT NOT NULL,
        assisted_by_caregiver INTEGER NOT NULL DEFAULT 0,
        status TEXT NOT NULL DEFAULT 'in_progress',
        started_at INTEGER NOT NULL,
        completed_at INTEGER NULL,
        total_duration_ms INTEGER NULL
      );
    ''');
    await v1Executor.runCustom('''
      CREATE TABLE assessment_responses (
        id TEXT NOT NULL PRIMARY KEY,
        session_id TEXT NOT NULL REFERENCES assessment_sessions(id) ON DELETE CASCADE,
        trial_key TEXT NOT NULL,
        sequence_order INTEGER NOT NULL,
        attempt_number INTEGER NOT NULL DEFAULT 1,
        is_correct INTEGER NOT NULL,
        is_missed INTEGER NOT NULL DEFAULT 0,
        response_time_ms INTEGER NOT NULL,
        response_payload_json TEXT NULL,
        responded_at INTEGER NOT NULL
      );
    ''');
    await v1Executor.runCustom('''
      CREATE TABLE performance_features (
        id TEXT NOT NULL PRIMARY KEY,
        session_id TEXT NOT NULL UNIQUE REFERENCES assessment_sessions(id) ON DELETE CASCADE,
        correct_count INTEGER NOT NULL,
        incorrect_count INTEGER NOT NULL,
        missed_count INTEGER NOT NULL,
        accuracy_pct REAL NOT NULL,
        mean_rt_ms REAL NOT NULL,
        median_rt_ms REAL NOT NULL,
        rt_std_ms REAL NOT NULL,
        completion_time_ms INTEGER NOT NULL,
        consistency_score REAL NOT NULL,
        computed_at INTEGER NOT NULL
      );
    ''');
    await v1Executor.runCustom('''
      CREATE TABLE analysis_results (
        id TEXT NOT NULL PRIMARY KEY,
        session_id TEXT NOT NULL UNIQUE REFERENCES assessment_sessions(id) ON DELETE CASCADE,
        feature_id TEXT NOT NULL REFERENCES performance_features(id) ON DELETE CASCADE,
        summary_band TEXT NOT NULL,
        baseline_delta_accuracy REAL NULL,
        baseline_delta_rt_ms REAL NULL,
        explanation_json TEXT NOT NULL,
        engine_version TEXT NOT NULL,
        created_at INTEGER NOT NULL
      );
    ''');
    await v1Executor.runInsert(
      "INSERT INTO user_profiles VALUES ('m1-user', 'Zainab', 'older_adult', '60_69', 'ur', 1, 100, 100);",
      const [],
    );
    await v1Executor.runInsert(
      "INSERT INTO assessment_types VALUES ('memory', 'memory', 1, 8, 0, 100);",
      const [],
    );
    await v1Executor.runInsert(
      "INSERT INTO assessment_types VALUES ('attention', 'attention', 1, 12, 0, 100);",
      const [],
    );
    await v1Executor.runInsert(
      "INSERT INTO assessment_types VALUES ('executive', 'executive', 1, 6, 0, 100);",
      const [],
    );
    await v1Executor.close();

    final upgradedDb = AppDatabase.forTesting(NativeDatabase(dbFile));
    addTearDown(upgradedDb.close);

    final migratedProfileRepo = ProfileRepository(upgradedDb);
    final profile = await migratedProfileRepo.getProfileById('m1-user');
    expect(profile, isNotNull);
    expect(profile!.displayName, 'Zainab');

    final types = await migratedProfileRepo.getAssessmentTypes();
    final memoryType = types.firstWhere((e) => e.id == 'memory');
    final attentionType = types.firstWhere((e) => e.id == 'attention');
    final execType = types.firstWhere((e) => e.id == 'executive');
    expect(memoryType.isActive, isTrue);
    expect(attentionType.isActive, isTrue);
    expect(execType.isActive, isFalse);

    // Confirm new v2 columns and unique constraint work on migrated DB.
    final migratedAssessmentRepo = AssessmentRepository(upgradedDb);
    final plan = MemoryTrialGenerator.generateObjectRecallPlan(5);
    final s = await migratedAssessmentRepo.createSession(
      profileId: 'm1-user',
      plan: plan,
      localeUsed: 'ur',
    );
    await migratedAssessmentRepo.recordTrialResponse(
      sessionId: s.id,
      input: TrialResponseInput(
        trialKey: plan.trials.first.trialKey,
        sequenceOrder: 0,
        isCorrect: true,
        isMissed: false,
        responseTimeMs: 1100,
        payload: {'tier': 1},
      ),
      activeElapsedMs: 5000,
    );
    final bundle = await migratedAssessmentRepo.completeSession(
      sessionId: s.id,
      completionTimeMs: 6000,
    );
    expect(bundle.features.validTimedResponseCount, 1);
    expect(bundle.features.responseConsistencyIndex, closeTo(12.5, 0.1));
  });
}
