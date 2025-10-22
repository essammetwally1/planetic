// features/events/data/models/event_model.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class EventModel {
  String id;
  String userId;
  String title;
  String description;
  String categoryId;
  DateTime dateTime;
  LatLng? location;
  String? address;

  EventModel({
    this.id = '',
    required this.userId,
    required this.title,
    required this.description,
    required this.categoryId,
    required this.dateTime,
    this.location,
    this.address,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'userId': userId,
    'title': title,
    'description': description,
    'categoryid': categoryId, // <-- consistent key
    'timestamp': Timestamp.fromDate(dateTime), // <-- server ordering field
    'location': location == null
        ? null
        : {'latitude': location!.latitude, 'longitude': location!.longitude},
    'address': address,
  };

  factory EventModel.fromFirestore(Map<String, dynamic> json) {
    final loc = json['location'];
    return EventModel(
      id: (json['id'] ?? '') as String,
      userId: (json['userId'] ?? '') as String,
      title: (json['title'] ?? '') as String,
      description: (json['description'] ?? '') as String,
      categoryId: (json['categoryid'] ?? '') as String, // <-- same key
      dateTime: (json['timestamp'] as Timestamp).toDate(),
      location: loc == null
          ? null
          : LatLng(
              (loc['latitude'] as num).toDouble(), // <-- safe cast
              (loc['longitude'] as num).toDouble(),
            ),
      address: json['address'] as String?,
    );
  }
}
