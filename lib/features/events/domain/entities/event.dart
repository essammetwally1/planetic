import 'package:planetic/core/services/location/lat_lng.dart';

class Event {
  final String id;
  final String userId;
  final String title;
  final String description;
  final String categoryId;
  final DateTime dateTime;
  final LatLngDto? location;
  final String? address;

  const Event({
    required this.id,
    required this.userId,
    required this.title,
    required this.description,
    required this.categoryId,
    required this.dateTime,
    this.location,
    this.address,
  });

  Event copyWith({
    String? id,
    String? userId,
    String? title,
    String? description,
    String? categoryId,
    DateTime? dateTime,
    LatLngDto? location,
    String? address,
  }) {
    return Event(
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
