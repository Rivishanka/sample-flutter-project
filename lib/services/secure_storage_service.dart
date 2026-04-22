import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class SecureStorageService {
  SecureStorageService({FlutterSecureStorage? storage})
      : _storage = storage ?? const FlutterSecureStorage();

  final FlutterSecureStorage _storage;

  static const _keyUid = 'session_uid';
  static const _keyUsername = 'session_username';

  Future<void> saveSession({
    required String uid,
    required String username,
  }) async {
    await _storage.write(key: _keyUid, value: uid);
    await _storage.write(key: _keyUsername, value: username);
  }

  Future<String?> readUid() => _storage.read(key: _keyUid);
  Future<String?> readUsername() => _storage.read(key: _keyUsername);

  Future<void> clearSession() async {
    await _storage.delete(key: _keyUid);
    await _storage.delete(key: _keyUsername);
  }
}

