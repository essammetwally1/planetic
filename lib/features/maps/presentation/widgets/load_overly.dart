import 'package:flutter/material.dart';
import 'package:planetic/app/app_theme.dart';

class LoadingOverlay extends StatelessWidget {
  final bool isDark;
  const LoadingOverlay({super.key, required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppTheme.primary.withValues(alpha: .1),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const CircularProgressIndicator(
              color: AppTheme.primary,
              strokeWidth: 3,
            ),
            const SizedBox(height: 20),
            Text(
              'Loading Events Map...',
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(color: AppTheme.primary),
            ),
            const SizedBox(height: 8),
            Text(
              'Finding all your event locations',
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                color: AppTheme.primary.withValues(alpha: .8),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
