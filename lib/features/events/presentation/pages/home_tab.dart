import 'package:flutter/material.dart';
import 'package:planetic/app/app_theme.dart';
import 'package:planetic/features/events/presentation/provider/event_provider.dart';
import 'package:planetic/features/events/presentation/widgets/event_item.dart';
import 'package:planetic/features/events/presentation/widgets/home_header.dart';
import 'package:planetic/shared/providers/setting_provider.dart';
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

  Future<void> _refresh() async {
    await context.read<EventProvider>().getEvents();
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
    final isDark = context.watch<SettingsProvider>().isDark;

    return Scaffold(
      body: Column(
        children: [
          HomeHeader(onCategoryTap: (_) => _scrollToTop()),
          const SizedBox(height: 5),
          Expanded(
            child: eventProvider.filteredEvents.isEmpty
                ? RefreshIndicator(
                    backgroundColor: isDark
                        ? AppTheme.primary.withValues(alpha: .5)
                        : AppTheme.primary,
                    color: AppTheme.backgroundWhite,
                    onRefresh: _refresh,
                    child: ListView(
                      controller: listController,
                      padding: EdgeInsets.zero,
                      physics: const AlwaysScrollableScrollPhysics(),
                      children: const <Widget>[],
                    ),
                  )
                : RefreshIndicator(
                    backgroundColor: isDark
                        ? AppTheme.primary.withValues(alpha: .5)
                        : AppTheme.primary,
                    color: AppTheme.backgroundWhite,
                    onRefresh: _refresh,
                    child: ListView.separated(
                      controller: listController,
                      key: const PageStorageKey('homeEventsList'),
                      padding: EdgeInsets.zero,
                      physics: const AlwaysScrollableScrollPhysics(),
                      itemBuilder: (_, index) {
                        final event = eventProvider.filteredEvents[index];
                        return EventItem(event: event);
                      },
                      separatorBuilder: (_, __) => const SizedBox(height: 8),
                      itemCount: eventProvider.filteredEvents.length,
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
