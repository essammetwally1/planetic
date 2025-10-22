import 'package:cloud_firestore/cloud_firestore.dart';

// keep your existing path; change if your dto lives elsewhere
import 'package:planetic/core/services/location/lat_lng.dart';
import 'package:planetic/features/events/domain/entities/event.dart';

class EventModel {
  final String id;
  final String userId;
  final String title;
  final String description;
  final String categoryId;
  final DateTime dateTime;
  final LatLngDto? location;
  final String? address;

  const EventModel({
    required this.id,
    required this.userId,
    required this.title,
    required this.description,
    required this.categoryId,
    required this.dateTime,
    this.location,
    this.address,
  });

  // ---------- JSON ----------
  Map<String, dynamic> toJson() => {
    'id': id,
    'userId': userId,
    'title': title,
    'description': description,
    'categoryId': categoryId, // canonical key
    'timestamp': Timestamp.fromDate(dateTime),
    'location': location?.toJson(),
    'address': address,
  };

  factory EventModel.fromFirestore(Map<String, dynamic> json) {
    // Accept both "categoryId" and legacy "categoryid"
    final String cat =
        (json['categoryId'] ?? json['categoryid'] ?? '') as String;

    // Safe location decode
    final locRaw = json['location'];
    LatLngDto? loc;
    if (locRaw is Map<String, dynamic>) {
      final latRaw = locRaw['latitude'];
      final lngRaw = locRaw['longitude'];
      if (latRaw is num && lngRaw is num) {
        loc = LatLngDto(latRaw.toDouble(), lngRaw.toDouble());
      }
    }

    return EventModel(
      id: (json['id'] ?? '') as String,
      userId: (json['userId'] ?? '') as String,
      title: (json['title'] ?? '') as String,
      description: (json['description'] ?? '') as String,
      categoryId: cat,
      dateTime: (json['timestamp'] as Timestamp).toDate(),
      location: loc,
      address: json['address'] as String?,
    );
  }

  // ---------- Domain mapping ----------
  factory EventModel.fromEntity(Event e) => EventModel(
    id: e.id,
    userId: e.userId,
    title: e.title,
    description: e.description,
    categoryId: e.categoryId,
    dateTime: e.dateTime,
    location: e.location,
    address: e.address,
  );

  Event toEntity() => Event(
    id: id,
    userId: userId,
    title: title,
    description: description,
    categoryId: categoryId,
    dateTime: dateTime,
    location: location,
    address: address,
  );

  // ---------- CopyWith (uses LatLngDto, not latitude/longitude) ----------
  EventModel copyWith({
    String? id,
    String? userId,
    String? title,
    String? description,
    String? categoryId,
    DateTime? dateTime,
    LatLngDto? location,
    String? address,
  }) {
    return EventModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      title: title ?? this.title,
      description: description ?? this.description,
      categoryId: categoryId ?? this.categoryId,
      dateTime: dateTime ?? this.dateTime,
      location: location ?? this.location,
      address: address ?? this.address,
    );
  }
}
