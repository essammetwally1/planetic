import 'package:flutter/material.dart';
import 'package:planetic/features/events/presentation/pages/event_item_screen.dart';
import 'package:planetic/features/events/presentation/widgets/event_item.dart';
import 'package:planetic/features/events/presentation/widgets/home_header.dart';
import 'package:planetic/features/events/presentation/provider/event_provider.dart';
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
    final EventProvider eventProvider = Provider.of<EventProvider>(context);

    return Scaffold(
      body: Column(
        children: [
          HomeHeader(
            onCategoryTap: (index) {
              _scrollToTop();
            },
          ),

          const SizedBox(height: 5),

          eventProvider.filteredEvents.isNotEmpty
              ? Expanded(
                  child: ListView.separated(
                    controller: listController,
                    key: const PageStorageKey('homeEventsList'),
                    padding: EdgeInsets.zero,
                    itemBuilder: (_, index) => GestureDetector(
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (context) => EventItemScreen(
                              eventModel: eventProvider.filteredEvents[index],
                            ),
                          ),
                        );
                      },
                      child: EventItem(
                        event: eventProvider.filteredEvents[index],
                      ),
                    ),
                    separatorBuilder: (_, __) => const SizedBox(height: 8),
                    itemCount: eventProvider.filteredEvents.length,
                  ),
                )
              : const SizedBox.shrink(),
        ],
      ),
    );
  }
}
