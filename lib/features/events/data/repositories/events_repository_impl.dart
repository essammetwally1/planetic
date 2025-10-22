import 'package:planetic/features/events/data/datasources/events_remote_ds.dart';
import 'package:planetic/features/events/data/models/event_model.dart';
import 'package:planetic/features/events/domain/entities/event.dart';
import 'package:planetic/features/events/domain/repositories/events_repository.dart';

class EventsRepositoryImpl implements EventsRepository {
  final EventsRemoteDataSource remote;
  EventsRepositoryImpl(this.remote);

  @override
  Future<List<Event>> getEvents() async {
    final ms = await remote.getAll();
    return ms.map((m) => m.toEntity()).toList();
  }

  @override
  Future<void> createEvent(Event event) async {
    await remote.create(EventModel.fromEntity(event));
  }

  @override
  Future<void> updateEvent(Event event) async {
    await remote.update(EventModel.fromEntity(event));
  }

  @override
  Future<void> deleteEvent(String id) => remote.delete(id);
}
