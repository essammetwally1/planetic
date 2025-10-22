import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../domain/user_model.dart';

class FirebaseAuthService {
  final FirebaseAuth _auth;
  final FirebaseFirestore _db;

  FirebaseAuthService({FirebaseAuth? auth, FirebaseFirestore? db})
    : _auth = auth ?? FirebaseAuth.instance,
      _db = db ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _users =>
      _db.collection('users');

  Future<UserModel> register({
    required String name,
    required String email,
    required String password,
  }) async {
    try {
      final cred = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      final uid = cred.user!.uid;
      final profile = UserModel(
        id: uid,
        name: name,
        email: email,
        imageUrl: null,
        favouriteEventsIds: const [],
      );

      await _users.doc(uid).set(profile.toJson());
      return profile;
    } on FirebaseAuthException catch (e) {
      throw AuthFriendlyException.fromFirebaseAuth(e);
    } on FirebaseException catch (e) {
      throw AuthFriendlyException('Firestore error: ${e.message ?? e.code}');
    }
  }

  Future<UserModel> login({
    required String email,
    required String password,
  }) async {
    try {
      final cred = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      return await getUserById(cred.user!.uid) ??
          UserModel(
            id: cred.user!.uid,
            name: cred.user!.displayName ?? '',
            email: cred.user!.email ?? email,
            imageUrl: cred.user!.photoURL,
            favouriteEventsIds: const [],
          );
    } on FirebaseAuthException catch (e) {
      throw AuthFriendlyException.fromFirebaseAuth(e);
    }
  }

  Future<void> logout() async {
    await _auth.signOut();
  }

  Future<UserModel?> getUserById(String uid) async {
    try {
      final snap = await _users.doc(uid).get();
      if (!snap.exists) return null;
      return UserModel.fromJson(snap.data()!..putIfAbsent('id', () => uid));
    } on FirebaseException catch (e) {
      throw AuthFriendlyException('Firestore error: ${e.message ?? e.code}');
    }
  }
}

class AuthFriendlyException implements Exception {
  final String message;
  AuthFriendlyException(this.message);

  @override
  String toString() => message;

  static AuthFriendlyException fromFirebaseAuth(FirebaseAuthException e) {
    switch (e.code) {
      case 'user-not-found':
        return AuthFriendlyException('No user found with this email.');
      case 'wrong-password':
        return AuthFriendlyException('Incorrect password. Please try again.');
      case 'invalid-email':
        return AuthFriendlyException('Please enter a valid email address.');
      case 'user-disabled':
        return AuthFriendlyException('This account has been disabled.');
      case 'email-already-in-use':
        return AuthFriendlyException('This email is already registered.');
      case 'weak-password':
        return AuthFriendlyException('Password is too weak.');
      case 'operation-not-allowed':
        return AuthFriendlyException(
          'Email/password accounts are not enabled.',
        );
      default:
        return AuthFriendlyException(e.message ?? 'Authentication failed.');
    }
  }
}
