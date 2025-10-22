import 'package:planetic/features/events/domain/entities/event.dart';

abstract class EventsRepository {
  Future<List<Event>> getEvents();
  Future<void> createEvent(Event event);
  Future<void> updateEvent(Event event);
  Future<void> deleteEvent(String id);
}
