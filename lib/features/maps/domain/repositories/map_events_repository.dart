import 'package:planetic/features/maps/domain/entities/map_pin.dart';

abstract class MapEventsRepository {
  Future<List<MapPin>> getEventPins();
}
