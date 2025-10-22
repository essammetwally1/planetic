// lib/services/firebase_service.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:planetic/features/auth/domain/user_model.dart';
import 'package:planetic/features/events/data/models/event_model.dart';

class FirebaseService {
  static CollectionReference<UserModel> getUsersCollection() =>
      FirebaseFirestore.instance
          .collection('users')
          .withConverter<UserModel>(
            fromFirestore: (doc, _) => UserModel.fromJson(doc.data()!),
            toFirestore: (user, _) => user.toJson(),
          );

  static CollectionReference<EventModel> getEventsCollection() =>
      FirebaseFirestore.instance
          .collection('events')
          .withConverter<EventModel>(
            fromFirestore: (docSnapshot, _) =>
                EventModel.fromFirestore(docSnapshot.data()!),
            toFirestore: (event, _) => event.toJson(),
          );

  static Future<void> createEvent(EventModel event) {
    final eventsCollection = getEventsCollection();
    final docs = eventsCollection.doc();
    event.id = docs.id;
    return docs.set(event);
  }

  static Future<List<EventModel>> getEvents() async {
    final eventsCollection = getEventsCollection();
    final querySnapshot = await eventsCollection.orderBy('timestamp').get();
    return querySnapshot.docs.map((event) => event.data()).toList();
  }

  static Future<bool> deleteEvent(String eventId) async {
    try {
      await getEventsCollection().doc(eventId).delete();
      return true;
    } catch (e) {
      return false;
    }
  }

  static Future<void> updateEvent(EventModel event) async {
    await getEventsCollection().doc(event.id).update(event.toJson());
  }

  static Future<void> addEventToFavourite(String eventId) async {
    final userId = FirebaseAuth.instance.currentUser!.uid;
    final userDoc = getUsersCollection().doc(userId);

    try {
      // Check if user document exists
      final userSnapshot = await userDoc.get();

      if (!userSnapshot.exists) {
        // Create user document if it doesn't exist
        final currentUser = FirebaseAuth.instance.currentUser!;
        final newUser = UserModel(
          id: userId,
          name: currentUser.displayName ?? 'User',
          email: currentUser.email ?? '',
          imageUrl: currentUser.photoURL,
          favouriteEventsIds: [eventId], // Initialize with the first favorite
        );
        await userDoc.set(newUser);
      } else {
        // Update existing user document
        await userDoc.update({
          'favouriteEventsIds': FieldValue.arrayUnion([eventId]),
        });
      }
    } catch (e) {
      throw Exception('Failed to add event to favorites: $e');
    }
  }

  static Future<void> removeEventFromFavourite(String eventId) async {
    final userId = FirebaseAuth.instance.currentUser!.uid;
    final userDoc = getUsersCollection().doc(userId);

    try {
      // Check if user document exists
      final userSnapshot = await userDoc.get();

      if (userSnapshot.exists) {
        // Only update if document exists
        await userDoc.update({
          'favouriteEventsIds': FieldValue.arrayRemove([eventId]),
        });
      }
      // If document doesn't exist, no need to remove anything
    } catch (e) {
      throw Exception('Failed to remove event from favorites: $e');
    }
  }

  // Helper method to ensure user document exists
  static Future<void> ensureUserDocumentExists(UserModel user) async {
    final userDoc = getUsersCollection().doc(user.id);
    final userSnapshot = await userDoc.get();

    if (!userSnapshot.exists) {
      await userDoc.set(user);
    }
  }
}
