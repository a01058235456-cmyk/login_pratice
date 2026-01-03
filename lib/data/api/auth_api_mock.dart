import 'dart:async';
import 'auth_api.dart';

class MockAuthApi implements AuthApi {
  // ✅ 메모리 유저 DB (앱 켜져있는 동안 유지)
  final Map<String, Map<String, dynamic>> _usersByEmail = {
    "test@demo.com": {"id": 1, "email": "test@demo.com", "name": "테스트유저", "pw": "1234"},
  };

  String? _currentEmail;

  @override
  Future<LoginRes> login(LoginReq req) async {
    await Future.delayed(const Duration(milliseconds: 350));

    final u = _usersByEmail[req.id];
    if (u == null || u["pw"] != req.pw) {
      return LoginRes(success: false, message: "로그인 실패");
    }

    _currentEmail = req.id;

    return LoginRes(
      success: true,
      accessToken: "access_dummy_${u["id"]}",
      refreshToken: "refresh_dummy_${u["id"]}",
      user: {"id": u["id"], "email": u["email"], "name": u["name"]},
      message: "로그인 성공",
    );
  }

  @override
  Future<LoginRes> register(RegisterReq req) async {
    await Future.delayed(const Duration(milliseconds: 450));

    if (_usersByEmail.containsKey(req.email)) {
      return LoginRes(success: false, message: "이미 가입된 이메일입니다.");
    }

    final newId = _usersByEmail.length + 1;
    _usersByEmail[req.email] = {
      "id": newId,
      "email": req.email,
      "name": req.name,
      "pw": req.pw,
    };
    _currentEmail = req.email;

    return LoginRes(
      success: true,
      accessToken: "access_dummy_$newId",
      refreshToken: "refresh_dummy_$newId",
      user: {"id": newId, "email": req.email, "name": req.name},
      message: "회원가입 성공",
    );
  }

  @override
  Future<UserRes> me() async {
    await Future.delayed(const Duration(milliseconds: 200));
    if (_currentEmail == null) return UserRes(success: false, message: "Not logged in");

    final u = _usersByEmail[_currentEmail!];
    if (u == null) return UserRes(success: false, message: "User not found");

    return UserRes(
      success: true,
      user: {"id": u["id"], "email": u["email"], "name": u["name"]},
    );
  }

  @override
  Future<UserRes> updateMe(UpdateMeReq req) async {
    await Future.delayed(const Duration(milliseconds: 300));
    if (_currentEmail == null) return UserRes(success: false, message: "Not logged in");

    final u = _usersByEmail[_currentEmail!];
    if (u == null) return UserRes(success: false, message: "User not found");

    u["name"] = req.name;

    return UserRes(
      success: true,
      user: {"id": u["id"], "email": u["email"], "name": u["name"]},
      message: "변경 완료",
    );
  }

  @override
  Future<void> deleteMe() async {
    await Future.delayed(const Duration(milliseconds: 300));
    if (_currentEmail == null) return;

    _usersByEmail.remove(_currentEmail!);
    _currentEmail = null;
  }
  @override
  Future<BaseRes> changePassword(ChangePasswordReq req) async {
    // mock: 현재 비번 검증 후 저장된 비번 변경
    // dio: /api/auth/change-password 같은 엔드포인트 호출
    return BaseRes(success: true, message: 'OK');
  }

}
