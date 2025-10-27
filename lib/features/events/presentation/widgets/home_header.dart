import 'dart:math';
import 'package:flutter/material.dart';
import 'package:planetic/app/app_theme.dart';
import 'package:planetic/features/events/presentation/adapters/category_ui.dart';
import 'package:planetic/shared/models/category_model.dart';
import 'package:planetic/features/events/presentation/widgets/tab_item.dart';
import 'package:planetic/features/events/presentation/provider/event_provider.dart';
import 'package:planetic/shared/providers/setting_provider.dart';
import 'package:planetic/features/auth/presentation/provider/user_provider.dart';
import 'package:provider/provider.dart';

class HomeHeader extends StatefulWidget {
  final ValueChanged<int>? onCategoryTap;
  const HomeHeader({super.key, required this.onCategoryTap});

  @override
  State<HomeHeader> createState() => _HomeHeaderState();
}

class _HomeHeaderState extends State<HomeHeader> {
  static const String _psId = 'homeHeaderSelectedIndex';

  int currentIndex = 0;

  @override
  void initState() {
    super.initState();
    currentIndex = 0;
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    // Read dark mode + username safely (username can be null during early build)
    final isDark = context.select<SettingsProvider, bool>((s) => s.isDark);
    final userName = context.select<UserProvider, String?>(
      (u) => u.currentUser?.name,
    );

    // Restore saved tab index (only if present)
    final saved =
        PageStorage.of(context).readState(context, identifier: _psId) as int?;

    if (saved != null && currentIndex != saved) {
      currentIndex = saved;
    }

    // Make sure initialIndex is an int within range [0 .. length]
    final tabsCount = CategoryModel.list.length + 1;
    final initialIndex = max(0, min(currentIndex, tabsCount - 1));

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      decoration: BoxDecoration(
        color: isDark
            ? AppTheme.primary.withValues(alpha: .5)
            : AppTheme.primary,
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(24),
          bottomRight: Radius.circular(24),
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Welcome Back ✨',
              style: textTheme.titleMedium?.copyWith(
                color: AppTheme.backgroundWhite,
              ),
            ),
            // Guard against null user during first build
            Text(
              userName?.isNotEmpty == true ? userName! : 'Guest',
              style: textTheme.headlineSmall?.copyWith(
                color: AppTheme.backgroundWhite,
              ),
            ),
            const SizedBox(height: 8),

            DefaultTabController(
              length: tabsCount,
              initialIndex: initialIndex, // <- guaranteed int within bounds
              child: TabBar(
                tabAlignment: TabAlignment.start,
                dividerColor: Colors.transparent,
                indicatorColor: Colors.transparent,
                isScrollable: true,
                labelPadding: const EdgeInsetsDirectional.only(end: 10),

                onTap: (index) {
                  if (currentIndex == index) {
                    // Notify even on same-tab taps (e.g., scroll-to-top)
                    widget.onCategoryTap?.call(index);
                    return;
                  }

                  setState(() => currentIndex = index);

                  // Filter events
                  final CategoryModel? categoryModel = index == 0
                      ? null
                      : CategoryModel.list[index - 1];

                  context.read<EventProvider>().filterEvents(categoryModel);

                  // Persist selection
                  PageStorage.of(
                    context,
                  ).writeState(context, currentIndex, identifier: _psId);

                  // Tell parent to react (scroll list, etc.)
                  widget.onCategoryTap?.call(index);
                },

                tabs: [
                  TabItem(
                    label: 'All',
                    icon: Icons.safety_check,
                    isSelected: currentIndex == 0,
                    selectedBackgroundColor: isDark
                        ? AppTheme.primary.withValues(alpha: .5)
                        : AppTheme.backgroundWhite,
                    unSelectedBackgroundColor: isDark
                        ? AppTheme.backgroundDark
                        : AppTheme.primary,
                    foreginSelectedColor: isDark
                        ? AppTheme.backgroundWhite
                        : AppTheme.primary,
                    foreginUnSelectedColor: AppTheme.backgroundWhite,
                  ),
                  ...CategoryModel.list.map((category) {
                    final idx = CategoryModel.list.indexOf(category) + 1;
                    final selected = currentIndex == idx;
                    return TabItem(
                      label: category.label,
                      icon: CategoryUI.iconFor(category),
                      isSelected: selected,
                      selectedBackgroundColor: isDark
                          ? AppTheme.primary
                          : AppTheme.backgroundWhite,
                      unSelectedBackgroundColor: isDark
                          ? AppTheme.backgroundDark
                          : AppTheme.primary,
                      foreginSelectedColor: isDark
                          ? AppTheme.backgroundWhite
                          : AppTheme.primary,
                      foreginUnSelectedColor: AppTheme.backgroundWhite,
                    );
                  }),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
