import 'package:drift/drift.dart';

import 'app_database.dart';

/// Data Access Object for local UserProfile CRUD and read-only session counts.
class ProfileRepository {
  ProfileRepository(this._db);

  final AppDatabase _db;

  Stream<List<UserProfileRecord>> watchProfiles() {
    return (_db.select(_db.userProfiles)..orderBy([
          (t) => OrderingTerm(expression: t.updatedAt, mode: OrderingMode.desc),
        ]))
        .watch();
  }

  Future<List<UserProfileRecord>> getAllProfiles() {
    return (_db.select(_db.userProfiles)..orderBy([
          (t) => OrderingTerm(expression: t.updatedAt, mode: OrderingMode.desc),
        ]))
        .get();
  }

  Future<UserProfileRecord?> getProfileById(String id) {
    return (_db.select(_db.userProfiles)
      ..where((t) => t.id.equals(id))).getSingleOrNull();
  }

  Future<void> createProfile({
    required String id,
    required String displayName,
    required String role,
    String? ageBracket,
    required String preferredLocale,
    required bool largeTextEnabled,
  }) async {
    final now = DateTime.now().millisecondsSinceEpoch;
    await _db
        .into(_db.userProfiles)
        .insert(
          UserProfilesCompanion.insert(
            id: id,
            displayName: displayName.trim(),
            role: Value(role),
            ageBracket: Value(ageBracket),
            preferredLocale: Value(preferredLocale),
            largeTextEnabled: Value(largeTextEnabled),
            createdAt: now,
            updatedAt: now,
          ),
        );
  }

  Future<void> updateProfile({
    required String id,
    required String displayName,
    required String role,
    String? ageBracket,
    required String preferredLocale,
    required bool largeTextEnabled,
  }) async {
    final now = DateTime.now().millisecondsSinceEpoch;
    await (_db.update(_db.userProfiles)..where((t) => t.id.equals(id))).write(
      UserProfilesCompanion(
        displayName: Value(displayName.trim()),
        role: Value(role),
        ageBracket: Value(ageBracket),
        preferredLocale: Value(preferredLocale),
        largeTextEnabled: Value(largeTextEnabled),
        updatedAt: Value(now),
      ),
    );
  }

  Future<int> deleteProfile(String id) {
    return (_db.delete(_db.userProfiles)
      ..where((t) => t.id.equals(id))).go();
  }

  Future<List<AssessmentTypeRecord>> getAssessmentTypes() {
    return _db.select(_db.assessmentTypes).get();
  }

  Future<int> countSessionsForProfile(String? profileId) async {
    if (profileId == null) {
      final rows = await _db.select(_db.assessmentSessions).get();
      return rows.length;
    }
    final rows =
        await (_db.select(_db.assessmentSessions)
          ..where((t) => t.profileId.equals(profileId))).get();
    return rows.length;
  }
}
