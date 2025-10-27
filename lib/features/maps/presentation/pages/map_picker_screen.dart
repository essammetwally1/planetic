import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:planetic/app/app_theme.dart';
import 'package:planetic/features/maps/domain/repositories/location_repository.dart';
import 'package:planetic/shared/providers/setting_provider.dart';
import 'package:provider/provider.dart';

class MapPickerScreen extends StatefulWidget {
  final LatLng? initial;
  final bool isSelected;
  final LocationRepository locationRepo;
  const MapPickerScreen({
    super.key,
    required this.initial,
    required this.isSelected,
    required this.locationRepo,
  });

  static Future<LatLng?> open(
    BuildContext ctx, {
    LatLng? initial,
    required bool isSelected,
    required LocationRepository locationRepo,
  }) {
    return Navigator.push<LatLng>(
      ctx,
      MaterialPageRoute(
        builder: (_) => MapPickerScreen(
          initial: initial,
          isSelected: isSelected,
          locationRepo: locationRepo,
        ),
      ),
    );
  }

  @override
  State<MapPickerScreen> createState() => _MapPickerScreenState();
}

class _MapPickerScreenState extends State<MapPickerScreen> {
  LatLng? _picked;
  LatLng? _current;
  GoogleMapController? _controller;

  bool _isLoadingLocation = true;
  late LatLng _cameraStart;

  String _bottomAddress = '';
  String? _pickedInfoAddress;

  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    _cameraStart = widget.initial ?? const LatLng(30.0444, 31.2357);
    _primeBottomAddress(_cameraStart);
    _initCurrent();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _controller?.dispose();
    super.dispose();
  }

  Future<void> _initCurrent() async {
    try {
      if (!widget.isSelected) {
        final d = await widget.locationRepo.getDeviceLocation();
        if (!mounted) return;
        setState(() {
          _current = d == null ? null : LatLng(d.latitude, d.longitude);
          if (widget.initial != null) _picked = widget.initial;
          _isLoadingLocation = false;
        });
      } else {
        setState(() {
          _current = widget.initial;
          _isLoadingLocation = false;
        });
      }
      // center if controller already created
      final target = widget.initial ?? _current;
      if (target != null && _controller != null) {
        _controller!.animateCamera(
          CameraUpdate.newCameraPosition(
            CameraPosition(target: target, zoom: 15, bearing: 0, tilt: 45),
          ),
        );
      }
    } catch (_) {
      setState(() => _isLoadingLocation = false);
      if (widget.initial != null) setState(() => _picked = widget.initial);
    }
  }

  void _debounceOnce(VoidCallback fn) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 250), fn);
  }

  Future<void> _primeBottomAddress(LatLng p) async {
    final text = await widget.locationRepo.reverseGeocode(
      p.latitude,
      p.longitude,
    );
    if (!mounted) return;
    setState(() => _bottomAddress = text);
  }

  @override
  Widget build(BuildContext context) {
    final bool isDark = Provider.of<SettingsProvider>(context).isDark;

    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: Stack(
        children: [
          if (_isLoadingLocation)
            Center(
              child: _LoadingCard(isDark: isDark, textTheme: textTheme),
            )
          else
            GoogleMap(
              initialCameraPosition: CameraPosition(
                target: _cameraStart,
                zoom: 10,
              ),
              onMapCreated: (c) {
                _controller = c;
                final target = widget.initial ?? _current;
                if (target != null) {
                  Future.delayed(const Duration(milliseconds: 300), () {
                    _controller?.animateCamera(
                      CameraUpdate.newCameraPosition(
                        CameraPosition(
                          target: target,
                          zoom: 15,
                          bearing: 0,
                          tilt: 45,
                        ),
                      ),
                    );
                  });
                }
              },
              onTap: (pos) async {
                setState(() {
                  _picked = pos;
                  _pickedInfoAddress = 'Resolving address…';
                });
                _debounceOnce(() async {
                  final addr = await widget.locationRepo.reverseGeocode(
                    pos.latitude,
                    pos.longitude,
                  );
                  if (!mounted) return;
                  setState(() {
                    _bottomAddress = addr;
                    _pickedInfoAddress = addr;
                  });
                  _controller?.showMarkerInfoWindow(const MarkerId('picked'));
                });
              },
              markers: _markers(),
              myLocationEnabled: false,
              myLocationButtonEnabled: false,
              zoomControlsEnabled: false,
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

          // Top bar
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
                    color: AppTheme.black.withValues(alpha: .15),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Row(
                children: [
                  _iconBtn(
                    onPressed: () =>
                        Navigator.pop(context, _picked ?? widget.initial),
                    icon: Icons.arrow_back_ios_new,
                  ),
                  const SizedBox(width: 12),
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
                  if (!_isLoadingLocation && _current != null)
                    _iconBtn(
                      onPressed: () => _controller?.animateCamera(
                        CameraUpdate.newCameraPosition(
                          CameraPosition(target: _current!, zoom: 15, tilt: 45),
                        ),
                      ),
                      icon: Icons.my_location,
                    ),
                  const SizedBox(width: 5),
                  if (!_isLoadingLocation &&
                      widget.initial != null &&
                      _current != null &&
                      (widget.initial!.latitude != _current!.latitude ||
                          widget.initial!.longitude != _current!.longitude))
                    _iconBtn(
                      onPressed: () => _controller?.animateCamera(
                        CameraUpdate.newCameraPosition(
                          CameraPosition(
                            target: widget.initial!,
                            zoom: 15,
                            tilt: 45,
                          ),
                        ),
                      ),
                      icon: Icons.place,
                    ),
                ],
              ),
            ),
          ),

          // Zoom controls
          if (!_isLoadingLocation)
            Positioned(
              top: MediaQuery.sizeOf(context).height * .15,
              right: 16,
              child: Column(
                children: [
                  _squareIcon(
                    onTap: () =>
                        _controller?.animateCamera(CameraUpdate.zoomIn()),
                    icon: Icons.add,
                    isDark: isDark,
                    top: true,
                  ),
                  Container(
                    height: 1,
                    width: 48,
                    color: AppTheme.primary.withValues(alpha: .5),
                  ),
                  _squareIcon(
                    onTap: () =>
                        _controller?.animateCamera(CameraUpdate.zoomOut()),
                    icon: Icons.remove,
                    isDark: isDark,
                    top: false,
                  ),
                ],
              ),
            ),

          // Bottom card
          if ((_picked != null || widget.initial != null) &&
              !_isLoadingLocation)
            Positioned(
              left: 16,
              right: 16,
              bottom: 24,
              child: _BottomCard(
                isDark: isDark,
                address: _bottomAddress,
                onConfirm: () =>
                    Navigator.pop(context, _picked ?? widget.initial),
              ),
            ),
        ],
      ),
    );
  }

  Widget _iconBtn({required VoidCallback onPressed, required IconData icon}) {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.primary.withValues(alpha: .1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: IconButton(
        onPressed: onPressed,
        icon: Icon(icon, color: AppTheme.primary, size: 20),
        padding: const EdgeInsets.all(8),
        constraints: const BoxConstraints(),
      ),
    );
  }

  Widget _squareIcon({
    required VoidCallback onTap,
    required IconData icon,
    required bool isDark,
    required bool top,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppTheme.backgroundDark : AppTheme.backgroundWhite,
        borderRadius: top
            ? const BorderRadius.only(
                topLeft: Radius.circular(12),
                topRight: Radius.circular(12),
              )
            : const BorderRadius.only(
                bottomLeft: Radius.circular(12),
                bottomRight: Radius.circular(12),
              ),
        boxShadow: [
          BoxShadow(
            color: AppTheme.black.withValues(alpha: .1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: IconButton(
        onPressed: onTap,
        icon: Icon(icon, color: AppTheme.primary),
      ),
    );
  }

  Set<Marker> _markers() {
    final set = <Marker>{};
    if (_picked != null) {
      set.add(
        Marker(
          markerId: const MarkerId('picked'),
          position: _picked!,
          icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed),
          infoWindow: InfoWindow(
            title: 'Selected Location',
            snippet: _pickedInfoAddress,
          ),
          anchor: const Offset(.5, .5),
        ),
      );
    } else if (widget.initial != null) {
      set.add(
        Marker(
          markerId: const MarkerId('initial'),
          position: widget.initial!,
          icon: BitmapDescriptor.defaultMarkerWithHue(
            BitmapDescriptor.hueOrange,
          ),
          infoWindow: const InfoWindow(title: 'Current Location'),
          anchor: const Offset(.5, .5),
        ),
      );
    }
    if (_current != null) {
      set.add(
        Marker(
          markerId: const MarkerId('current'),
          position: _current!,
          icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueBlue),
          infoWindow: const InfoWindow(title: 'Your Device Location'),
          anchor: const Offset(.5, .5),
        ),
      );
    }
    return set;
  }
}

