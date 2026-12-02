import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/providers/app_providers.dart';
import '../features/analytics/analytics_dashboard_screen.dart';
import '../features/analytics/progress_visualization_screen.dart';
import '../features/assessments/shared/assessment_categories_screen.dart';
import '../features/assessments/shared/assessment_runner_screen.dart';
import '../features/dashboard/home_dashboard_screen.dart';
import '../features/history/history_screen.dart';
import '../features/onboarding/onboarding_screen.dart';
import '../features/profile/profile_form_screen.dart';
import '../features/profile/profile_list_screen.dart';
import '../features/reports/reports_screen.dart';
import '../features/settings/settings_screen.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  final onboardingDone = ref.read(onboardingCompletedProvider);

  return GoRouter(
    initialLocation: onboardingDone ? '/dashboard' : '/onboarding',
    routes: [
      GoRoute(
        path: '/onboarding',
        builder: (context, state) => const OnboardingScreen(),
      ),
      GoRoute(
        path: '/dashboard',
        builder: (context, state) => const HomeDashboardScreen(),
      ),
      GoRoute(
        path: '/profiles',
        builder: (context, state) => const ProfileListScreen(),
      ),
      GoRoute(
        path: '/profiles/new',
        builder: (context, state) => const ProfileFormScreen(),
      ),
      GoRoute(
        path: '/profiles/:id/edit',
        builder:
            (context, state) =>
                ProfileFormScreen(profileId: state.pathParameters['id']),
      ),
      GoRoute(
        path: '/assessments',
        builder: (context, state) => const AssessmentCategoriesScreen(),
      ),
      GoRoute(
        path: '/assessments/run/:activityCode',
        builder:
            (context, state) => AssessmentRunnerScreen(
              activityCode: state.pathParameters['activityCode'],
            ),
      ),
      GoRoute(
        path: '/assessments/resume/:sessionId',
        builder:
            (context, state) => AssessmentRunnerScreen(
              resumeSessionId: state.pathParameters['sessionId'],
            ),
      ),
      GoRoute(
        path: '/analytics',
        builder: (context, state) => const ProfileAnalyticsDashboardScreen(),
      ),
      GoRoute(
        path: '/analytics/progress',
        builder:
            (context, state) => ProgressVisualizationScreen(
              initialActivityCode: state.uri.queryParameters['activity'],
            ),
      ),
      GoRoute(
        path: '/history',
        builder: (context, state) => const HistoryScreen(),
      ),
      GoRoute(
        path: '/reports',
        builder: (context, state) => const ReportsScreen(),
      ),
      GoRoute(
        path: '/settings',
        builder: (context, state) => const SettingsScreen(),
      ),
    ],
  );
});
