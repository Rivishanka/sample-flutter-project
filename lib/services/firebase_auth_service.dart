import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/user_model.dart';

class FirebaseAuthService {
  FirebaseAuthService({
    FirebaseAuth? auth,
    FirebaseFirestore? firestore,
  })  : _auth = auth ?? FirebaseAuth.instance,
        _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  // Username is mapped to a stable internal "email" for Firebase Auth.
  // Keep this centralized so you can swap strategy later.
  String usernameToEmail(String username) {
    final normalized = username.trim().toLowerCase();
    return '$normalized@app.local';
  }

  Future<UserCredential> loginWithUsername({
    required String username,
    required String password,
  }) async {
    final email = usernameToEmail(username);
    return _auth.signInWithEmailAndPassword(email: email, password: password);
  }

  Future<UserCredential> signUpWithUsername({
    required String username,
    required String password,
  }) async {
    final email = usernameToEmail(username);
    return _auth.createUserWithEmailAndPassword(email: email, password: password);
  }

  Future<void> saveUserProfile(UserModel user) async {
    await _firestore.collection('users').doc(user.uid).set(user.toMap());
  }

  Future<UserModel?> fetchUserProfile(String uid) async {
    final snap = await _firestore.collection('users').doc(uid).get();
    final data = snap.data();
    if (data == null) return null;
    return UserModel.fromMap(data);
  }

  User? currentUser() => _auth.currentUser;

  Future<void> logout() => _auth.signOut();
}

