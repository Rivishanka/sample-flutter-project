import 'dart:io';

import '../../models/user_model.dart';
import '../../services/firebase_auth_service.dart';
import '../../services/firebase_storage_service.dart';
import '../../services/secure_storage_service.dart';

class AuthController {
  AuthController({
    FirebaseAuthService? authService,
    FirebaseStorageService? storageService,
    SecureStorageService? secureStorage,
  })  : _authService = authService ?? FirebaseAuthService(),
        _storageService = storageService ?? FirebaseStorageService(),
        _secureStorage = secureStorage ?? SecureStorageService();

  final FirebaseAuthService _authService;
  final FirebaseStorageService _storageService;
  final SecureStorageService _secureStorage;

  static const bool _skipFirebaseAuth =
      bool.fromEnvironment('SKIP_FIREBASE_AUTH', defaultValue: false);

  Future<void> login({
    required String username,
    required String password,
  }) async {
    if (_skipFirebaseAuth) {
      await Future<void>.delayed(const Duration(milliseconds: 400));
      await _secureStorage.saveSession(uid: 'debug_uid', username: username.trim());
      return;
    }
    final credential = await _authService.loginWithUsername(
      username: username,
      password: password,
    );
    final uid = credential.user?.uid;
    if (uid == null) {
      throw Exception('Login failed: missing user.');
    }
    await _secureStorage.saveSession(uid: uid, username: username.trim());
  }

  Future<void> signUp({
    required String username,
    required String password,
    required String name,
    required String address,
    required String phone,
    required String gender,
    File? profileImage,
  }) async {
    if (_skipFirebaseAuth) {
      await Future<void>.delayed(const Duration(milliseconds: 600));
      return;
    }
    final credential = await _authService.signUpWithUsername(
      username: username,
      password: password,
    );

    final uid = credential.user?.uid;
    if (uid == null) {
      throw Exception('Signup failed: missing user.');
    }

    final imageUrl = profileImage == null
        ? ''
        : await _storageService.uploadUserProfileImage(
            uid: uid,
            imageFile: profileImage,
          );

    final user = UserModel(
      uid: uid,
      username: username.trim(),
      name: name.trim(),
      address: address.trim(),
      phone: phone.trim(),
      gender: gender,
      profileImageUrl: imageUrl,
      createdAtMillis: DateTime.now().millisecondsSinceEpoch,
    );

    await _authService.saveUserProfile(user);
  }

  Future<UserModel?> currentUserProfile() async {
    final user = _authService.currentUser();
    if (user == null) return null;
    return _authService.fetchUserProfile(user.uid);
  }

  Future<void> logout() async {
    await _authService.logout();
    await _secureStorage.clearSession();
  }
}

