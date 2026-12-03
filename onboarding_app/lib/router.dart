import 'package:go_router/go_router.dart';
import 'pages/home_page.dart';
import 'pages/login_page.dart';
import 'pages/onboarding_page.dart';
import 'services/prefs_service.dart';

final router = GoRouter(
  initialLocation: '/home',
  redirect: (context, state) {
    final loc = state.matchedLocation;

    // 1. Belum onboarding -> paksa ke /onboarding
    if (!PrefsService.isOnboardingDone()) {
      return loc == '/onboarding' ? null : '/onboarding';
    }

    // 2. Sudah onboarding, belum login -> /login
    if (!PrefsService.isLoggedIn()) {
      return loc == '/login' ? null : '/login';
    }

    // 3. Sudah login, tetapi membuka /login atau /onboarding -> /home
    if (loc == '/login' || loc == '/onboarding') return '/home';

    return null; // tetap ke halaman tujuan
  },
  routes: [
    GoRoute(
      path: '/onboarding',
      builder: (context, state) => const OnboardingPage(),
    ),
    GoRoute(
      path: '/login',
      builder: (context, state) => const LoginPage(),
    ),
    GoRoute(
      path: '/home',
      builder: (context, state) => const HomePage(),
    ),
  ],
);