import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/auth/auth_controller.dart';
import '../features/auth/login_screen.dart';
import '../features/profile/profile_screen.dart';
import '../features/profile/edit_profile_screen.dart';
import '../features/settings/settings_screen.dart';
import '../features/auth/register_screen.dart';


class RouterNotifier extends ChangeNotifier {
  RouterNotifier(this.ref) {
    // auth state가 바뀔 때마다 go_router에게 "리프레시" 신호
    ref.listen<AuthState>(authControllerProvider, (_, __) {
      notifyListeners();
    });
  }

  final Ref ref;
}

final routerNotifierProvider = Provider<RouterNotifier>((ref) {
  return RouterNotifier(ref);
});

final routerProvider = Provider<GoRouter>((ref) {
  final notifier = ref.watch(routerNotifierProvider);

  return GoRouter(
    initialLocation: '/login',
    refreshListenable: notifier,
    redirect: (context, state) {
      final auth = ref.read(authControllerProvider);
      final loc = state.matchedLocation;
      final isAuthPage = (loc == '/login' || loc == '/register');

      final isLoggingIn = loc == '/login';
      final isAuthedArea = loc.startsWith('/profile') || loc.startsWith('/settings') || loc.startsWith('/edit-profile');

      // 로딩 중에는 리다이렉트 보류
      if (auth is AuthLoading) return null;

      // 비로그인인데 보호 구역이면 로그인으로
      if (auth is Unauthed && isAuthedArea) return '/login';

      // 로그인 상태인데 로그인 화면이면 프로필로
      if (auth is Authed && isLoggingIn) return '/profile';

      if (auth is Authed && isAuthPage) return '/profile';

      return null;
    },
    routes: [
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/profile',
        builder: (context, state) => const ProfileScreen(),
      ),
      GoRoute(
        path: '/edit-profile',
        builder: (context, state) => const EditProfileScreen(),
      ),
      GoRoute(
        path: '/settings',
        builder: (context, state) => const SettingsScreen(),

      ),
      GoRoute(
        path: '/register',
        builder: (context, state) => const RegisterScreen(),
      ),
      GoRoute(
        path: '/settings',
        builder: (context, state) => const SettingsScreen(),
      ),
    ],
  );
});
