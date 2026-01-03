/// lib/data/api/auth_api.dart
///
/// ✅ 기존 스펙은 그대로 두고,
/// ✅ "비밀번호 변경"만 DTO + API 메서드로 추가한 전체 코드입니다.
///
/// (주의) 이 파일을 바꾸면,
/// MockAuthApi / DioAuthApi / AuthRepository 쪽도 같은 시그니처로 한 줄씩 추가해야 컴파일이 됩니다.

abstract class AuthApi {
  Future<LoginRes> login(LoginReq req);
  Future<UserRes> me();
  Future<UserRes> updateMe(UpdateMeReq req);
  Future<LoginRes> register(RegisterReq req);
  Future<void> deleteMe();

  // ✅ 추가: 비밀번호 변경
  Future<BaseRes> changePassword(ChangePasswordReq req);
}

class LoginReq {
  final String id;
  final String pw;
  LoginReq({required this.id, required this.pw});
}

class LoginRes {
  final bool success;
  final String? accessToken;
  final String? refreshToken;
  final Map<String, dynamic>? user; // {id,email,name...}
  final String? message;

  LoginRes({
    required this.success,
    this.accessToken,
    this.refreshToken,
    this.user,
    this.message,
  });
}

class UserRes {
  final bool success;
  final Map<String, dynamic>? user;
  final String? message;

  UserRes({required this.success, this.user, this.message});
}

class UpdateMeReq {
  final String name;
  UpdateMeReq({required this.name});
}

class RegisterReq {
  final String email;
  final String pw;
  final String name;
  RegisterReq({required this.email, required this.pw, required this.name});
}

/// ✅ 추가: 공통 응답(성공/메시지)
class BaseRes {
  final bool success;
  final String? message;

  BaseRes({required this.success, this.message});
}

/// ✅ 추가: 비밀번호 변경 요청 DTO
class ChangePasswordReq {
  final String currentPw;
  final String newPw;

  ChangePasswordReq({
    required this.currentPw,
    required this.newPw,
  });
}
