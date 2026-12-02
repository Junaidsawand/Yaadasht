import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../database/app_database.dart';
import '../database/assessment_repository.dart';
import '../database/profile_repository.dart';
import '../l10n/locale_support.dart';
import '../../features/analytics/analysis_result_model.dart';
import '../../features/analytics/analytics_repository.dart';
import '../../features/analytics/analytics_service.dart';
import '../../features/reports/pdf_export_service.dart';

abstract final class PrefKeys {
  static const String localeCode = 'yaadasht.locale_code';
  static const String activeProfileId = 'yaadasht.active_profile_id';
  static const String onboardingDone = 'yaadasht.onboarding_done';
  static const String largeText = 'yaadasht.large_text';
}

/// Must be overridden in ProviderScope (or in tests with mock values).
final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError('sharedPreferencesProvider must be overridden');
});

final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});

final profileRepositoryProvider = Provider<ProfileRepository>((ref) {
  return ProfileRepository(ref.watch(appDatabaseProvider));
});

class LocaleController extends StateNotifier<Locale> {
  LocaleController(this._prefs)
    : super(AppLocaleCodes.fromCode(_prefs.getString(PrefKeys.localeCode)));

  final SharedPreferences _prefs;

  Future<void> setLocale(String languageCode) async {
    final next = AppLocaleCodes.fromCode(languageCode);
    await _prefs.setString(PrefKeys.localeCode, next.languageCode);
    state = next;
  }
}

final localeProvider = StateNotifierProvider<LocaleController, Locale>((ref) {
  return LocaleController(ref.watch(sharedPreferencesProvider));
});

class LargeTextController extends StateNotifier<bool> {
  LargeTextController(this._prefs)
    : super(_prefs.getBool(PrefKeys.largeText) ?? true);

  final SharedPreferences _prefs;

  Future<void> setEnabled(bool enabled) async {
    await _prefs.setBool(PrefKeys.largeText, enabled);
    state = enabled;
  }
}

final largeTextProvider = StateNotifierProvider<LargeTextController, bool>((
  ref,
) {
  return LargeTextController(ref.watch(sharedPreferencesProvider));
});

class OnboardingController extends StateNotifier<bool> {
  OnboardingController(this._prefs)
    : super(_prefs.getBool(PrefKeys.onboardingDone) ?? false);

  final SharedPreferences _prefs;

  Future<void> markCompleted() async {
    await _prefs.setBool(PrefKeys.onboardingDone, true);
    state = true;
  }

  Future<void> reset() async {
    await _prefs.setBool(PrefKeys.onboardingDone, false);
    state = false;
  }
}

final onboardingCompletedProvider =
    StateNotifierProvider<OnboardingController, bool>((ref) {
      return OnboardingController(ref.watch(sharedPreferencesProvider));
    });

class ActiveProfileIdController extends StateNotifier<String?> {
  ActiveProfileIdController(this._prefs)
    : super(_prefs.getString(PrefKeys.activeProfileId));

  final SharedPreferences _prefs;

  Future<void> selectProfile(String? profileId) async {
    if (profileId == null) {
      await _prefs.remove(PrefKeys.activeProfileId);
    } else {
      await _prefs.setString(PrefKeys.activeProfileId, profileId);
    }
    state = profileId;
  }
}

final activeProfileIdProvider =
    StateNotifierProvider<ActiveProfileIdController, String?>((ref) {
      return ActiveProfileIdController(ref.watch(sharedPreferencesProvider));
    });

final profilesStreamProvider = StreamProvider<List<UserProfileRecord>>((ref) {
  return ref.watch(profileRepositoryProvider).watchProfiles();
});

final activeProfileProvider = Provider<UserProfileRecord?>((ref) {
  final activeId = ref.watch(activeProfileIdProvider);
  final profilesAsync = ref.watch(profilesStreamProvider);
  return profilesAsync.whenOrNull(
    data: (profiles) {
      if (activeId == null) return null;
      for (final profile in profiles) {
        if (profile.id == activeId) return profile;
      }
      return null;
    },
  );
});

final sessionCountProvider = FutureProvider<int>((ref) {
  final activeId = ref.watch(activeProfileIdProvider);
  return ref.watch(profileRepositoryProvider).countSessionsForProfile(activeId);
});

final assessmentRepositoryProvider = Provider<AssessmentRepository>((ref) {
  return AssessmentRepository(ref.watch(appDatabaseProvider));
});

/// Overrideable seed generator for deterministic widget testing.
final trialSeedFactoryProvider = Provider<int Function()>((ref) {
  return () => DateTime.now().microsecondsSinceEpoch & 0x7fffffff;
});

final recoverableSessionProvider = FutureProvider<AssessmentSessionRecord?>((
  ref,
) {
  final activeId = ref.watch(activeProfileIdProvider);
  if (activeId == null) return Future.value(null);
  return ref.watch(assessmentRepositoryProvider).getRecoverableSession(activeId);
});

final analyticsRepositoryProvider = Provider<AnalyticsRepository>((ref) {
  return AnalyticsRepository(ref.watch(appDatabaseProvider));
});

final analyticsServiceProvider = Provider<AnalyticsService>((ref) {
  return AnalyticsService(ref.watch(analyticsRepositoryProvider));
});

final profileAnalysisProvider = FutureProvider<ProfileAnalysisBundle?>((ref) {
  final activeId = ref.watch(activeProfileIdProvider);
  if (activeId == null) return Future.value(null);
  return ref.watch(analyticsServiceProvider).analyzeProfile(activeId);
});

final pdfExportServiceProvider = Provider<PdfExportService>((ref) {
  return const PrintingPdfExportService();
});

