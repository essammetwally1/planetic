import 'package:intl/intl.dart';
import 'package:planetic/features/events/data/models/event_model.dart';
import 'package:planetic/features/maps/domain/entities/map_pin.dart';
import 'package:planetic/features/maps/domain/repositories/map_events_repository.dart';
import 'package:planetic/core/services/firebase/firebase_service.dart';

class MapEventsRepositoryImpl implements MapEventsRepository {
  @override
  Future<List<MapPin>> getEventPins() async {
    final List<EventModel> models = await FirebaseService.getEvents();

    return models.where((m) => m.location != null).map((m) {
      final date = DateFormat('MMM d').format(m.dateTime);
      final time = DateFormat('h:mm a').format(m.dateTime);
      return MapPin(
        id: m.id,
        title: m.title,
        latitude: m.location!.latitude,
        longitude: m.location!.longitude,
        dateTime: m.dateTime,
        categoryId: m.categoryId,
        address: m.address,
        snippet: '📅$date - ⏰$time  Tap for details',
      );
    }).toList();
  }
}