class _LoadingCard extends StatelessWidget {
  final bool isDark;
  final TextTheme textTheme;
  const _LoadingCard({required this.isDark, required this.textTheme});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: isDark ? AppTheme.backgroundDark : AppTheme.backgroundWhite,
      child: Center(
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: isDark ? AppTheme.backgroundDark : AppTheme.backgroundWhite,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: isDark ? Colors.white24 : Colors.black12,
                blurRadius: 15,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const CircularProgressIndicator(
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
                style: textTheme.titleSmall,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BottomCard extends StatelessWidget {
  final bool isDark;
  final String address;
  final VoidCallback onConfirm;
  const _BottomCard({
    required this.isDark,
    required this.address,
    required this.onConfirm,
  });

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return AnimatedSlide(
      duration: const Duration(milliseconds: 400),
      curve: Curves.easeOutBack,
      offset: Offset.zero,
      child: AnimatedOpacity(
        duration: const Duration(milliseconds: 300),
        opacity: 1.0,
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: isDark ? AppTheme.backgroundDark : AppTheme.backgroundWhite,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: AppTheme.primary.withValues(alpha: .3),
              width: 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: AppTheme.black.withValues(alpha: .15),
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
                      color: AppTheme.primary.withValues(alpha: .1),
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
                    style: t.titleMedium?.copyWith(color: AppTheme.primary),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                address,
                style: t.titleMedium?.copyWith(color: AppTheme.primary),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: Material(
                  color: isDark
                      ? AppTheme.primary.withValues(alpha: .5)
                      : AppTheme.primary,
                  borderRadius: BorderRadius.circular(14),
                  child: InkWell(
                    onTap: onConfirm,
                    borderRadius: BorderRadius.circular(14),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: 16,
                        horizontal: 24,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'Confirm Location',
                            style: t.titleMedium?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(width: 8),
                          const Icon(
                            Icons.check_circle,
                            color: Colors.white,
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
    );
  }
}
