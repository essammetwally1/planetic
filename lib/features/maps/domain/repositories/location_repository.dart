class DeviceLocation {
  final double latitude;
  final double longitude;
  const DeviceLocation(this.latitude, this.longitude);
}

abstract class LocationRepository {
  Future<DeviceLocation?> getDeviceLocation();
  Future<String> reverseGeocode(double lat, double lng);
}
