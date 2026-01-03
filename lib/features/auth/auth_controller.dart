import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:dio/dio.dart';
import 'package:state_notifier/state_notifier.dart';

import '../../app/config.dart';
import '../../data/api/auth_api.dart';
import '../../data/api/auth_api_dio.dart';
import '../../data/api/auth_api_mock.dart';
import '../../data/local/token_store.dart';
import '../../data/local/user_store.dart';
import '../../data/repo/auth_repository.dart';

final secureStorageProvider = Provider((ref) => const FlutterSecureStorage());
final tokenStoreProvider = Provider((ref) => TokenStore(ref.watch(secureStorageProvider)));
final userStoreProvider = Provider((ref) => UserStore());

final dioProvider = Provider((ref) {
  final dio = Dio(BaseOptions(baseUrl: AppConfig.apiBaseUrl));
  // ✅ Authorization 자동 첨부
  dio.interceptors.add(InterceptorsWrapper(
    onRequest: (options, handler) async {
      final token = await ref.read(tokenStoreProvider).readAccess();
      if (token != null && token.isNotEmpty) {
        options.headers['Authorization'] = 'Bearer $token';
      }
      handler.next(options);
    },
  ));
  return dio;
});

final authApiProvider = Provider<AuthApi>((ref) {
  if (AppConfig.useMockBackend) return MockAuthApi();
  return DioAuthApi(ref.watch(dioProvider));
});

final authRepoProvider = Provider((ref) => AuthRepository(
  api: ref.watch(authApiProvider),
  tokenStore: ref.watch(tokenStoreProvider),
  userStore: ref.watch(userStoreProvider),
));

sealed class AuthState {
  const AuthState();
}

class AuthLoading extends AuthState {
  const AuthLoading();
}

class Authed extends AuthState {
  final Map<String, dynamic> user;
  const Authed(this.user);
}

class Unauthed extends AuthState {
  const Unauthed();
}

class AuthError extends AuthState {
  final String message;
  const AuthError(this.message);
}

final authControllerProvider = StateNotifierProvider<AuthController, AuthState>((ref) {
  return AuthController(ref.watch(authRepoProvider));
});

class AuthController extends StateNotifier<AuthState> {
  final AuthRepository repo;
  AuthController(this.repo) : super(const AuthLoading());

  Future<void> register(String email, String pw, String name) async {
    state = const AuthLoading();
    try {
      final user = await repo.register(email: email, pw: pw, name: name);
      state = Authed(user);
    } catch (e) {
      state = AuthError(e.toString());
    }
  }

  Future<void> bootstrap() async {
    state = const AuthLoading();
    final has = await repo.hasSession();
    if (!has) {
      state = const Unauthed();
      return;
    }
    try {
      final user = await repo.me(); // mock에서도 동작
      state = Authed(user);
    } catch (_) {
      await repo.logout();
      state = const Unauthed();
    }
  }

  Future<void> login(String id, String pw) async {
    state = const AuthLoading();
    try {
      final user = await repo.login(id: id, pw: pw);
      state = Authed(user);
    } catch (e) {
      state = AuthError(e.toString());
    }
  }

  Future<void> logout() async {
    await repo.logout();
    state = const Unauthed();
  }

  Future<void> updateName(String name) async {
    state = const AuthLoading();
    try {
      final user = await repo.updateName(name);
      state = Authed(user);
    } catch (e) {
      state = AuthError(e.toString());
    }
  }

  Future<void> deleteAccount() async {
    state = const AuthLoading();
    try {
      await repo.deleteAccount();
      state = const Unauthed();
    } catch (e) {
      state = AuthError(e.toString());
    }
  }

  /// ✅ 추가: 비밀번호 변경 (설정 화면에서 호출)
  /// - 성공하면 true
  /// - 실패하면 state가 AuthError가 되며 false 반환
  Future<bool> changePassword({
    required String currentPw,
    required String newPw,
  }) async {
    // 로그인 상태가 아니면 변경 불가
    final s = state;
    if (s is! Authed) {
      state = const AuthError('로그인 후 이용할 수 있습니다.');
      return false;
    }

    state = const AuthLoading();
    try {
      await repo.changePassword(currentPw: currentPw, newPw: newPw);

      // 변경 후 사용자 정보 재조회(원하시면 생략 가능)
      final user = await repo.me();
      state = Authed(user);
      return true;
    } catch (e) {
      state = AuthError(e.toString());
      return false;
    }
  }
}
