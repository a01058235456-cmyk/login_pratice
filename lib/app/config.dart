class AppConfig {
  static const bool useMockBackend = true; // ✅ 나중에 false로 바꾸면 RealApi 사용
  static const String apiBaseUrl = 'http://localhost:4000'; // 안드로이드 에뮬레이터
}