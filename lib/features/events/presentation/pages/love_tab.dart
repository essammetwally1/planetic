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

  late final VoidCallback _userListener;
  late UserProvider _userProv; // cached refs (no context lookup in dispose)
  late EventProvider _eventProv;
  bool _bound = false;

  @override
  void initState() {
    super.initState();

    // Define the listener (uses cached providers; guards with mounted)
    _userListener = () {
      if (!mounted) return; // prevents ancestor lookup during teardown
      final favIds =
          _userProv.currentUser?.favouriteEventsIds ?? const <String>[];
      _eventProv.syncFavouriteEvents(favIds);
    };

    // Initial load after first frame (will use cached providers once bound)
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted || !_bound) return;
      await _eventProv.ensureLoaded();
      final favIds =
          _userProv.currentUser?.favouriteEventsIds ?? const <String>[];
      _eventProv.syncFavouriteEvents(favIds);
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Bind providers once; safe place to grab ancestors
    if (!_bound) {
      _userProv = context.read<UserProvider>();
      _eventProv = context.read<EventProvider>();
      _userProv.addListener(_userListener);
      _bound = true;
    }
  }

  @override
  void dispose() {
    if (_bound) {
      _userProv.removeListener(_userListener);
    }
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

                  // Local search on favourites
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
                    // Keep pull-to-refresh available even when empty
                    return RefreshIndicator(
                      onRefresh: () async {
                        await ep.getEvents();
                        final favIds =
                            _userProv.currentUser?.favouriteEventsIds ??
                            const <String>[];
                        ep.syncFavouriteEvents(favIds);
                      },
                      child: ListView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        children: [
                          const SizedBox(height: 120),
                          Center(
                            child: Text(
                              'No loved events yet.\nTap the heart on events to add them here.',
                              textAlign: TextAlign.center,
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                          ),
                          const SizedBox(height: 200),
                        ],
                      ),
                    );
                  }

                  return RefreshIndicator(
                    onRefresh: () async {
                      await ep.getEvents();
                      final favIds =
                          _userProv.currentUser?.favouriteEventsIds ??
                          const <String>[];
                      ep.syncFavouriteEvents(favIds);
                    },
                    child: ListView.separated(
                      padding: EdgeInsets.zero,
                      physics: const AlwaysScrollableScrollPhysics(),
                      itemCount: favs.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 8),
                      itemBuilder: (_, index) => EventItem(
                        key: ValueKey(favs[index].id),
                        event: favs[index],
                      ),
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
