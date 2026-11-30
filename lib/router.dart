
import 'package:go_router/go_router.dart';

import 'auth_service.dart';
import 'home_page.dart';
import 'fav_page.dart';
import 'login_page.dart';
import 'signup_page.dart';

final router = GoRouter(
  initialLocation: '/login',

  redirect: (context, state) async {
    final isLoggedIn = await AuthService.isLoggedIn();

    final isLoggingIn = state.matchedLocation == '/login';
    final isSigningUp = state.matchedLocation == '/signup';

    if (!isLoggedIn && !isLoggingIn && !isSigningUp) {
      return '/login';
    }

    if (isLoggedIn && (isLoggingIn || isSigningUp)) {
      return '/home';
    }

    return null;
  },

  routes: [
    GoRoute(
      path: '/login',
      builder: (context, state) => const LoginPage(),
    ),
    GoRoute(
      path: '/signup',
      builder: (context, state) => const SignupPage(),
    ),
    GoRoute(
      path: '/home',
      builder: (context, state) => const HomePage(),
    ),
    GoRoute(
      path: '/fav',
      builder: (context, state) => const FavPage(),
    ),
  ],
);
