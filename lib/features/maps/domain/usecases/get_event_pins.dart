import '../entities/map_pin.dart';
import '../repositories/map_events_repository.dart';

class GetEventPins {
  final MapEventsRepository repo;
  GetEventPins(this.repo);

  Future<List<MapPin>> call() => repo.getEventPins();
}
