import 'package:flutter/material.dart';
import 'package:planetic/app/app_theme.dart';

class StateCard extends StatelessWidget {
  final String title;
  final String value;
  const StateCard({super.key, required this.title, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.primary.withValues(alpha: .1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.primary.withValues(alpha: .2)),
      ),
      child: Column(
        children: [
          const Icon(Icons.event, size: 30, color: AppTheme.primary),
          const SizedBox(height: 8),
          Text(
            value,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              color: AppTheme.primary,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: AppTheme.primary.withValues(alpha: .8),
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
