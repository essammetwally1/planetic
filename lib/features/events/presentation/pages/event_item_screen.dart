import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:intl/intl.dart';
import 'package:planetic/app/app_theme.dart';
import 'package:planetic/core/utils/utils.dart';
import 'package:planetic/features/events/domain/entities/event.dart';
import 'package:planetic/features/events/presentation/adapters/category_ui.dart';
import 'package:planetic/features/events/presentation/pages/update_event_screen.dart';
import 'package:planetic/features/events/presentation/provider/event_provider.dart';
import 'package:planetic/shared/models/category_model.dart';
import 'package:planetic/shared/providers/setting_provider.dart';
import 'package:provider/provider.dart';

class EventItemScreen extends StatefulWidget {
  static const String routeName = '/eventitemscreen';
  final Event event;
  const EventItemScreen({super.key, required this.event});

  @override
  State<EventItemScreen> createState() => _EventItemScreenState();
}

class _EventItemScreenState extends State<EventItemScreen> {
  bool _showMapPreview = false;
  GoogleMapController? _mapController;
  bool _isMapReady = false;

  @override
  void dispose() {
    _mapController?.dispose();
    super.dispose();
  }

  void _smoothMoveToLocation({
    required LatLng target,
    double zoom = 15.0,
    double bearing = 0.0,
    double tilt = 0.0,
  }) {
    if (_mapController != null && _isMapReady) {
      _mapController!.animateCamera(
        CameraUpdate.newCameraPosition(
          CameraPosition(
            target: target,
            zoom: zoom,
            bearing: bearing,
            tilt: tilt,
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;
    final bool isDark = Provider.of<SettingsProvider>(context).isDark;
    final category = CategoryModel.list[int.parse(widget.event.categoryId) - 1];
    final img = CategoryUI.imageNameFor(category);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Event Details'),
        actions: FirebaseAuth.instance.currentUser?.uid == widget.event.userId
            ? [
                IconButton(
                  icon: const Icon(Icons.edit),
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => UpdateEventScreen(event: widget.event),
                    ),
                  ),
                ),
                IconButton(
                  icon: Icon(Icons.delete, color: AppTheme.red),
                  onPressed: () {
                    _deleteEvent(textTheme);
                  },
                ),
              ]
            : [],
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Image.asset(
                'assets/categoreis/$img.png',
                height: MediaQuery.sizeOf(context).height * .25,
                width: double.infinity,
                fit: BoxFit.fill,
              ),
            ),

            const SizedBox(height: 8),
            Text(
              'Title :',
              style: textTheme.headlineSmall!.copyWith(
                color: isDark ? AppTheme.backgroundWhite : AppTheme.black,
              ),
            ),
            SizedBox(height: 5),
            Text(
              textAlign: TextAlign.center,
              widget.event.title,
              style: textTheme.titleLarge!.copyWith(
                color: isDark ? AppTheme.backgroundWhite : AppTheme.black,
              ),
            ),
            SizedBox(height: 8),
            widget.event.description != ''
                ? Text(
                    'Description :',
                    style: textTheme.headlineSmall!.copyWith(
                      color: isDark ? AppTheme.backgroundWhite : AppTheme.black,
                    ),
                  )
                : SizedBox(),
            widget.event.description != ''
                ? Text(
                    textAlign: TextAlign.center,
                    widget.event.description,
                    style: textTheme.titleLarge!.copyWith(
                      color: isDark ? AppTheme.backgroundWhite : AppTheme.black,
                    ),
                  )
                : SizedBox(),
            SizedBox(height: 8),

            const SizedBox(height: 8),
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppTheme.primary, width: 1),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(20),
                    margin: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      color: AppTheme.primary,
                    ),
                    child: SvgPicture.asset(
                      'assets/icons/date.svg',
                      width: 20,
                      height: 20,
                      colorFilter: const ColorFilter.mode(
                        Colors.white,
                        BlendMode.srcIn,
                      ),
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        DateFormat(
                          'd, MMM, yyyy',
                        ).format(widget.event.dateTime),
                        style: textTheme.titleMedium,
                      ),
                      Text(
                        DateFormat('h:mm a').format(widget.event.dateTime),
                        style: textTheme.titleMedium,
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            if (widget.event.location != null) ...[
              InkWell(
                onTap: () {
                  setState(() {
                    _showMapPreview = !_showMapPreview;
                    if (_showMapPreview) {
                      _isMapReady = false;
                    }
                  });
                },
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppTheme.primary, width: 1),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(20),
                        margin: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          color: AppTheme.primary,
                        ),
                        child: SvgPicture.asset(
                          'assets/icons/pickLocation.svg',
                          width: 20,
                          height: 20,
                          colorFilter: const ColorFilter.mode(
                            Colors.white,
                            BlendMode.srcIn,
                          ),
                        ),
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Event Location',
                              style: textTheme.titleMedium!.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              widget.event.address ??
                                  'Lat: ${widget.event.location!.latitude.toStringAsFixed(6)}, '
                                      'Lng: ${widget.event.location!.longitude.toStringAsFixed(6)}',
                              style: textTheme.titleSmall!.copyWith(
                                color: AppTheme.primary,
                                fontWeight: FontWeight.bold,
                              ),
                              overflow: TextOverflow.ellipsis,
                              maxLines: 1,
                            ),
                          ],
                        ),
                      ),
                      Icon(
                        _showMapPreview ? Icons.expand_less : Icons.expand_more,
                        color: AppTheme.primary,
                        size: 24,
                      ),
                      const SizedBox(width: 5),
                    ],
                  ),
                ),
              ),
              if (_showMapPreview) ...[
                const SizedBox(height: 12),
                SizedBox(
                  height: 400,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: GoogleMap(
                      initialCameraPosition: CameraPosition(
                        target: LatLng(
                          widget.event.location!.latitude,
                          widget.event.location!.longitude,
                        ),
                        zoom: 15.0,
                      ),
                      onMapCreated: (c) {
                        _mapController = c;
                        setState(() {
                          _isMapReady = true;
                        });
                        _smoothMoveToLocation(
                          target: LatLng(
                            widget.event.location!.latitude,
                            widget.event.location!.longitude,
                          ),
                          zoom: 15.0,
                        );
                      },
                      markers: {
                        Marker(
                          markerId: const MarkerId('event_location'),
                          position: LatLng(
                            widget.event.location!.latitude,
                            widget.event.location!.longitude,
                          ),
                          icon: BitmapDescriptor.defaultMarkerWithHue(
                            BitmapDescriptor.hueRed,
                          ),
                          infoWindow: InfoWindow(
                            title: 'Event Location',
                            snippet: widget.event.address,
                          ),
                        ),
                      },
                      myLocationEnabled: false,
                      myLocationButtonEnabled: false,
                      zoomControlsEnabled: false,
                      mapToolbarEnabled: false,
                      rotateGesturesEnabled: true,
                      scrollGesturesEnabled: true,
                      zoomGesturesEnabled: true,
                      gestureRecognizers:
                          <Factory<OneSequenceGestureRecognizer>>{
                            Factory<OneSequenceGestureRecognizer>(
                              () => EagerGestureRecognizer(),
                            ),
                          }.toSet(),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
              ],
            ] else ...[
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.grey, width: 1),
                ),
                child: Text(
                  'No location specified for this event',
                  style: textTheme.titleMedium,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Future<void> _deleteEvent(TextTheme textTheme) async {
    final bool isDark = context.read<SettingsProvider>().isDark;

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        clipBehavior: Clip.antiAlias,
        backgroundColor: isDark
            ? AppTheme.backgroundDark
            : AppTheme.backgroundWhite,
        title: Text(
          'Delete Event',
          style: textTheme.titleLarge!.copyWith(color: AppTheme.primary),
        ),
        content: Text(
          'Are you sure you want to delete this event?',
          style: textTheme.titleMedium!.copyWith(
            color: isDark ? AppTheme.backgroundWhite : AppTheme.black,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(
              'Cancel',
              style: textTheme.titleMedium!.copyWith(color: AppTheme.primary),
            ),
          ),
          TextButton(
            onPressed: () {
              context.read<EventProvider>().getEvents();
              Navigator.pop(ctx, true);
            },
            child: Text(
              'Delete',
              style: textTheme.titleMedium!.copyWith(color: AppTheme.red),
            ),
          ),
        ],
      ),
    );

    if (ok != true) return;

    try {
      await context.read<EventProvider>().repo.deleteEvent(widget.event.id);
      await context.read<EventProvider>().getEvents();
      if (!mounted) return;
      Navigator.of(context).pop();
      Utils.showSuccessMessage('Event Deleted');
    } catch (_) {
      Utils.showErrorMessage('Failed to delete event');
    }
  }
}
