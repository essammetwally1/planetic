import 'package:flutter/material.dart';
import 'package:planetic/app/app_theme.dart';
import 'package:planetic/features/maps/presentation/widgets/round_btn.dart';

class TopBar extends StatelessWidget {
  final bool isDark;
  final int total;
  final VoidCallback onStats;
  final VoidCallback onRefresh;
  const TopBar({
    super.key,
    required this.isDark,
    required this.total,
    required this.onStats,
    required this.onRefresh,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Container(
            height: MediaQuery.sizeOf(context).height * .08,
            decoration: BoxDecoration(
              color: isDark
                  ? AppTheme.backgroundDark
                  : AppTheme.backgroundWhite,
              borderRadius: BorderRadius.circular(25),
              boxShadow: [
                BoxShadow(
                  color: AppTheme.black.withValues(alpha: .2),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(25),
                onTap: onStats,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 5,
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.analytics,
                        color: AppTheme.primary,
                        size: 30,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Events',
                              style: Theme.of(context).textTheme.titleMedium
                                  ?.copyWith(color: AppTheme.primary),
                            ),
                            Text(
                              '$total on map',
                              style: Theme.of(context).textTheme.titleSmall
                                  ?.copyWith(
                                    color: AppTheme.primary,
                                    fontWeight: FontWeight.w600,
                                  ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        RoundBtn(isDark: isDark, icon: Icons.refresh, onTap: onRefresh),
      ],
    );
  }
}
