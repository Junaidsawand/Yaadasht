import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yaadasht_app/core/database/app_database.dart';
import 'package:yaadasht_app/core/database/profile_repository.dart';

void main() {
  late AppDatabase db;
  late ProfileRepository repo;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    repo = ProfileRepository(db);
  });

  tearDown(() async {
    await db.close();
  });

  test('database initializes with seeded assessment_types', () async {
    final types = await repo.getAssessmentTypes();
    expect(types.map((e) => e.domainCode).toSet(), {
      'memory',
      'attention',
      'executive',
      'visuospatial',
    });
    final byCode = {for (final t in types) t.domainCode: t};
    expect(byCode['memory']!.isActive, isTrue);
    expect(byCode['attention']!.isActive, isTrue);
    expect(byCode['executive']!.isActive, isFalse);
    expect(byCode['visuospatial']!.isActive, isFalse);
  });

  test('profile CRUD creates, reads, updates, and deletes profiles', () async {
    expect(await repo.getAllProfiles(), isEmpty);

    await repo.createProfile(
      id: 'p-1',
      displayName: 'Abdul Rehman',
      role: 'older_adult',
      ageBracket: '70_79',
      preferredLocale: 'ur',
      largeTextEnabled: true,
    );

    final fetched = await repo.getProfileById('p-1');
    expect(fetched, isNotNull);
    expect(fetched!.displayName, 'Abdul Rehman');
    expect(fetched.role, 'older_adult');
    expect(fetched.preferredLocale, 'ur');

    await repo.updateProfile(
      id: 'p-1',
      displayName: 'Abdul Rehman Khan',
      role: 'caregiver',
      ageBracket: '60_69',
      preferredLocale: 'sd',
      largeTextEnabled: false,
    );

    final updated = await repo.getProfileById('p-1');
    expect(updated!.displayName, 'Abdul Rehman Khan');
    expect(updated.role, 'caregiver');
    expect(updated.preferredLocale, 'sd');
    expect(updated.largeTextEnabled, isFalse);

    final deletedCount = await repo.deleteProfile('p-1');
    expect(deletedCount, 1);
    expect(await repo.getProfileById('p-1'), isNull);
  });

  test('foreign key cascade deletes linked sessions on profile deletion', () async {
    await repo.createProfile(
      id: 'p-2',
      displayName: 'Fatima Bibi',
      role: 'older_adult',
      ageBracket: '60_69',
      preferredLocale: 'sd',
      largeTextEnabled: true,
    );

    await db
        .into(db.assessmentSessions)
        .insert(
          AssessmentSessionsCompanion.insert(
            id: 's-1',
            profileId: 'p-2',
            assessmentTypeId: 'memory',
            localeUsed: 'sd',
            startedAt: DateTime.now().millisecondsSinceEpoch,
          ),
        );

    expect(await repo.countSessionsForProfile('p-2'), 1);

    await repo.deleteProfile('p-2');

    expect(await repo.countSessionsForProfile('p-2'), 0);
    expect(await repo.countSessionsForProfile(null), 0);
  });
}
