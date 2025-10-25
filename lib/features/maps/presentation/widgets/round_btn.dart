import 'package:flutter/material.dart';
import 'package:planetic/app/app_theme.dart';

class RoundBtn extends StatelessWidget {
  final bool isDark;
  final IconData icon;
  final VoidCallback onTap;
  const RoundBtn({
    super.key,
    required this.isDark,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 50,
      height: 50,
      decoration: BoxDecoration(
        color: isDark ? AppTheme.backgroundDark : AppTheme.backgroundWhite,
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
          onTap: onTap,
          child: Icon(icon, color: AppTheme.primary, size: 30),
        ),
      ),
    );
  }
}
