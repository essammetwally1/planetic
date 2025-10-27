import 'package:flutter/material.dart';
import 'package:planetic/app/app_theme.dart';
import 'package:planetic/shared/providers/setting_provider.dart';
import 'package:provider/provider.dart';

class RefreshBanner extends StatelessWidget {
  const RefreshBanner({super.key});
  @override
  Widget build(BuildContext context) {
    final bool isDark = Provider.of<SettingsProvider>(context).isDark;
    return Positioned(
      top: MediaQuery.sizeOf(context).height * .2,
      left: 0,
      right: 0,
      child: Center(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: isDark ? AppTheme.backgroundDark : AppTheme.primary,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: isDark ? AppTheme.primary : AppTheme.backgroundWhite,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                'Updating events...',
                style: Theme.of(context).textTheme.titleSmall!.copyWith(
                  color: isDark ? AppTheme.primary : AppTheme.backgroundWhite,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
