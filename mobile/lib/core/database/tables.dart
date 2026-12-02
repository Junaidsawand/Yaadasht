import 'package:drift/drift.dart';

/// Local user profile entity (minimal non-sensitive fields only).
@DataClassName('UserProfileRecord')
@TableIndex(name: 'idx_user_profiles_updated', columns: {#updatedAt})
class UserProfiles extends Table {
  TextColumn get id => text()();
  TextColumn get displayName => text().withLength(min: 2, max: 40)();
  TextColumn get role => text().withDefault(const Constant('older_adult'))();
  TextColumn get ageBracket => text().nullable()();
  TextColumn get preferredLocale => text().withDefault(const Constant('en'))();
  BoolColumn get largeTextEnabled =>
      boolean().withDefault(const Constant(true))();
  IntColumn get createdAt => integer()();
  IntColumn get updatedAt => integer()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// Canonical cognitive screening domain definitions.
@DataClassName('AssessmentTypeRecord')
class AssessmentTypes extends Table {
  TextColumn get id => text()();
  TextColumn get domainCode => text().unique()();
  IntColumn get version => integer().withDefault(const Constant(1))();
  IntColumn get defaultTrialCount => integer()();
  BoolColumn get isActive => boolean().withDefault(const Constant(false))();
  IntColumn get createdAt => integer()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// Cognitive screening session linked to a local user profile and domain.
@DataClassName('AssessmentSessionRecord')
@TableIndex(
  name: 'idx_sessions_profile_started',
  columns: {#profileId, #startedAt},
)
class AssessmentSessions extends Table {
  TextColumn get id => text()();
  TextColumn get profileId =>
      text().references(UserProfiles, #id, onDelete: KeyAction.cascade)();
  TextColumn get assessmentTypeId =>
      text().references(AssessmentTypes, #id, onDelete: KeyAction.restrict)();
  TextColumn get activityCode =>
      text().withDefault(const Constant('default'))();
  IntColumn get activityVersion => integer().withDefault(const Constant(1))();
  IntColumn get trialSeed => integer().withDefault(const Constant(0))();
  TextColumn get sessionPlanJson => text().nullable()();
  IntColumn get activeElapsedMs => integer().withDefault(const Constant(0))();
  TextColumn get localeUsed => text()();
  BoolColumn get assistedByCaregiver =>
      boolean().withDefault(const Constant(false))();
  TextColumn get status => text().withDefault(const Constant('in_progress'))();
  IntColumn get startedAt => integer()();
  IntColumn get completedAt => integer().nullable()();
  IntColumn get totalDurationMs => integer().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// Trial-level response record belonging to an assessment session.
@DataClassName('AssessmentResponseRecord')
@TableIndex(name: 'idx_responses_session', columns: {#sessionId})
@TableIndex(
  name: 'uq_responses_session_trial',
  columns: {#sessionId, #trialKey},
  unique: true,
)
class AssessmentResponses extends Table {
  TextColumn get id => text()();
  TextColumn get sessionId => text().references(
    AssessmentSessions,
    #id,
    onDelete: KeyAction.cascade,
  )();
  TextColumn get trialKey => text()();
  IntColumn get sequenceOrder => integer()();
  IntColumn get attemptNumber => integer().withDefault(const Constant(1))();
  BoolColumn get isCorrect => boolean()();
  BoolColumn get isMissed => boolean().withDefault(const Constant(false))();
  IntColumn get responseTimeMs => integer()();
  TextColumn get responsePayloadJson => text().nullable()();
  IntColumn get respondedAt => integer()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// Extracted behavioral features computed from a completed session.
@DataClassName('PerformanceFeatureRecord')
@TableIndex(name: 'idx_features_session', columns: {#sessionId})
class PerformanceFeatures extends Table {
  TextColumn get id => text()();
  TextColumn get sessionId =>
      text()
          .unique()
          .references(
            AssessmentSessions,
            #id,
            onDelete: KeyAction.cascade,
          )();
  IntColumn get correctCount => integer()();
  IntColumn get incorrectCount => integer()();
  IntColumn get missedCount => integer()();
  IntColumn get validTimedResponseCount =>
      integer().withDefault(const Constant(0))();
  RealColumn get accuracyPct => real()();
  RealColumn get meanRtMs => real()();
  RealColumn get medianRtMs => real()();
  RealColumn get rtStdMs => real()();
  IntColumn get completionTimeMs => integer()();
  RealColumn get responseConsistencyIndex => real()();
  IntColumn get computedAt => integer()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// Explainable analytical summary linked to a session and its features.
@DataClassName('AnalysisResultRecord')
@TableIndex(name: 'idx_analysis_session', columns: {#sessionId})
class AnalysisResults extends Table {
  TextColumn get id => text()();
  TextColumn get sessionId =>
      text()
          .unique()
          .references(
            AssessmentSessions,
            #id,
            onDelete: KeyAction.cascade,
          )();
  TextColumn get featureId => text().references(
    PerformanceFeatures,
    #id,
    onDelete: KeyAction.cascade,
  )();
  TextColumn get summaryBand => text()();
  RealColumn get baselineDeltaAccuracy => real().nullable()();
  RealColumn get baselineDeltaRtMs => real().nullable()();
  TextColumn get explanationJson => text()();
  TextColumn get engineVersion => text()();
  IntColumn get createdAt => integer()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}
