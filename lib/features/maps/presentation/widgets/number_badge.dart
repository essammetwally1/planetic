import 'package:flutter/material.dart';
import 'package:planetic/app/app_theme.dart';

class NumberBadge extends StatelessWidget {
  final int index;
  final bool isDark;
  const NumberBadge({super.key, required this.index, required this.isDark});
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 32,
      height: 32,
      decoration: BoxDecoration(
        color: isDark
            ? AppTheme.primary.withValues(alpha: .5)
            : AppTheme.primary,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Center(
        child: Text(
          '$index',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            color: AppTheme.backgroundWhite,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}
