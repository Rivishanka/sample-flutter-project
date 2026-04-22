import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

class Settings {
  static const String _keySessionUid = 'session_uid';
  static const String _keySessionUsername = 'session_username';

  static Future<void> saveSession({
    required String uid,
    required String username,
  }) async {
    final CustomStorage storage = CustomStorage();
    await storage.setString(_keySessionUid, uid);
    await storage.setString(_keySessionUsername, username);
  }

  static Future<String?> readUid() async {
    final CustomStorage storage = CustomStorage();
    return storage.getString(_keySessionUid);
  }

  static Future<String?> readUsername() async {
    final CustomStorage storage = CustomStorage();
    return storage.getString(_keySessionUsername);
  }

  static Future<void> clearSession() async {
    await SecureStorage().deleteSecureData(_keySessionUid);
    await SecureStorage().deleteSecureData(_keySessionUsername);
  }

  static Future<void> setFcmToken(String? token) async {
    final CustomStorage sharedPrefs = CustomStorage();
    await sharedPrefs.setString('fcm_token', token);
  }

  static Future<String?> getFcmToken() async {
    final CustomStorage sharedPrefs = CustomStorage();
    return await sharedPrefs.getString('fcm_token');
  }

  // NOTE: Certificate methods from your sample are omitted here because this
  // project doesn't currently have a Certificate model.

  static Future<void> setWalletId(String? walletId) async {
    final CustomStorage sharedPrefs = CustomStorage();
    await sharedPrefs.setString('wallet_id', walletId);
  }

  static Future<String?> getWalletId() async {
    final CustomStorage sharedPrefs = CustomStorage();
    return await sharedPrefs.getString('wallet_id');
  }

  static Future<String> getNewTraceID() async {
    final SharedPreferences sharedPrefs = await SharedPreferences.getInstance();
    final current = sharedPrefs.getInt('trace_id');
    if (current == null) {
      sharedPrefs.setInt('trace_id', 1);
    } else {
      sharedPrefs.setInt('trace_id', current + 1);
    }
    return sharedPrefs.getInt('trace_id').toString();
  }
}

class CustomStorage {
  Future<String?> getString(String key) async {
    final SharedPreferences sharedPrefs = await SharedPreferences.getInstance();
    final val = sharedPrefs.getString(key);
    if (val?.isNotEmpty ?? false) {
      await sharedPrefs.remove(key);
      await setString(key, val);
    }
    final SecureStorage secureStorage = SecureStorage();
    final String? value = await secureStorage.readSecureData(key);
    return value;
  }

  Future<void> setString(String key, String? value) async {
    final SecureStorage secureStorage = SecureStorage();
    await secureStorage.writeSecureData(key, value);
  }

  Future<bool?> getBool(String key) async {
    final SharedPreferences sharedPrefs = await SharedPreferences.getInstance();
    return sharedPrefs.getBool(key);
  }

  Future<void> setBool(String key, bool value) async {
    final SharedPreferences sharedPrefs = await SharedPreferences.getInstance();
    await sharedPrefs.setBool(key, value);
  }

  Future<int?> getInt(String key) async {
    final SharedPreferences sharedPrefs = await SharedPreferences.getInstance();
    final int? val = sharedPrefs.getInt(key);
    if (val != null) {
      await sharedPrefs.remove(key);
      await setInt(key, val);
    }
    final SecureStorage secureStorage = SecureStorage();
    final int? value = int.tryParse(await secureStorage.readSecureData(key) ?? '');
    return value;
  }

  Future<void> setInt(String key, int? value) async {
    final SecureStorage secureStorage = SecureStorage();
    await secureStorage.writeSecureData(key, value?.toString());
  }

  Future<void> deleteStorage() async {
    final SharedPreferences preferences = await SharedPreferences.getInstance();
    await preferences.clear();
    await SecureStorage().deleteAll();
  }
}

class SecureStorage {
  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  Future<void> writeSecureData(String key, dynamic value) async {
    await _storage.write(key: key, value: value?.toString());
  }

  Future<String?> readSecureData(String key) async {
    return _storage.read(key: key);
  }

  Future<void> deleteSecureData(String key) async {
    await _storage.delete(key: key);
  }

  Future<void> deleteAll() async {
    await _storage.deleteAll();
  }
}

