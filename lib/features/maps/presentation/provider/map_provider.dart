import 'package:flutter/foundation.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:intl/intl.dart';
import 'package:planetic/features/maps/domain/entities/map_pin.dart';

import 'package:planetic/features/maps/domain/repositories/location_repository.dart';
import 'package:planetic/features/maps/domain/usecases/get_event_pins.dart';
import 'package:planetic/features/maps/presentation/helpers/map_helpers.dart';
import 'package:planetic/features/maps/presentation/viewmodels/map_tab_vm.dart';

// Callback type when a map pin (marker) is tapped.
typedef PinTap = void Function(MapPin pin);

class MapProvider extends ChangeNotifier {
  final GetEventPins _getEventPins;
  final LocationRepository _locRepo;
  GoogleMapController? _map;

  MapTabState _state = MapTabState.initial();
  MapTabState get state => _state;

  MapProvider(this._getEventPins, this._locRepo);

  // External UI registers for pin taps (to show bottom sheet, etc.)
  PinTap? _onPinTap;
  void setOnPinTap(PinTap cb) => _onPinTap = cb;

  void attach(GoogleMapController controller) => _map = controller;

  Future<void> load() async {
    if (!_state.loading) {
      _state = _state.copyWith(refreshing: true);
      notifyListeners();
    }

    final pins = await _getEventPins(); // List<MapPin>
    final withLoc = pins.length; // repo already filtered to with-location
    final total = withLoc;

    final markers = pins.map((p) {
      return Marker(
        markerId: MarkerId(p.id),
        position: LatLng(p.latitude, p.longitude),
        icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed),
        infoWindow: InfoWindow(
          title: p.title,
          snippet:
              p.snippet ??
              '📅 ${DateFormat('MMM d').format(p.dateTime)} • ⏰ ${DateFormat('h:mm a').format(p.dateTime)}',
        ),
        onTap: () {
          // notify UI so it can open the details sheet
          _onPinTap?.call(p);
        },
      );
    }).toSet();

    _state = _state.copyWith(
      loading: false,
      refreshing: false,
      pins: pins,
      markers: markers,
      total: total,
      withLocation: withLoc,
      withoutLocation: total - withLoc,
    );
    notifyListeners();

    _fitToMarkers();
  }

  void _fitToMarkers() {
    if (_map == null || _state.pins.isEmpty) return;
    final points = _state.pins
        .map((p) => LatLng(p.latitude, p.longitude))
        .toList(growable: false);
    final b = boundsFor(points);
    Future.delayed(const Duration(milliseconds: 400), () {
      _map?.animateCamera(CameraUpdate.newLatLngBounds(b, 80));
    });
  }

  /// Center the map on a pin and return it (so UI can show details immediately).
  MapPin? moveToPin(String id) {
    final p = _state.pins.where((e) => e.id == id).cast<MapPin?>().firstOrNull;
    if (p == null) return null;
    _map?.animateCamera(
      CameraUpdate.newCameraPosition(
        CameraPosition(target: LatLng(p.latitude, p.longitude), zoom: 15),
      ),
    );
    return p;
  }
}
