// lib/features/events/presentation/widgets/location_picker_tile.dart
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

class LocationPickerTile extends StatelessWidget {
  final bool isBusy;
  final bool canOpenMap;
  final VoidCallback? onTap;
  final String? addressText;
  final Color accentColor;
  final TextTheme textTheme;

  const LocationPickerTile({
    super.key,
    required this.isBusy,
    required this.canOpenMap,
    required this.onTap,
    required this.addressText,
    required this.accentColor,
    required this.textTheme,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: !canOpenMap ? null : onTap,
      child: Container(
        padding: const EdgeInsets.all(8),
        margin: const EdgeInsets.only(top: 5, bottom: 16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: accentColor, width: 2),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                color: accentColor,
              ),
              child: SvgPicture.asset('assets/icons/pickLocation.svg'),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: isBusy
                  ? Row(
                      children: [
                        SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: accentColor,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Getting your location...',
                          style: textTheme.titleMedium,
                        ),
                      ],
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          canOpenMap
                              ? 'Tap to select other location'
                              : 'Location not available',
                          style: textTheme.titleMedium,
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          (addressText ?? '').isEmpty
                              ? (canOpenMap
                                    ? 'Location ready'
                                    : 'Enable location to continue')
                              : addressText!,
                          style: textTheme.titleSmall!.copyWith(
                            color: accentColor,
                            fontWeight: FontWeight.bold,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
            ),
            Icon(Icons.arrow_forward_ios, color: accentColor),
          ],
        ),
      ),
    );
  }
}
