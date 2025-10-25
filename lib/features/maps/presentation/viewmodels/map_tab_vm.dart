import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:planetic/features/maps/domain/entities/map_pin.dart';

class MapTabState {
  final bool loading;
  final bool refreshing;
  final List<MapPin> pins;
  final Set<Marker> markers;
  final int total;
  final int withLocation;
  final int withoutLocation;

  const MapTabState({
    required this.loading,
    required this.refreshing,
    required this.pins,
    required this.markers,
    required this.total,
    required this.withLocation,
    required this.withoutLocation,
  });

  MapTabState copyWith({
    bool? loading,
    bool? refreshing,
    List<MapPin>? pins,
    Set<Marker>? markers,
    int? total,
    int? withLocation,
    int? withoutLocation,
  }) {
    return MapTabState(
      loading: loading ?? this.loading,
      refreshing: refreshing ?? this.refreshing,
      pins: pins ?? this.pins,
      markers: markers ?? this.markers,
      total: total ?? this.total,
      withLocation: withLocation ?? this.withLocation,
      withoutLocation: withoutLocation ?? this.withoutLocation,
    );
  }

  static MapTabState initial() => const MapTabState(
    loading: true,
    refreshing: false,
    pins: [],
    markers: {},
    total: 0,
    withLocation: 0,
    withoutLocation: 0,
  );
}
