// lib/features/events/presentation/provider/event_provider.dart
import 'package:flutter/foundation.dart';
import 'package:planetic/shared/models/category_model.dart';
import 'package:planetic/core/services/firebase_service.dart';
import 'package:planetic/features/events/data/models/event_model.dart';

class EventProvider with ChangeNotifier {
  List<EventModel> allEvents = [];
  List<EventModel> filteredEvents = [];
  List<EventModel> favouriteEvents = [];

  bool _loading = false;
  String? _error;

  bool get isLoading => _loading;
  String? get error => _error;

  Future<void> getEvents() async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      allEvents = await FirebaseService.getEvents();
      filteredEvents = List<EventModel>.from(allEvents);
    } catch (e) {
      _error = 'Failed to load events';
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  void filterEvents(CategoryModel? categoryModel) {
    if (categoryModel == null) {
      filteredEvents = List<EventModel>.from(allEvents);
    } else {
      filteredEvents = allEvents
          .where((e) => e.categoryId == categoryModel.id)
          .toList();
    }
    notifyListeners();
  }

  void filterFavouriteEvents(List<String> favouriteIds) {
    favouriteEvents = allEvents
        .where((e) => favouriteIds.contains(e.id))
        .toList();
    notifyListeners();
  }
}
