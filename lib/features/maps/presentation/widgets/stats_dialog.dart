import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:planetic/app/app_theme.dart';
import 'package:planetic/features/maps/domain/entities/map_pin.dart';
import 'package:planetic/features/maps/presentation/widgets/number_badge.dart';
import 'package:planetic/features/maps/presentation/widgets/state_card.dart';
import 'package:planetic/shared/providers/setting_provider.dart';
import 'package:provider/provider.dart';

class StatsDialog extends StatelessWidget {
  final int total;
  final List<MapPin> pins;
  final ValueChanged<String> onTapPin;
  const StatsDialog({
    super.key,
    required this.total,
    required this.pins,
    required this.onTapPin,
  });

  @override
  Widget build(BuildContext context) {
    final bool isDark = Provider.of<SettingsProvider>(context).isDark;

    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.8,
      ),
      decoration: BoxDecoration(
        color: isDark ? AppTheme.backgroundDark : AppTheme.backgroundWhite,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppTheme.black.withValues(alpha: .3),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: isDark
                  ? AppTheme.primary.withValues(alpha: .5)
                  : AppTheme.primary,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(20),
              ),
            ),
            child: Row(
              children: [
                const Icon(Icons.analytics, size: 24, color: Colors.white),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Events Statistics',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 50, vertical: 16),
            child: StateCard(title: 'Total Events', value: total.toString()),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Divider(color: AppTheme.primary.withValues(alpha: .3)),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                const Icon(Icons.list, size: 25, color: AppTheme.primary),
                const SizedBox(width: 8),
                Text(
                  'All Events ($total)',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Spacer(),
                Text(
                  'Tap to view on map',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    color: isDark ? AppTheme.backgroundWhite : AppTheme.black,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: pins.isEmpty
                ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.event_busy,
                          size: 52,
                          color: isDark
                              ? AppTheme.primary.withValues(alpha: .5)
                              : AppTheme.primary,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'No events found',
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(
                                color: isDark
                                    ? AppTheme.primary.withValues(alpha: .5)
                                    : AppTheme.primary,
                              ),
                        ),
                      ],
                    ),
                  )
                : ListView.separated(
                    itemCount: pins.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 4),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    itemBuilder: (context, i) {
                      final p = pins[i];
                      final date = DateFormat('MMM d, yyyy').format(p.dateTime);
                      final time = DateFormat('h:mm a').format(p.dateTime);
                      final address = p.address ?? 'Location available';
                      return Material(
                        color: Colors.transparent,
                        child: InkWell(
                          onTap: () => onTapPin(p.id),
                          borderRadius: BorderRadius.circular(12),
                          child: Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: AppTheme.primary.withValues(alpha: .05),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: AppTheme.primary.withValues(alpha: .2),
                              ),
                            ),
                            child: Row(
                              children: [
                                NumberBadge(index: i + 1, isDark: isDark),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        p.title,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: Theme.of(context)
                                            .textTheme
                                            .titleMedium
                                            ?.copyWith(
                                              fontWeight: FontWeight.w600,
                                              color: AppTheme.primary,
                                            ),
                                      ),
                                      const SizedBox(height: 4),
                                      Row(
                                        children: [
                                          Icon(
                                            Icons.calendar_today,
                                            size: 12,
                                            color: isDark
                                                ? AppTheme.backgroundWhite
                                                : AppTheme.black,
                                          ),
                                          const SizedBox(width: 4),
                                          Text(
                                            '$date  •  $time',
                                            style: Theme.of(context)
                                                .textTheme
                                                .titleSmall
                                                ?.copyWith(
                                                  color: isDark
                                                      ? AppTheme.backgroundWhite
                                                      : AppTheme.black,
                                                ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 4),
                                      Row(
                                        children: [
                                          const Icon(
                                            Icons.location_on,
                                            size: 12,
                                            color: Colors.green,
                                          ),
                                          const SizedBox(width: 4),
                                          Expanded(
                                            child: Text(
                                              address,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .titleSmall
                                                  ?.copyWith(
                                                    color: Colors.green,
                                                    fontWeight: FontWeight.w500,
                                                  ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Container(
                                  padding: const EdgeInsets.all(6),
                                  decoration: BoxDecoration(
                                    color: AppTheme.primary.withValues(
                                      alpha: .1,
                                    ),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: const Icon(
                                    Icons.arrow_forward_ios,
                                    size: 16,
                                    color: AppTheme.primary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: SizedBox(
              width: double.infinity,
              child: FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: isDark
                      ? AppTheme.primary.withValues(alpha: .5)
                      : AppTheme.primary,
                ),
                onPressed: () => Navigator.pop(context),
                child: const Text('Close', style: TextStyle(fontSize: 16)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
