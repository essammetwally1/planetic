// lib/features/profile/presentaion/pages/profile_tab.dart
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import 'package:planetic/app/app_theme.dart';
import 'package:planetic/features/auth/domain/user_model.dart';
import 'package:planetic/features/auth/presentation/provider/user_provider.dart';
import 'package:planetic/features/profile/presentaion/widgets/profile_avatar.dart';
import 'package:planetic/features/profile/presentaion/widgets/profile_drawer.dart';
import 'package:planetic/shared/providers/setting_provider.dart';
import 'package:planetic/features/events/presentation/provider/event_provider.dart';
import 'package:planetic/features/events/presentation/widgets/event_item.dart';

class ProfileTab extends StatefulWidget {
  static const String routeName = '/profile';
  const ProfileTab({super.key});

  @override
  State<ProfileTab> createState() => _ProfileTabState();
}

class _ProfileTabState extends State<ProfileTab> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) return;
    _initialized = true;

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      final eventProvider = context.read<EventProvider>();
      final currentUser = context.read<UserProvider>().currentUser;

      await eventProvider.ensureLoaded();
      if (currentUser != null) {
        eventProvider.profileEvents(currentUser.id);
      }
    });
  }

  Future<void> _refreshProfileEvents() async {
    final eventProvider = context.read<EventProvider>();
    final currentUser = context.read<UserProvider>().currentUser;

    await eventProvider.getEvents();
    if (currentUser != null) {
      eventProvider.profileEvents(currentUser.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    // Listen to UserProvider for real-time updates
    final UserProvider userProvider = Provider.of<UserProvider>(context);
    final UserModel? currentUser = userProvider.currentUser;
    final isDark = context.watch<SettingsProvider>().isDark;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      key: _scaffoldKey,
      endDrawer: currentUser != null
          ? ProfileDrawer() // Pass the provider instead of userModel
          : null,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.only(
              bottom: 16,
              left: 20,
              right: 16,
              top: 20,
            ),
            decoration: BoxDecoration(
              gradient: isDark
                  ? null
                  : LinearGradient(
                      colors: [
                        AppTheme.primary,
                        AppTheme.primary.withValues(alpha: 0.85),
                        AppTheme.primary.withValues(alpha: 0.9),
                        AppTheme.primary.withValues(alpha: 0.9),
                        AppTheme.primary.withValues(alpha: 0.8),
                      ],
                      begin: Alignment.centerLeft,
                      end: Alignment.bottomRight,
                    ),
              color: isDark
                  ? AppTheme.primary.withValues(alpha: 0.5)
                  : AppTheme.primary,
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(50),
              ),
            ),
            child: SafeArea(
              child: currentUser != null
                  ? Row(
                      children: [
                        ProfileAvatar(
                          radius: 32,
                          imageUrl: currentUser.imageUrl,
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                currentUser.name,
                                style: textTheme.headlineSmall,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 8),
                              Text(
                                currentUser.email,
                                style: textTheme.titleMedium?.copyWith(
                                  color: AppTheme.backgroundWhite,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                        InkWell(
                          onTap: () =>
                              _scaffoldKey.currentState?.openEndDrawer(),
                          child: CircleAvatar(
                            radius: 25,
                            backgroundColor: AppTheme.backgroundWhite,
                            child: SizedBox(
                              width: 40,
                              height: 40,
                              child: SvgPicture.asset(
                                'assets/icons/settings.svg',
                                colorFilter: const ColorFilter.mode(
                                  AppTheme.red,
                                  BlendMode.srcIn,
                                ),
                                fit: BoxFit.contain,
                              ),
                            ),
                          ),
                        ),
                      ],
                    )
                  : Row(
                      children: [
                        const SizedBox(width: 12),
                        const CircularProgressIndicator(strokeWidth: 2),
                        const SizedBox(width: 12),
                        Text('Loading user...', style: textTheme.titleMedium),
                      ],
                    ),
            ),
          ),

          // ... rest of your ProfileTab code remains the same
          Selector<EventProvider, int>(
            selector: (_, provider) => provider.allEvents.length,
            builder: (context, listLength, child) {
              final userId = currentUser?.id;
              if (userId != null) {
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  if (!mounted) return;
                  context.read<EventProvider>().profileEvents(userId);
                });
              }
              return const SizedBox.shrink();
            },
          ),

          Expanded(
            child: Consumer<EventProvider>(
              builder: (context, eventProvider, _) {
                final bool showInitialLoader =
                    eventProvider.isLoading && eventProvider.allEvents.isEmpty;

                if (showInitialLoader) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (eventProvider.error != null) {
                  return Center(
                    child: Text(
                      eventProvider.error!,
                      style: textTheme.titleMedium?.copyWith(color: Colors.red),
                    ),
                  );
                }

                final userEvents = eventProvider.profileEventsList;

                if (userEvents.isEmpty) {
                  return RefreshIndicator(
                    backgroundColor: isDark
                        ? AppTheme.primary.withValues(alpha: .5)
                        : AppTheme.primary,
                    color: AppTheme.backgroundWhite,
                    onRefresh: _refreshProfileEvents,
                    child: ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      children: [
                        const SizedBox(height: 120),
                        Center(
                          child: Column(
                            children: [
                              Icon(
                                Icons.event_busy,
                                size: 72,
                                color: isDark
                                    ? AppTheme.backgroundWhite
                                    : AppTheme.gray.withValues(alpha: 0.8),
                              ),
                              const SizedBox(height: 12),
                              Text(
                                'No events created yet',
                                style: textTheme.titleLarge?.copyWith(
                                  color: isDark
                                      ? AppTheme.backgroundWhite
                                      : AppTheme.black,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Create a new event and it will appear here.',
                                textAlign: TextAlign.center,
                                style: textTheme.titleMedium?.copyWith(
                                  color: isDark
                                      ? AppTheme.backgroundWhite
                                      : AppTheme.gray.withValues(alpha: 0.9),
                                ),
                              ),
                              const SizedBox(height: 24),
                            ],
                          ),
                        ),
                        const SizedBox(height: 200),
                      ],
                    ),
                  );
                }

                return RefreshIndicator(
                  backgroundColor: isDark
                      ? AppTheme.primary.withValues(alpha: .5)
                      : AppTheme.primary,
                  color: AppTheme.backgroundWhite,
                  onRefresh: _refreshProfileEvents,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Stylish "My Events" header
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.fromLTRB(24, 20, 24, 16),
                        decoration: BoxDecoration(
                          color: Colors.transparent,
                          border: Border(
                            bottom: BorderSide(
                              color: isDark
                                  ? AppTheme.primary.withValues(alpha: 0.3)
                                  : AppTheme.primary.withValues(alpha: 0.2),
                              width: 1,
                            ),
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.event_rounded,
                              color: isDark
                                  ? AppTheme.backgroundWhite
                                  : AppTheme.primary,
                              size: 24,
                            ),
                            const SizedBox(width: 12),
                            Text(
                              'My Events',
                              style: textTheme.titleLarge?.copyWith(
                                fontSize: 18,
                                color: isDark
                                    ? AppTheme.backgroundWhite
                                    : AppTheme.primary,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: isDark
                                    ? AppTheme.primary.withValues(alpha: 0.3)
                                    : AppTheme.primary.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Text(
                                userEvents.length.toString(),
                                style: textTheme.titleMedium?.copyWith(
                                  color: isDark
                                      ? AppTheme.backgroundWhite
                                      : AppTheme.primary,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      // Events list
                      Expanded(
                        child: ListView.separated(
                          padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                          physics: const AlwaysScrollableScrollPhysics(),
                          itemCount: userEvents.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(height: 8),
                          itemBuilder: (_, index) {
                            final event = userEvents[index];
                            return Stack(
                              children: [
                                EventItem(
                                  key: ValueKey(event.id),
                                  event: event,
                                ),
                                Positioned(
                                  right: 8,
                                  child: Container(
                                    margin: EdgeInsets.all(8),
                                    padding: EdgeInsets.all(8),
                                    decoration: BoxDecoration(
                                      color: isDark
                                          ? AppTheme.backgroundDark
                                          : AppTheme.backgroundWhite,
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Column(
                                      children: [
                                        Text(
                                          DateFormat(
                                            'h:mm',
                                          ).format(event.dateTime),
                                          style: textTheme.titleLarge!.copyWith(
                                            color: AppTheme.primary,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        Text(
                                          DateFormat('a')
                                              .format(event.dateTime)
                                              .toUpperCase(),
                                          style: textTheme.titleLarge!.copyWith(
                                            color: AppTheme.primary,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
