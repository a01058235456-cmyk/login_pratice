import 'package:dio/dio.dart';
import 'auth_api.dart';

class DioAuthApi implements AuthApi {
  final Dio dio;
  DioAuthApi(this.dio);

  @override
  Future<LoginRes> login(LoginReq req) async {
    final r = await dio.post('/auth/login', data: {
      "id": req.id,
      "password": req.pw,
    });
    final j = r.data as Map<String, dynamic>;

    return LoginRes(
      success: j["success"] == true,
      accessToken: j["data"]?["access_token"],
      refreshToken: j["data"]?["refresh_token"],
      user: j["data"]?["user"],
      message: j["data"]?["message"] ?? j["message"],
    );
  }

  // ✅ 추가: 회원가입
  @override
  Future<LoginRes> register(RegisterReq req) async {
    final r = await dio.post('/auth/register', data: {
      "email": req.email,
      "password": req.pw,
      "name": req.name,
    });
    final j = r.data as Map<String, dynamic>;

    return LoginRes(
      success: j["success"] == true,
      accessToken: j["data"]?["access_token"],
      refreshToken: j["data"]?["refresh_token"],
      user: j["data"]?["user"],
      message: j["data"]?["message"] ?? j["message"],
    );
  }

  @override
  Future<UserRes> me() async {
    final r = await dio.get('/users/me');
    final j = r.data as Map<String, dynamic>;
    return UserRes(success: j["success"] == true, user: j["data"]);
  }

  @override
  Future<UserRes> updateMe(UpdateMeReq req) async {
    final r = await dio.put('/users/me', data: {"name": req.name});
    final j = r.data as Map<String, dynamic>;
    return UserRes(success: j["success"] == true, user: j["data"]);
  }

  @override
  Future<void> deleteMe() async {
    await dio.delete('/users/me');
  }

  @override
  Future<BaseRes> changePassword(ChangePasswordReq req) async {
    // mock: 현재 비번 검증 후 저장된 비번 변경
    // dio: /api/auth/change-password 같은 엔드포인트 호출
    return BaseRes(success: true, message: 'OK');
  }


}
