import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Sigurno cuvanje JWT tokena na uredjaju (paket flutter_secure_storage).
class TokenStorageService {
  TokenStorageService({FlutterSecureStorage? storage})
      : _storage = storage ?? const FlutterSecureStorage();

  static const String _tokenKey = 'gradevent_jwt_token';
  static const String _userIdKey = 'gradevent_user_id';

  final FlutterSecureStorage _storage;

  Future<void> saveSession({
    required String token,
    required String userId,
  }) async {
    await _storage.write(key: _tokenKey, value: token);
    await _storage.write(key: _userIdKey, value: userId);
  }

  Future<String?> getToken() => _storage.read(key: _tokenKey);

  Future<String?> getUserId() => _storage.read(key: _userIdKey);

  Future<void> clearSession() async {
    await _storage.delete(key: _tokenKey);
    await _storage.delete(key: _userIdKey);
  }
}
