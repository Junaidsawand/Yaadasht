import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'tables.dart';

part 'app_database.g.dart';

@DriftDatabase(
  tables: [
    UserProfiles,
    AssessmentTypes,
    AssessmentSessions,
    AssessmentResponses,
    PerformanceFeatures,
    AnalysisResults,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  AppDatabase.forTesting(super.executor);

  @override
  int get schemaVersion => 3;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (Migrator m) async {
      await m.createAll();
      await _seedAssessmentTypes();
    },
    onUpgrade: (Migrator m, int from, int to) async {
      if (from < 2) {
        await m.addColumn(assessmentSessions, assessmentSessions.activityCode);
        await m.addColumn(
          assessmentSessions,
          assessmentSessions.activityVersion,
        );
        await m.addColumn(assessmentSessions, assessmentSessions.trialSeed);
        await m.addColumn(
          assessmentSessions,
          assessmentSessions.sessionPlanJson,
        );
        await m.addColumn(
          assessmentSessions,
          assessmentSessions.activeElapsedMs,
        );
        await customStatement(
          'CREATE UNIQUE INDEX IF NOT EXISTS uq_responses_session_trial '
          'ON assessment_responses (session_id, trial_key)',
        );
        await m.addColumn(
          performanceFeatures,
          performanceFeatures.validTimedResponseCount,
        );
        await customStatement(
          'ALTER TABLE performance_features '
          'RENAME COLUMN consistency_score TO response_consistency_index',
        );
        await customStatement(
          "UPDATE assessment_types SET is_active = 1 "
          "WHERE id IN ('memory', 'attention')",
        );
      }
      if (from < 3) {
        await customStatement(
          "UPDATE assessment_types SET is_active = 1 "
          "WHERE id IN ('executive', 'visuospatial')",
        );
      }
    },
    beforeOpen: (OpeningDetails details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );

  Future<void> _seedAssessmentTypes() async {
    final now = DateTime.now().millisecondsSinceEpoch;
    final seeds = [
      AssessmentTypesCompanion.insert(
        id: 'memory',
        domainCode: 'memory',
        defaultTrialCount: 8,
        isActive: const Value(true),
        createdAt: now,
      ),
      AssessmentTypesCompanion.insert(
        id: 'attention',
        domainCode: 'attention',
        defaultTrialCount: 12,
        isActive: const Value(true),
        createdAt: now,
      ),
      AssessmentTypesCompanion.insert(
        id: 'executive',
        domainCode: 'executive',
        defaultTrialCount: 6,
        isActive: const Value(true),
        createdAt: now,
      ),
      AssessmentTypesCompanion.insert(
        id: 'visuospatial',
        domainCode: 'visuospatial',
        defaultTrialCount: 8,
        isActive: const Value(true),
        createdAt: now,
      ),
    ];

    await batch((batch) {
      batch.insertAllOnConflictUpdate(assessmentTypes, seeds);
    });
  }
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dbFolder = await getApplicationDocumentsDirectory();
    final file = File(p.join(dbFolder.path, 'yaadasht.sqlite'));
    return NativeDatabase.createInBackground(file);
  });
}
