import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

abstract class TokenStoreBase {
  Future<void> save({required String access, required String refresh});
  Future<String?> readAccess();
  Future<String?> readRefresh();
  Future<void> clear();
}

/// 모바일/데스크탑: SecureStorage 사용
class TokenStore implements TokenStoreBase {
  final FlutterSecureStorage storage;
  TokenStore(this.storage);

  static const _kAccess = 'access_token';
  static const _kRefresh = 'refresh_token';

  @override
  Future<void> save({required String access, required String refresh}) async {
    await storage.write(key: _kAccess, value: access);
    await storage.write(key: _kRefresh, value: refresh);
  }

  @override
  Future<String?> readAccess() => storage.read(key: _kAccess);

  @override
  Future<String?> readRefresh() => storage.read(key: _kRefresh);

  @override
  Future<void> clear() async {
    await storage.delete(key: _kAccess);
    await storage.delete(key: _kRefresh);
  }
}

/// ✅ Web(Chrome): 메모리 저장소(새로고침하면 초기화)
class MemoryTokenStore implements TokenStoreBase {
  final Map<String, String> _m = {};

  static const _kAccess = 'access_token';
  static const _kRefresh = 'refresh_token';

  @override
  Future<void> save({required String access, required String refresh}) async {
    _m[_kAccess] = access;
    _m[_kRefresh] = refresh;
  }

  @override
  Future<String?> readAccess() async => _m[_kAccess];

  @override
  Future<String?> readRefresh() async => _m[_kRefresh];

  @override
  Future<void> clear() async {
    _m.remove(_kAccess);
    _m.remove(_kRefresh);
  }
}

/// ✅ 환경에 따라 자동 선택
TokenStoreBase createTokenStore(FlutterSecureStorage secureStorage) {
  if (kIsWeb) return MemoryTokenStore();
  return TokenStore(secureStorage);
}
