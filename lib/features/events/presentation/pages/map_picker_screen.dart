// lib/screens/map_picker_screen.dart
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:planetic/app/app_theme.dart';
import 'package:planetic/core/services/location/lat_lng.dart';
import 'package:planetic/core/services/location/location_service.dart';
import 'package:planetic/shared/providers/setting_provider.dart';
import 'package:provider/provider.dart';

class MapPickerScreen extends StatefulWidget {
  final LatLng? initial;
  final bool isSelected;
  const MapPickerScreen({
    super.key,
    required this.initial,
    required this.isSelected,
  });

  @override
  State<MapPickerScreen> createState() => _MapPickerScreenState();
}

class _MapPickerScreenState extends State<MapPickerScreen> {
  LatLng? _picked; // user-picked point
  LatLng? _current; // device location
  GoogleMapController? _controller;

  bool _isLoadingLocation = true;

  late LatLng initialPosition;
  String realAdd = ''; // bottom card address (initialized -> no late error)
  String? _pickedAddress; // address for picked marker's InfoWindow

  Timer? _addrDebounce;
  void _debounceAddress(void Function() fn) {
    _addrDebounce?.cancel();
    _addrDebounce = Timer(const Duration(milliseconds: 250), fn);
  }

  @override
  void initState() {
    super.initState();

    // Don't read _current here (it's null at this moment).
    // Use initial if provided, else Cairo fallback.
    initialPosition = widget.initial ?? const LatLng(30.0444, 31.2357);

    // Preload a readable address for the initial camera target (bottom card).
    _refreshAddress(initialPosition);

    // Fetch device location & finish map setup.
    _initCurrentLocation();
  }

  @override
  void dispose() {
    _addrDebounce?.cancel();
    _controller?.dispose();
    super.dispose();
  }

  Future<void> _initCurrentLocation() async {
    try {
      if (!widget.isSelected) {
        final res = await LocationService.fetchDeviceLocation();
        if (!mounted) return;

        LatLng? device;
        if (res.isSuccess && res.latLng != null) {
          device = LatLng(res.latLng!.latitude, res.latLng!.longitude);
        }

        setState(() {
          _current = device;
          if (widget.initial != null) {
            _picked = widget.initial;
          }
          _isLoadingLocation = false;
        });

        // Center after map is created
        if (_controller != null) {
          final target = widget.initial ?? _current;
          if (target != null) {
            _controller!.animateCamera(
              CameraUpdate.newCameraPosition(
                CameraPosition(target: target, zoom: 15, bearing: 0, tilt: 45),
              ),
            );
          }
        }
      } else {
        // isSelected == true: treat provided initial as current
        setState(() {
          _current = widget.initial;
          _isLoadingLocation = false;
        });
      }
    } catch (e) {
      // Keep UI identical while avoiding crash.
      // ignore: avoid_print
      print("Error getting current location: $e");
      setState(() => _isLoadingLocation = false);

      if (widget.initial != null) {
        setState(() => _picked = widget.initial);
      }
    }
  }

  Future<void> _refreshAddress(LatLng p) async {
    final addr = await LocationService.getAddressFromLatLng(
      LatLngDto(p.latitude, p.longitude),
    );
    if (!mounted) return;
    setState(() => realAdd = addr);
  }

  String _fmt(LatLng p) =>
      '${p.latitude.toStringAsFixed(3)} ${p.longitude.toStringAsFixed(3)}';

