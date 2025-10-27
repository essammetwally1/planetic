import 'package:flutter/foundation.dart';
import 'package:planetic/features/events/domain/entities/event.dart';
import 'package:planetic/features/events/domain/repositories/events_repository.dart';
import 'package:planetic/shared/models/category_model.dart';

class EventProvider with ChangeNotifier {
  final EventsRepository repo;
  EventProvider(this.repo);

  List<Event> _all = [];
  List<Event> _filtered = [];
  List<Event> _favourites = [];
  List<Event> _profileEvents = [];

  bool _loading = false;
  String? _error;

  List<Event> get allEvents => _all;
  List<Event> get filteredEvents => _filtered;
  List<Event> get favouriteEvents => _favourites;
  List<Event> get profileEventsList => _profileEvents;
  bool get isLoading => _loading;
  String? get error => _error;

  Future<void> getEvents() async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      _all = await repo.getEvents();
      _filtered = List<Event>.from(_all);
    } catch (e) {
      _error = 'Failed to load events';
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  /// Only loads once; useful for tabs that need data then filter.
  Future<void> ensureLoaded() async {
    if (_all.isEmpty && !_loading) {
      await getEvents();
    }
  }

  void filterEvents(CategoryModel? category) {
    if (category == null) {
      _filtered = List<Event>.from(_all);
    } else {
      _filtered = _all.where((e) => e.categoryId == category.id).toList();
    }
    notifyListeners();
  }

  void profileEvents(String userId) {
    _profileEvents = _all.where((event) => event.userId == userId).toList();

    notifyListeners();
  }

  /// Rebuild favourites from `_all` using the provided ids.
  void syncFavouriteEvents(List<String> favouriteIds) {
    final set = favouriteIds.toSet();
    _favourites = _all.where((e) => set.contains(e.id)).toList();
    notifyListeners();
  }
}
