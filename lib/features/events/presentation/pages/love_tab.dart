import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:planetic/core/widgets/custom_text_form_field.dart';
import 'package:planetic/features/auth/presentation/provider/user_provider.dart';
import 'package:planetic/features/events/domain/entities/event.dart';
import 'package:planetic/features/events/presentation/provider/event_provider.dart';
import 'package:planetic/features/events/presentation/widgets/event_item.dart';
import 'package:planetic/shared/providers/setting_provider.dart';
import 'package:provider/provider.dart';

class LoveTab extends StatefulWidget {
  const LoveTab({super.key});

  @override
  State<LoveTab> createState() => _LoveTabState();
}

class _LoveTabState extends State<LoveTab> {
  final TextEditingController _searchCtrl = TextEditingController();
  late VoidCallback _userListener;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final userProv = context.read<UserProvider>();
      final eventProv = context.read<EventProvider>();

      await eventProv.ensureLoaded();

      final favIds =
          userProv.currentUser?.favouriteEventsIds ?? const <String>[];
      log('Favourite IDs: $favIds');
      eventProv.syncFavouriteEvents(favIds);
    });

    // Re-sync favourites whenever the user model changes (e.g., toggles a heart elsewhere)
    _userListener = () {
      final userProv = context.read<UserProvider>();
      final eventProv = context.read<EventProvider>();
      final favIds =
          userProv.currentUser?.favouriteEventsIds ?? const <String>[];
      eventProv.syncFavouriteEvents(favIds);
    };
    context.read<UserProvider>().addListener(_userListener);
  }

  @override
  void dispose() {
    context.read<UserProvider>().removeListener(_userListener);
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool isDark = context.select<SettingsProvider, bool>((s) => s.isDark);

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: CustomTextFormField(
                isDark: isDark,
                hintText: 'Search For Event',
                iconPathName: 'search',
                controller: _searchCtrl,
                onChange: (_) => setState(() {}),
              ),
            ),
            const SizedBox(height: 16),

            // Content
            Expanded(
              child: Consumer<EventProvider>(
                builder: (context, ep, _) {
                  if (ep.isLoading && ep.allEvents.isEmpty) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (ep.error != null) {
                    return Center(
                      child: Text(
                        ep.error!,
                        style: Theme.of(
                          context,
                        ).textTheme.titleMedium?.copyWith(color: Colors.red),
                      ),
                    );
                  }

                  // Apply local search on favourite list
                  final query = _searchCtrl.text.trim().toLowerCase();
                  List<Event> favs = ep.favouriteEvents;
                  if (query.isNotEmpty) {
                    favs = favs.where((e) {
                      final t = e.title.toLowerCase();
                      final addr = (e.address ?? '').toLowerCase();
                      return t.contains(query) || addr.contains(query);
                    }).toList();
                  }

                  if (favs.isEmpty) {
                    return Center(
                      child: Text(
                        'No loved events yet.\nTap the heart on events to add them here.',
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    );
                  }

                  return RefreshIndicator(
                    onRefresh: () async {
                      await ep.getEvents();
                      final favIds =
                          context
                              .read<UserProvider>()
                              .currentUser
                              ?.favouriteEventsIds ??
                          const <String>[];
                      ep.syncFavouriteEvents(favIds);
                    },
                    child: ListView.separated(
                      padding: EdgeInsets.zero,
                      itemCount: favs.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 8),
                      itemBuilder: (_, index) => EventItem(event: favs[index]),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
