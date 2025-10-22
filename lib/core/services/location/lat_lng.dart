// // lib/core/location/models/lat_lng.dart
// class LatLngDto {
//   final double latitude;
//   final double longitude;

//   const LatLngDto(this.latitude, this.longitude);

//   Map<String, dynamic> toJson() => {
//     'latitude': latitude,
//     'longitude': longitude,
//   };

//   factory LatLngDto.fromJson(Map<String, dynamic> j) => LatLngDto(
//     (j['latitude'] as num).toDouble(),
//     (j['longitude'] as num).toDouble(),
//   );

//   @override
//   String toString() =>
//       '(${latitude.toStringAsFixed(6)}, ${longitude.toStringAsFixed(6)})';
// }
