import 'package:flexeon/models/session_model.dart';
import 'package:flexeon/providers/app_controller.dart';
import 'package:flexeon/screens/dashboard_screen.dart';
import 'package:flexeon/screens/data_screen.dart';
import 'package:flexeon/screens/exercise_screen.dart';
import 'package:flexeon/screens/feedback_screen.dart';
import 'package:flexeon/screens/login_screen.dart';
import 'package:flexeon/screens/onboarding_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final appController = ref.watch(appControllerProvider);

  return GoRouter(
    initialLocation: '/login',
    refreshListenable: appController,
    routes: [
      GoRoute(path: '/', redirect: (_, __) => '/login'),
      GoRoute(path: '/login', builder: (context, state) => const LoginScreen()),
      GoRoute(
        path: '/onboarding',
        builder: (context, state) => const OnboardingScreen(),
      ),
      GoRoute(
        path: '/dashboard',
        builder: (context, state) => const DashboardScreen(),
      ),
      GoRoute(
        path: '/exercise/:exerciseId',
        builder: (context, state) => ExerciseScreen(
          exerciseId: state.pathParameters['exerciseId'] ?? '',
        ),
      ),
      GoRoute(
        path: '/feedback/:sessionId',
        builder: (context, state) => FeedbackScreen(
          sessionId: state.pathParameters['sessionId'] ?? '',
          sessionDraft: state.extra is SessionModel
              ? state.extra as SessionModel
              : null,
        ),
      ),
      GoRoute(path: '/data', builder: (context, state) => const DataScreen()),
    ],
    redirect: (context, state) {
      if (appController.isInitializing) {
        return null;
      }

      final path = state.matchedLocation;
      final isOnLogin = path == '/login';
      final isOnOnboarding = path == '/onboarding';

      if (!appController.isAuthenticated) {
        return isOnLogin ? null : '/login';
      }

      if (appController.needsOnboarding) {
        return isOnOnboarding ? null : '/onboarding';
      }

      if (isOnLogin || isOnOnboarding || path == '/') {
        return '/dashboard';
      }

      return null;
    },
  );
});
