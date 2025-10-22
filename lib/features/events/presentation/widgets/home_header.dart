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
  late bool isDark;

  @override
  void initState() {
    super.initState();
    currentIndex = 0;
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    isDark = Provider.of<SettingsProvider>(context).isDark;

    // Try reading saved index (only first time build runs)
    final saved =
        PageStorage.of(context).readState(context, identifier: _psId) as int? ??
        currentIndex;
    if (currentIndex != saved) currentIndex = saved;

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
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Welcome Back ✨',
              style: textTheme.titleMedium!.copyWith(
                color: AppTheme.backgroundWhite,
              ),
            ),
            Text(
              Provider.of<UserProvider>(context).currentUser!.name,
              style: textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),

            // Keep your DefaultTabController; just set initialIndex.
            DefaultTabController(
              length: CategoryModel.list.length + 1,
              initialIndex: currentIndex.clamp(0, CategoryModel.list.length),
              child: TabBar(
                tabAlignment: TabAlignment.start,
                dividerColor: Colors.transparent,
                indicatorColor: Colors.transparent,
                isScrollable: true,
                labelPadding: const EdgeInsetsDirectional.only(end: 10),

                onTap: (index) {
                  if (currentIndex == index) {
                    // still notify so list can jump to top on same-tab taps
                    widget.onCategoryTap?.call(index);
                    return;
                  }

                  currentIndex = index;

                  // Filter your events based on selected category
                  final CategoryModel? categoryModel = currentIndex == 0
                      ? null
                      : CategoryModel.list[currentIndex - 1];

                  Provider.of<EventProvider>(
                    context,
                    listen: false,
                  ).filterEvents(categoryModel);

                  // Persist the chosen tab
                  PageStorage.of(
                    context,
                  ).writeState(context, currentIndex, identifier: _psId);

                  // Notify parent (HomeTab) to scroll the list up
                  widget.onCategoryTap?.call(index);

                  setState(() {});
                },

                tabs: [
                  TabItem(
                    label: 'All',
                    icon: Icons.safety_check,
                    isSelected: currentIndex == 0,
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
                  ),
                  ...CategoryModel.list.map(
                    (category) => TabItem(
                      label: category.label,
                      icon: CategoryUI.iconFor(category),
                      isSelected:
                          currentIndex ==
                          CategoryModel.list.indexOf(category) + 1,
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
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
