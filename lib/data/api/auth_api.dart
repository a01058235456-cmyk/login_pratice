abstract class AuthApi {
  Future<LoginRes> login(LoginReq req);
  Future<UserRes> me();
  Future<UserRes> updateMe(UpdateMeReq req);
  Future<LoginRes> register(RegisterReq req);
  Future<void> deleteMe();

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
