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
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (Migrator m) async {
      await m.createAll();
      await _seedAssessmentTypes();
    },
    onUpgrade: (Migrator m, int from, int to) async {
      // Reserved for future schema migrations in Milestones 2–5.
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
        isActive: const Value(false),
        createdAt: now,
      ),
      AssessmentTypesCompanion.insert(
        id: 'attention',
        domainCode: 'attention',
        defaultTrialCount: 12,
        isActive: const Value(false),
        createdAt: now,
      ),
      AssessmentTypesCompanion.insert(
        id: 'executive',
        domainCode: 'executive',
        defaultTrialCount: 6,
        isActive: const Value(false),
        createdAt: now,
      ),
      AssessmentTypesCompanion.insert(
        id: 'visuospatial',
        domainCode: 'visuospatial',
        defaultTrialCount: 8,
        isActive: const Value(false),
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
