// lib/core/services/location/location_service.dart
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:planetic/core/services/location/lat_lng.dart';

enum LocationState {
  success,
  servicesDisabled,
  permissionDenied,
  permissionDeniedForever,
  error,
}

class LocationResult {
  final LocationState state;
  final LatLngDto? latLng;
  final String message;
  const LocationResult({
    required this.state,
    required this.message,
    this.latLng,
  });
  bool get isSuccess => state == LocationState.success && latLng != null;
}

class LocationService {
  static Future<LocationResult> fetchDeviceLocation({
    LocationAccuracy accuracy = LocationAccuracy.best,
  }) async {
    try {
      final enabled = await Geolocator.isLocationServiceEnabled();
      if (!enabled) {
        return const LocationResult(
          state: LocationState.servicesDisabled,
          message: 'Location services disabled',
        );
      }

      LocationPermission p = await Geolocator.checkPermission();
      if (p == LocationPermission.denied) {
        p = await Geolocator.requestPermission();
        if (p == LocationPermission.denied) {
          return const LocationResult(
            state: LocationState.permissionDenied,
            message: 'Location permission denied',
          );
        }
      }
      if (p == LocationPermission.deniedForever) {
        return const LocationResult(
          state: LocationState.permissionDeniedForever,
          message: 'Location permission permanently denied',
        );
      }

      final pos = await Geolocator.getCurrentPosition(
        locationSettings: LocationSettings(accuracy: accuracy),
      );
      return LocationResult(
        state: LocationState.success,
        message: 'OK',
        latLng: LatLngDto(pos.latitude, pos.longitude),
      );
    } catch (e) {
      return LocationResult(
        state: LocationState.error,
        message: 'Error getting location: $e',
      );
    }
  }

  static Future<String> getAddressFromLatLng(LatLngDto latLng) async {
    try {
      final ps = await placemarkFromCoordinates(
        latLng.latitude,
        latLng.longitude,
      );
      if (ps.isEmpty) {
        return '${latLng.latitude.toStringAsFixed(4)}, ${latLng.longitude.toStringAsFixed(4)}';
      }
      final p = ps.first;
      final street = _nz(p.street);
      final city = _nz(p.locality);
      final area = _nz(p.administrativeArea);
      final country = _nz(p.country);

      if (street != null && city != null) return '$street, $city';
      if (city != null && area != null) return '$city, $area';
      if (area != null && country != null) return '$area, $country';
      if (city != null && country != null) return '$city, $country';
      return '${latLng.latitude.toStringAsFixed(4)}, ${latLng.longitude.toStringAsFixed(4)}';
    } catch (_) {
      return 'Unknown (${latLng.latitude.toStringAsFixed(4)}, ${latLng.longitude.toStringAsFixed(4)})';
    }
  }

  static String? _nz(String? s) =>
      (s != null && s.trim().isNotEmpty) ? s : null;
}
