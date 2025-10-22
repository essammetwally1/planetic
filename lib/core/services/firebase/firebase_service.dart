// lib/core/services/firebase/firebase_service.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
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
    final qs = await _eventsCol.orderBy('timestamp', descending: true).get();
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
}
