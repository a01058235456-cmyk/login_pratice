import '../api/auth_api.dart';
import '../local/token_store.dart';
import '../local/user_store.dart';

class AuthRepository {
  final AuthApi api;
  final TokenStore tokenStore;
  final UserStore userStore;

  AuthRepository({
    required this.api,
    required this.tokenStore,
    required this.userStore,
  });

  Future<bool> hasSession() async {
    final t = await tokenStore.readAccess();
    return (t != null && t.isNotEmpty);
  }

  Future<Map<String, dynamic>> login({required String id, required String pw}) async {
    final res = await api.login(LoginReq(id: id, pw: pw));
    if (!res.success || res.accessToken == null || res.refreshToken == null || res.user == null) {
      throw Exception(res.message ?? "로그인 실패");
    }

    await tokenStore.save(access: res.accessToken!, refresh: res.refreshToken!);
    await userStore.saveUser(res.user!);
    return res.user!;
  }

  Future<Map<String, dynamic>> me() async {
    final res = await api.me();
    if (!res.success || res.user == null) throw Exception(res.message ?? "me 실패");
    await userStore.saveUser(res.user!);
    return res.user!;
  }

  Future<Map<String, dynamic>> updateName(String name) async {
    final res = await api.updateMe(UpdateMeReq(name: name));
    if (!res.success || res.user == null) throw Exception(res.message ?? "업데이트 실패");
    await userStore.saveUser(res.user!);
    return res.user!;
  }

  Future<Map<String, dynamic>> register({
    required String email,
    required String pw,
    required String name,
  }) async {
    final res = await api.register(RegisterReq(email: email, pw: pw, name: name));
    if (!res.success || res.accessToken == null || res.refreshToken == null || res.user == null) {
      throw Exception(res.message ?? "회원가입 실패");
    }

    await tokenStore.save(access: res.accessToken!, refresh: res.refreshToken!);
    await userStore.saveUser(res.user!);
    return res.user!;
  }

  Future<void> logout() async {
    await tokenStore.clear();
    await userStore.clear();
  }

  Future<void> deleteAccount() async {
    await api.deleteMe();
    await logout();
  }

  /// ✅ 비밀번호 변경
  /// - 성공/실패는 api가 내려주는 success로 판단
  /// - 실패 시 Exception 던져서 Controller에서 AuthError로 처리되게 함
  Future<void> changePassword({
    required String currentPw,
    required String newPw,
  }) async {
    final res = await api.changePassword(
      ChangePasswordReq(currentPw: currentPw, newPw: newPw),
    );

    if (!res.success) {
      throw Exception(res.message ?? "비밀번호 변경 실패");
    }
  }

  Future<Map<String, dynamic>?> readCachedUser() => userStore.readUser();
}
