import 'package:planetic/core/services/location/location_service.dart';
import 'package:planetic/features/maps/domain/repositories/location_repository.dart';
import 'package:planetic/core/services/location/lat_lng.dart';

class LocationRepositoryImpl implements LocationRepository {
  @override
  Future<DeviceLocation?> getDeviceLocation() async {
    final res = await LocationService.fetchDeviceLocation();
    if (!res.isSuccess || res.latLng == null) return null;
    return DeviceLocation(res.latLng!.latitude, res.latLng!.longitude);
  }

  @override
  Future<String> reverseGeocode(double lat, double lng) {
    return LocationService.getAddressFromLatLng(LatLngDto(lat, lng));
  }
}
