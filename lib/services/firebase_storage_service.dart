import 'dart:io';

import 'package:firebase_storage/firebase_storage.dart';

class FirebaseStorageService {
  FirebaseStorageService({FirebaseStorage? storage})
      : _storage = storage ?? FirebaseStorage.instance;

  final FirebaseStorage _storage;

  Future<String> uploadUserProfileImage({
    required String uid,
    required File imageFile,
  }) async {
    final ref = _storage
        .ref()
        .child('users')
        .child(uid)
        .child('profile_${DateTime.now().millisecondsSinceEpoch}.jpg');

    final task = ref.putFile(
      imageFile,
      SettableMetadata(contentType: 'image/jpeg'),
    );
    final snapshot = await task;
    return snapshot.ref.getDownloadURL();
  }
}

