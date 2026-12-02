import 'dart:io';

import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:yaadasht_app/core/database/app_database.dart';
import 'package:yaadasht_app/core/database/assessment_repository.dart';
import 'package:yaadasht_app/core/database/profile_repository.dart';

class _V2SchemaUser implements QueryExecutorUser {
  @override
  int get schemaVersion => 2;

  @override
  Future<void> beforeOpen(QueryExecutor executor, OpeningDetails details) async {}
}

void main() {
  setUpAll(() {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  });

  test('genuine v2 to v3 migration preserves M1/M2 data and activates executive/visuospatial', () async {
    final tempDir = await Directory.systemTemp.createTemp('yaadasht_v2_v3_');
    addTearDown(() => tempDir.delete(recursive: true));
    final dbFile = File(p.join(tempDir.path, 'v2.sqlite'));

    final v2Executor = NativeDatabase(dbFile);
    await v2Executor.ensureOpen(_V2SchemaUser());
    await v2Executor.runCustom('PRAGMA user_version = 2;');
    await v2Executor.runCustom('''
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
      CREATE TABLE assessment_types (
        id TEXT NOT NULL PRIMARY KEY,
        domain_code TEXT NOT NULL UNIQUE,
        version INTEGER NOT NULL DEFAULT 1,
        default_trial_count INTEGER NOT NULL,
        is_active INTEGER NOT NULL DEFAULT 0,
        created_at INTEGER NOT NULL
      );
      CREATE TABLE assessment_sessions (
        id TEXT NOT NULL PRIMARY KEY,
        profile_id TEXT NOT NULL REFERENCES user_profiles(id) ON DELETE CASCADE,
        assessment_type_id TEXT NOT NULL REFERENCES assessment_types(id) ON DELETE RESTRICT,
        activity_code TEXT NOT NULL DEFAULT 'default',
        activity_version INTEGER NOT NULL DEFAULT 1,
        trial_seed INTEGER NOT NULL DEFAULT 0,
        session_plan_json TEXT NULL,
        active_elapsed_ms INTEGER NOT NULL DEFAULT 0,
        locale_used TEXT NOT NULL,
        assisted_by_caregiver INTEGER NOT NULL DEFAULT 0,
        status TEXT NOT NULL DEFAULT 'in_progress',
        started_at INTEGER NOT NULL,
        completed_at INTEGER NULL,
        total_duration_ms INTEGER NULL
      );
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
      CREATE UNIQUE INDEX uq_responses_session_trial
        ON assessment_responses (session_id, trial_key);
      CREATE TABLE performance_features (
        id TEXT NOT NULL PRIMARY KEY,
        session_id TEXT NOT NULL UNIQUE REFERENCES assessment_sessions(id) ON DELETE CASCADE,
        correct_count INTEGER NOT NULL,
        incorrect_count INTEGER NOT NULL,
        missed_count INTEGER NOT NULL,
        valid_timed_response_count INTEGER NOT NULL DEFAULT 0,
        accuracy_pct REAL NOT NULL,
        mean_rt_ms REAL NOT NULL,
        median_rt_ms REAL NOT NULL,
        rt_std_ms REAL NOT NULL,
        completion_time_ms INTEGER NOT NULL,
        response_consistency_index REAL NOT NULL,
        computed_at INTEGER NOT NULL
      );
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
    await v2Executor.runInsert(
      "INSERT INTO user_profiles VALUES ('u-m1', 'Hamida', 'older_adult', '70_79', 'sd', 1, 100, 100);",
      const [],
    );
    await v2Executor.runInsert(
      "INSERT INTO assessment_types VALUES ('memory', 'memory', 1, 8, 1, 100), ('attention', 'attention', 1, 12, 1, 100), ('executive', 'executive', 1, 6, 0, 100), ('visuospatial', 'visuospatial', 1, 8, 0, 100);",
      const [],
    );
    await v2Executor.runInsert(
      "INSERT INTO assessment_sessions VALUES ('s-m2', 'u-m1', 'memory', 'memory_pair_match', 1, 9, NULL, 12000, 'sd', 0, 'completed', 200, 12200, 12000);",
      const [],
    );
    await v2Executor.runInsert(
      "INSERT INTO assessment_responses VALUES ('r-m2', 's-m2', 'mem_pair_v1_t1', 0, 1, 1, 0, 1500, '{\"tier\":1}', 300);",
      const [],
    );
    await v2Executor.runInsert(
      "INSERT INTO performance_features VALUES ('f-m2', 's-m2', 1, 0, 0, 1, 100.0, 1500.0, 1500.0, 0.0, 12000, 100.0, 12200);",
      const [],
    );
    await v2Executor.runInsert(
      "INSERT INTO analysis_results VALUES ('a-m2', 's-m2', 'f-m2', 'session_completed_all_responded', NULL, NULL, '{\"nonDiagnosticNotice\":true}', 'descriptive_m2_v1', 12200);",
      const [],
    );
    await v2Executor.close();

    final upgradedDb = AppDatabase.forTesting(NativeDatabase(dbFile));
    addTearDown(upgradedDb.close);

    final profile = await ProfileRepository(upgradedDb).getProfileById('u-m1');
    expect(profile, isNotNull);
    expect(profile!.displayName, 'Hamida');

    final types = await ProfileRepository(upgradedDb).getAssessmentTypes();
    final byId = {for (final t in types) t.id: t};
    expect(byId['memory']!.isActive, isTrue);
    expect(byId['attention']!.isActive, isTrue);
    expect(byId['executive']!.isActive, isTrue);
    expect(byId['visuospatial']!.isActive, isTrue);

    final bundle = await AssessmentRepository(upgradedDb).getCompletedBundle(
      's-m2',
    );
    expect(bundle, isNotNull);
    expect(bundle!.features.accuracyPct, 100.0);
    expect(bundle.analysis.engineVersion, 'descriptive_m2_v1');

    final versionRow =
        await upgradedDb.customSelect('PRAGMA user_version;').getSingle();
    expect(versionRow.data.values.first, 3);
  });

  test('fresh schemaVersion 3 database seeds all four domains active', () async {
    final freshDb = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(freshDb.close);

    final types = await ProfileRepository(freshDb).getAssessmentTypes();
    expect(types.length, 4);
    expect(types.every((t) => t.isActive), isTrue);

    final versionRow =
        await freshDb.customSelect('PRAGMA user_version;').getSingle();
    expect(versionRow.data.values.first, 3);
  });
}
