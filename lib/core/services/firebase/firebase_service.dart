// lib/core/services/firebase/firebase_service.dart
import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:planetic/core/services/subabase/supabase_service.dart';
import 'package:planetic/features/events/data/models/event_model.dart';

class FirebaseService {
  FirebaseService._();

  // ======= Clients =======
  static final FirebaseFirestore _db = FirebaseFirestore.instance;
  static final FirebaseAuth _auth = FirebaseAuth.instance;

  // ======= Collections =======
  static CollectionReference<Map<String, dynamic>> get _eventsCol =>
      _db.collection('events');

  static DocumentReference<Map<String, dynamic>> _userDoc(String uid) =>
      _db.collection('users').doc(uid);

  // ======= EVENTS CRUD =======

  /// Create an event (auto-id). Writes the generated id into the document.
  static Future<void> createEvent(EventModel model) async {
    final doc = _eventsCol.doc(); // auto id
    final withId = model.copyWith(id: doc.id);
    await doc.set(withId.toJson());
  }

  /// Update an existing event by id.
  static Future<void> updateEvent(EventModel model) async {
    if (model.id.isEmpty) {
      throw StateError('updateEvent: missing event id');
    }
    await _eventsCol.doc(model.id).update(model.toJson());
  }

  /// Delete an event by id.
  static Future<void> deleteEvent(String eventId) async {
    await _eventsCol.doc(eventId).delete();
  }

  /// Read all events ordered by time (newest first).
  static Future<List<EventModel>> getEvents() async {
    final qs = await _eventsCol.orderBy('timestamp').get();
    return qs.docs.map((d) => EventModel.fromFirestore(d.data())).toList();
  }

  // ======= FAVOURITES (User <-> Events) =======

  /// Add event id to current user's favourites (arrayUnion).
  static Future<void> addEventToFavourite(String eventId) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) throw StateError('addEventToFavourite: no current user');

    await _userDoc(uid).set({
      'favouriteEventsIds': FieldValue.arrayUnion([eventId]),
    }, SetOptions(merge: true));
  }

  /// Remove event id from current user's favourites (arrayRemove).
  static Future<void> removeEventFromFavourite(String eventId) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) {
      throw StateError('removeEventFromFavourite: no current user');
    }

    await _userDoc(uid).set({
      'favouriteEventsIds': FieldValue.arrayRemove([eventId]),
    }, SetOptions(merge: true));
  }

  /// (Optional) Get the current user's favourite ids to hydrate your UserProvider.
  static Future<List<String>> getCurrentUserFavouriteIds() async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return <String>[];
    final snap = await _userDoc(uid).get();
    final data = snap.data();
    if (data == null) return <String>[];
    final list = (data['favouriteEventsIds'] as List?) ?? const [];
    return list.map((e) => e.toString()).toList();
  }

  // ---- Users: fetch helpers (useful for UserProvider) ----
  static Future<Map<String, dynamic>?> getUserByIdRaw(String uid) async {
    final snap = await _userDoc(uid).get();
    return snap.data();
  }

  static Future<Map<String, dynamic>?> getCurrentUserRaw() async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return null;
    return getUserByIdRaw(uid);
  }

  // ---- Users: profile updates ----

  /// Update display name only (merge)
  static Future<void> updateUserName({
    required String uid,
    required String name,
  }) async {
    await _userDoc(uid).set({'name': name}, SetOptions(merge: true));
  }

  /// Update user profile image URL (merge)
  static Future<void> updateUserProfileImageUrl({
    required String uid,
    required String imageUrl,
  }) async {
    await _userDoc(uid).set({'imageUrl': imageUrl}, SetOptions(merge: true));
  }

  /// Upload image file to Supabase Storage, then save URL in Firestore.
  static Future<String> uploadAndSaveUserAvatar({
    required String uid,
    required File file,
  }) async {
    final url = await SupabaseService.uploadFile(uid: uid, file: file);
    await updateUserProfileImageUrl(uid: uid, imageUrl: url!);
    return url;
  }

  static Future<void> deleteUserAvatar({required String uid}) async {
    await SupabaseService.delete(uid: uid);
    await _userDoc(uid).set({'imageUrl': ''}, SetOptions(merge: true));
  }

  // ---- Password reset/change (you already had) ----
  static Future<void> resetPassword({
    required String oldPassword,
    required String newPassword,
  }) async {
    final user = _auth.currentUser;
    if (user == null || user.email == null) {
      throw FirebaseAuthException(
        code: 'no-current-user',
        message: 'No authenticated user.',
      );
    }
    final cred = EmailAuthProvider.credential(
      email: user.email!,
      password: oldPassword,
    );
    await user.reauthenticateWithCredential(cred);
    await user.updatePassword(newPassword);
  }
}
