class MapPin {
  final String id;
  final String title;
  final double latitude;
  final double longitude;
  final DateTime dateTime;
  final String categoryId; // e.g. matches your Event's category id
  final String? address;
  final String? snippet; // optional infoWindow text
  final String? categoryLabel; // readable name: e.g. "Sports"
  final String? description; // <--- added

  const MapPin({
    required this.id,
    required this.title,
    required this.latitude,
    required this.longitude,
    required this.dateTime,
    required this.categoryId,
    this.address,
    this.snippet,
    this.categoryLabel,
    this.description,
  });

  MapPin copyWith({
    String? address,
    String? snippet,
    String? categoryLabel,
    String? description,
  }) => MapPin(
    id: id,
    title: title,
    latitude: latitude,
    longitude: longitude,
    dateTime: dateTime,
    categoryId: categoryId,
    address: address ?? this.address,
    snippet: snippet ?? this.snippet,
    categoryLabel: categoryLabel ?? this.categoryLabel,
    description: description ?? this.description,
  );
}
