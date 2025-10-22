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

  bool _loading = false;
  String? _error;

  List<Event> get allEvents => _all;
  List<Event> get filteredEvents => _filtered;
  List<Event> get favouriteEvents => _favourites;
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

  void filterEvents(CategoryModel? category) {
    if (category == null) {
      _filtered = List<Event>.from(_all);
    } else {
      _filtered = _all.where((e) => e.categoryId == category.id).toList();
    }
    notifyListeners();
  }

  void filterFavouriteEvents(List<String> favouriteIds) {
    _favourites = _all.where((e) => favouriteIds.contains(e.id)).toList();
    notifyListeners();
  }
}