  bool _sameByValue(LatLng a, LatLng b, {double eps = 1e-7}) {
    return (a.latitude - b.latitude).abs() < eps &&
        (a.longitude - b.longitude).abs() < eps;
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final bool isDark = Provider.of<SettingsProvider>(context).isDark;

    return Scaffold(
      body: Stack(
        children: [
          // Loading card (unchanged visuals)
          if (_isLoadingLocation)
            Container(
              color: isDark
                  ? AppTheme.backgroundDark
                  : AppTheme.backgroundWhite,
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: isDark
                            ? AppTheme.backgroundDark
                            : AppTheme.backgroundWhite,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: isDark
                                ? AppTheme.backgroundWhite.withValues(alpha: .2)
                                : AppTheme.black.withValues(alpha: 0.1),
                            blurRadius: 15,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          CircularProgressIndicator(
                            color: AppTheme.primary,
                            strokeWidth: 3,
                          ),
                          const SizedBox(height: 20),
                          Text(
                            'Loading Map...',
                            style: textTheme.titleLarge?.copyWith(
                              color: AppTheme.primary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Opening at your selected location',
                            style: textTheme.titleSmall!.copyWith(
                              color: isDark
                                  ? null
                                  : AppTheme.black.withValues(alpha: 0.6),
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            )
          else
            GoogleMap(
              initialCameraPosition: CameraPosition(
                target: initialPosition,
                zoom: 10,
              ),
              onMapCreated: (controller) {
                _controller = controller;

                if (widget.initial != null) {
                  controller.animateCamera(
                    CameraUpdate.newCameraPosition(
                      CameraPosition(
                        target: widget.initial!,
                        zoom: 15,
                        bearing: 0,
                        tilt: 45,
                      ),
                    ),
                  );
                } else if (_current != null) {
                  Future.delayed(const Duration(milliseconds: 500), () {
                    controller.animateCamera(
                      CameraUpdate.newCameraPosition(
                        CameraPosition(
                          target: _current!,
                          zoom: 15,
                          bearing: 0,
                          tilt: 45,
                        ),
                      ),
                    );
                  });
                }
              },

              // IMPORTANT: async to fetch address and show InfoWindow
              onTap: (pos) async {
                // Set immediate state so marker appears and user gets feedback
                setState(() {
                  _picked = pos;
                  _pickedAddress = 'Resolving address…';
                });

                // Bottom card address (debounced to avoid spamming if user taps around)
                _debounceAddress(() => _refreshAddress(pos));

                // Resolve address for the marker's info window
                final addr = await LocationService.getAddressFromLatLng(
                  LatLngDto(pos.latitude, pos.longitude),
                );
                if (!mounted) return;

                setState(() => _pickedAddress = addr);

                // Pop open the info window for the picked marker
                _controller?.showMarkerInfoWindow(const MarkerId('picked'));
              },

              markers: _buildMarkers(),
              myLocationEnabled: false,
              myLocationButtonEnabled: false, // custom button below
              zoomControlsEnabled: false, // custom zoom below
              mapToolbarEnabled: false,
              compassEnabled: true,
              rotateGesturesEnabled: true,
              tiltGesturesEnabled: true,
              buildingsEnabled: true,
              indoorViewEnabled: true,
              trafficEnabled: false,
              mapType: MapType.normal,
              padding: EdgeInsets.only(
                top: MediaQuery.of(context).padding.top + 80,
                bottom: (_picked != null || widget.initial != null) ? 140 : 80,
              ),
            ),

          // Top bar (unchanged visuals)
          SafeArea(
            child: Container(
              margin: const EdgeInsets.all(16),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: isDark
                    ? AppTheme.backgroundDark
                    : AppTheme.backgroundWhite,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: AppTheme.black.withValues(alpha: 0.15),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Row(
                children: [
                  // Back Button
                  Container(
                    decoration: BoxDecoration(
                      color: AppTheme.primary.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: IconButton(
                      onPressed: () =>
                          Navigator.pop(context, _picked ?? widget.initial),
                      icon: const Icon(
                        Icons.arrow_back_ios_new,
                        color: AppTheme.primary,
                        size: 20,
                      ),
                      padding: const EdgeInsets.all(8),
                      constraints: const BoxConstraints(),
                    ),
                  ),

                  const SizedBox(width: 12),

                  // Title
                  Expanded(
                    child: Text(
                      'Select Event Location',
                      style: textTheme.titleMedium?.copyWith(
                        fontSize: 18,
                        color: AppTheme.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),

                  // Current Location Button
                  if (!_isLoadingLocation && _current != null)
                    Container(
                      decoration: BoxDecoration(
                        color: AppTheme.primary.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: IconButton(
                        onPressed: () {
                          _controller?.animateCamera(
                            CameraUpdate.newCameraPosition(
                              CameraPosition(
                                target: _current!,
                                zoom: 15,
                                tilt: 45,
                              ),
                            ),
                          );
                        },
                        icon: const Icon(
                          Icons.my_location,
                          color: AppTheme.primary,
                          size: 20,
                        ),
                        padding: const EdgeInsets.all(8),
                        constraints: const BoxConstraints(),
                      ),
                    ),
                  const SizedBox(width: 5),

                  // Center on Initial Location Button (if different from current)
                  if (!_isLoadingLocation &&
                      widget.initial != null &&
                      _current != null &&
                      !_sameByValue(widget.initial!, _current!))
                    Container(
                      decoration: BoxDecoration(
                        color: AppTheme.primary.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: IconButton(
                        onPressed: () {
                          _controller?.animateCamera(
                            CameraUpdate.newCameraPosition(
                              CameraPosition(
                                target: widget.initial!,
                                zoom: 15,
                                tilt: 45,
                              ),
                            ),
                          );
                        },
                        icon: const Icon(
                          Icons.place,
                          color: AppTheme.primary,
                          size: 20,
                        ),
                        padding: const EdgeInsets.all(8),
                        constraints: const BoxConstraints(),
                      ),
                    ),
                ],
              ),
            ),
          ),

          // Custom Zoom Controls (unchanged visuals)
          if (!_isLoadingLocation)
            Positioned(
              top: MediaQuery.sizeOf(context).height * .15,
              right: 16,
              child: Column(
                children: [
                  Container(
                    decoration: BoxDecoration(
                      color: isDark
                          ? AppTheme.backgroundDark
                          : AppTheme.backgroundWhite,
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(12),
                        topRight: Radius.circular(12),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: AppTheme.black.withValues(alpha: 0.1),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: IconButton(
                      onPressed: () =>
                          _controller?.animateCamera(CameraUpdate.zoomIn()),
                      icon: const Icon(Icons.add, color: AppTheme.primary),
                    ),
                  ),
                  Container(
                    height: 1,
                    width: 48,
                    color: AppTheme.primary.withValues(alpha: 0.5),
                  ),
                  Container(
                    decoration: BoxDecoration(
                      color: isDark
                          ? AppTheme.backgroundDark
                          : AppTheme.backgroundWhite,
                      borderRadius: const BorderRadius.only(
                        bottomLeft: Radius.circular(12),
                        bottomRight: Radius.circular(12),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: AppTheme.black.withValues(alpha: 0.1),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: IconButton(
                      onPressed: () =>
                          _controller?.animateCamera(CameraUpdate.zoomOut()),
                      icon: const Icon(Icons.remove, color: AppTheme.primary),
                    ),
                  ),
                ],
              ),
            ),

          // Bottom Selection Card (unchanged visuals; realAdd stays fresh)
          if ((_picked != null || widget.initial != null) &&
              !_isLoadingLocation)
            Positioned(
              left: 16,
              right: 16,
              bottom: 24,
              child: AnimatedSlide(
                duration: const Duration(milliseconds: 400),
                curve: Curves.easeOutBack,
                offset: (_picked != null || widget.initial != null)
                    ? Offset.zero
                    : const Offset(0, 2),
                child: AnimatedOpacity(
                  duration: const Duration(milliseconds: 300),
                  opacity: (_picked != null || widget.initial != null)
                      ? 1.0
                      : 0.0,
                  child: Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: isDark
                          ? AppTheme.backgroundDark
                          : AppTheme.backgroundWhite,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: AppTheme.primary.withValues(alpha: 0.3),
                        width: 1.5,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: AppTheme.black.withValues(alpha: 0.15),
                          blurRadius: 25,
                          offset: const Offset(0, 10),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(6),
                              decoration: BoxDecoration(
                                color: AppTheme.primary.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Icon(
                                Icons.place,
                                color: AppTheme.primary,
                                size: 20,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Text(
                              'Selected Location',
                              style: textTheme.titleMedium?.copyWith(
                                color: AppTheme.primary,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),

                        // Address shown in bottom card (kept in sync)
                        Text(
                          realAdd,
                          style: textTheme.titleMedium?.copyWith(
                            color: AppTheme.primary,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 8),

                        // Done Button
                        SizedBox(
                          width: double.infinity,
                          child: Material(
                            color: AppTheme.primary,
                            borderRadius: BorderRadius.circular(14),
                            child: InkWell(
                              onTap: () => Navigator.pop(
                                context,
                                _picked ?? widget.initial,
                              ),
                              borderRadius: BorderRadius.circular(14),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 16,
                                  horizontal: 24,
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      'Confirm Location',
                                      style: textTheme.titleMedium?.copyWith(
                                        color: isDark
                                            ? AppTheme.backgroundDark
                                            : AppTheme.backgroundWhite,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Icon(
                                      Icons.check_circle,
                                      color: isDark
                                          ? AppTheme.backgroundDark
                                          : AppTheme.backgroundWhite,
                                      size: 20,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Set<Marker> _buildMarkers() {
    final markers = <Marker>{};

    // Picked marker (red) with live address in InfoWindow
    if (_picked != null) {
      markers.add(
        Marker(
          markerId: const MarkerId('picked'),
          position: _picked!,
          icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed),
          infoWindow: InfoWindow(
            title: 'Selected Location',
            snippet: (_pickedAddress == null || _pickedAddress!.isEmpty)
                ? _fmt(_picked!)
                : _pickedAddress!,
          ),
          anchor: const Offset(0.5, 0.5),
        ),
      );
    }
    // Initial marker (orange) if no new selection
    else if (widget.initial != null) {
      markers.add(
        Marker(
          markerId: const MarkerId('initial'),
          position: widget.initial!,
          icon: BitmapDescriptor.defaultMarkerWithHue(
            BitmapDescriptor.hueOrange,
          ),
          infoWindow: const InfoWindow(title: 'Current Location'),
          anchor: const Offset(0.5, 0.5),
        ),
      );
    }

    // Device location marker (blue)
    if (_current != null) {
      markers.add(
        Marker(
          markerId: const MarkerId('current'),
          position: _current!,
          icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueBlue),
          infoWindow: const InfoWindow(title: 'Your Device Location'),
          anchor: const Offset(0.5, 0.5),
        ),
      );
    }

    return markers;
  }
}
