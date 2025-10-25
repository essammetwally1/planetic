import 'package:flutter/material.dart';
import 'package:planetic/app/app_theme.dart';
import 'package:planetic/features/auth/presentation/pages/login_screen.dart';
import 'package:planetic/features/auth/presentation/provider/user_provider.dart';
import 'package:planetic/features/events/presentation/provider/event_provider.dart';
import 'package:planetic/features/events/presentation/widgets/event_item.dart';
import 'package:planetic/features/events/presentation/widgets/home_header.dart';
import 'package:provider/provider.dart';

class HomeTab extends StatefulWidget {
  const HomeTab({super.key});

  @override
  State<HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends State<HomeTab>
    with AutomaticKeepAliveClientMixin<HomeTab> {
  final ScrollController listController = ScrollController();

  @override
  bool get wantKeepAlive => true;

  void _scrollToTop() {
    if (!listController.hasClients) return;
    listController.animateTo(
      0,
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  void dispose() {
    listController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final eventProvider = context.watch<EventProvider>();

    return Scaffold(
      appBar: AppBar(
        actions: [
          IconButton(
            icon: const Icon(Icons.logout, color: AppTheme.primary),
            onPressed: () async {
              final confirm = await showDialog<bool>(
                context: context,
                builder: (ctx) => AlertDialog(
                  title: const Text('Logout'),
                  content: const Text('Are you sure you want to log out?'),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(ctx, false),
                      child: const Text('Cancel'),
                    ),
                    TextButton(
                      onPressed: () => Navigator.pop(ctx, true),
                      child: const Text('Logout'),
                    ),
                  ],
                ),
              );

              if (confirm != true) return;

              await context.read<UserProvider>().logout();

              if (!context.mounted) return;
              Navigator.pushNamedAndRemoveUntil(
                context,
                LoginScreen.routeName,
                (route) => false,
              );
            },
          ),
        ],
      ),

      body: Column(
        children: [
          HomeHeader(onCategoryTap: (_) => _scrollToTop()),
          const SizedBox(height: 5),
          Expanded(
            child: eventProvider.filteredEvents.isEmpty
                ? const SizedBox.shrink()
                : ListView.separated(
                    controller: listController,
                    key: const PageStorageKey('homeEventsList'),
                    padding: EdgeInsets.zero,
                    itemBuilder: (_, index) {
                      final event = eventProvider.filteredEvents[index];
                      return EventItem(event: event);
                    },
                    separatorBuilder: (_, __) => const SizedBox(height: 8),
                    itemCount: eventProvider.filteredEvents.length,
                  ),
          ),
        ],
      ),
    );
  }
}
