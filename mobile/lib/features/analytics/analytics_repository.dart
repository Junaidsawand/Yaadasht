import 'package:drift/drift.dart';

import '../../core/database/app_database.dart';

/// Persisted raw inputs assembled read-only for one session.
class PersistedSessionTelemetry {
  const PersistedSessionTelemetry({
    required this.session,
    required this.responses,
    this.storedFeatures,
    this.storedAnalysis,
  });

  final AssessmentSessionRecord session;
  final List<AssessmentResponseRecord> responses;
  final PerformanceFeatureRecord? storedFeatures;
  final AnalysisResultRecord? storedAnalysis;
}

/// Complete persisted profile dataset loaded for offline M4 analytics.
class ProfileTelemetrySnapshot {
  const ProfileTelemetrySnapshot({
    required this.profileId,
    required this.sessions,
  });

  final String profileId;
  final List<PersistedSessionTelemetry> sessions;
}

/// Read-only Drift query adapter for M4 historical, domain, and longitudinal analytics.
class AnalyticsRepository {
  AnalyticsRepository(this._db);

  final AppDatabase _db;

  /// Loads all persisted sessions for [profileId] in deterministic chronological order.
  /// Queries strictly isolate data to [profileId] using `idx_sessions_profile_started`.
  Future<ProfileTelemetrySnapshot> loadProfileTelemetry(
    String profileId,
  ) async {
    final sessions =
        await (_db.select(_db.assessmentSessions)
              ..where((t) => t.profileId.equals(profileId))
              ..orderBy([
                (t) => OrderingTerm.asc(t.startedAt),
                (t) => OrderingTerm.asc(t.completedAt),
                (t) => OrderingTerm.asc(t.id),
              ]))
            .get();

    if (sessions.isEmpty) {
      return ProfileTelemetrySnapshot(profileId: profileId, sessions: const []);
    }

    final sessionIds = sessions.map((s) => s.id).toList(growable: false);

    final allResponses =
        await (_db.select(_db.assessmentResponses)
              ..where((t) => t.sessionId.isIn(sessionIds))
              ..orderBy([
                (t) => OrderingTerm.asc(t.sequenceOrder),
                (t) => OrderingTerm.asc(t.respondedAt),
                (t) => OrderingTerm.asc(t.id),
              ]))
            .get();

    final allFeatures =
        await (_db.select(_db.performanceFeatures)
          ..where((t) => t.sessionId.isIn(sessionIds))).get();

    final allAnalyses =
        await (_db.select(_db.analysisResults)
          ..where((t) => t.sessionId.isIn(sessionIds))).get();

    final responsesBySession = <String, List<AssessmentResponseRecord>>{};
    for (final r in allResponses) {
      responsesBySession.putIfAbsent(r.sessionId, () => []).add(r);
    }

    final featuresBySession = {
      for (final f in allFeatures) f.sessionId: f,
    };
    final analysesBySession = {
      for (final a in allAnalyses) a.sessionId: a,
    };

    final orderedSessions = List<AssessmentSessionRecord>.from(sessions)
      ..sort((a, b) {
        final s = a.startedAt.compareTo(b.startedAt);
        if (s != 0) return s;
        final c = (a.completedAt ?? -1).compareTo(b.completedAt ?? -1);
        if (c != 0) return c;
        return a.id.compareTo(b.id);
      });

    final telemetry = orderedSessions
        .map(
          (session) => PersistedSessionTelemetry(
            session: session,
            responses: List<AssessmentResponseRecord>.unmodifiable(
              responsesBySession[session.id] ?? const [],
            ),
            storedFeatures: featuresBySession[session.id],
            storedAnalysis: analysesBySession[session.id],
          ),
        )
        .toList(growable: false);

    return ProfileTelemetrySnapshot(
      profileId: profileId,
      sessions: List<PersistedSessionTelemetry>.unmodifiable(telemetry),
    );
  }
}
