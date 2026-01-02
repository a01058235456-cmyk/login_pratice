import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../app/config.dart';
import '../../data/api/auth_api.dart';
import '../../data/api/auth_api_dio.dart';
import '../../data/api/auth_api_mock.dart';
import '../../data/local/token_store.dart';
import '../../data/local/user_store.dart';
import '../../data/repo/auth_repository.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:dio/dio.dart';
import 'package:state_notifier/state_notifier.dart';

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
class AuthLoading extends AuthState { const AuthLoading(); }
class Authed extends AuthState {
  final Map<String, dynamic> user;
  const Authed(this.user);
}
class Unauthed extends AuthState { const Unauthed(); }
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
      // 토큰 없음 → 혹시 캐시만 있나 확인할 필요는 없지만, 보통은 비로그인 처리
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
}
