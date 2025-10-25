import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import 'package:planetic/app/app_theme.dart';
import 'package:planetic/features/maps/domain/entities/map_pin.dart';
import 'package:planetic/features/maps/presentation/provider/map_provider.dart';
import 'package:planetic/features/maps/presentation/widgets/event_details_sheet.dart';
import 'package:planetic/features/maps/presentation/widgets/load_overly.dart';
import 'package:planetic/features/maps/presentation/widgets/refresh_banner.dart';
import 'package:planetic/features/maps/presentation/widgets/stats_dialog.dart';
import 'package:planetic/features/maps/presentation/widgets/top_bar.dart';
import 'package:planetic/shared/providers/setting_provider.dart';
import 'package:provider/provider.dart';

class MapTab extends StatelessWidget {
  const MapTab({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = context.select<SettingsProvider, bool>((s) => s.isDark);
    final vm = context.watch<MapProvider>();
    final st = vm.state;

    // Hook up the event tap callback (safe to set each build)
    vm.setOnPinTap((pin) {
      _showEventDetails(context: context, pin: pin, isDark: isDark);
    });

    return Scaffold(
      body: Stack(
        children: [
          GoogleMap(
            initialCameraPosition: const CameraPosition(
              target: LatLng(30.0444, 31.2357),
              zoom: 10,
            ),
            onMapCreated: (c) => vm.attach(c),
            markers: st.markers,
            myLocationEnabled: true,
            myLocationButtonEnabled: false,
            zoomControlsEnabled: false,
            mapToolbarEnabled: false,
            compassEnabled: true,
            rotateGesturesEnabled: true,
            tiltGesturesEnabled: true,
            buildingsEnabled: true,
            trafficEnabled: false,
            mapType: MapType.normal,
          ),

          if (st.loading) LoadingOverlay(isDark: isDark),
          if (st.refreshing) const RefreshBanner(),

          Positioned(
            top: MediaQuery.of(context).padding.top + 16,
            left: 16,
            right: 16,
            child: TopBar(
              isDark: isDark,
              total: st.total,
              onStats: () => _showStatsDialog(context, isDark),
              onRefresh: () => vm.load(),
            ),
          ),
        ],
      ),
    );
  }

  void _showStatsDialog(BuildContext context, bool isDark) {
    final vm = context.read<MapProvider>();
    final st = vm.state;

    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.all(20),
        child: StatsDialog(
          total: st.total,
          pins: st.pins,
          onTapPin: (id) {
            Navigator.pop(ctx);
            final p = vm.moveToPin(id);
            if (p != null) {
              _showEventDetails(context: ctx, pin: p, isDark: isDark);
            } else {
              _snack(ctx, 'Event not found');
            }
          },
        ),
      ),
    );
  }

  void _showEventDetails({
    required BuildContext context,
    required MapPin pin,
    required bool isDark,
  }) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) =>
          EventDetailsSheet(context: context, pin: pin, isDark: isDark),
    );
  }

  void _snack(BuildContext c, String msg) {
    ScaffoldMessenger.of(c).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(Icons.location_on, color: Colors.white),
            SizedBox(width: 8),
            Text(msg),
          ],
        ),
        backgroundColor: AppTheme.primary,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    );
  }
}
