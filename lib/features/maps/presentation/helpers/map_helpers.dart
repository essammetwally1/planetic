import 'package:google_maps_flutter/google_maps_flutter.dart';

LatLngBounds boundsFor(List<LatLng> points) {
  if (points.isEmpty) {
    return LatLngBounds(
      southwest: LatLng(29.0, 30.0),
      northeast: LatLng(31.0, 32.0),
    );
  }
  double minLat = 90, maxLat = -90, minLng = 180, maxLng = -180;
  for (final p in points) {
    if (p.latitude < minLat) minLat = p.latitude;
    if (p.latitude > maxLat) maxLat = p.latitude;
    if (p.longitude < minLng) minLng = p.longitude;
    if (p.longitude > maxLng) maxLng = p.longitude;
  }
  final latPad = (maxLat - minLat) * 0.1;
  final lngPad = (maxLng - minLng) * 0.1;
  return LatLngBounds(
    southwest: LatLng(minLat - latPad, minLng - lngPad),
    northeast: LatLng(maxLat + latPad, maxLng + lngPad),
  );
}
