import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:planetic/features/events/data/models/event_model.dart';

class EventsRemoteDataSource {
  final FirebaseFirestore db;
  EventsRemoteDataSource(this.db);

  CollectionReference<Map<String, dynamic>> get _col => db.collection('events');

  Future<List<EventModel>> getAll() async {
    final q = await _col.orderBy('timestamp', descending: true).get();
    return q.docs.map((d) => EventModel.fromFirestore(d.data())).toList();
  }

  Future<void> create(EventModel model) async {
    final ref = _col.doc(); // generate id
    final withId = model.copyWith(id: ref.id);
    await ref.set(withId.toJson());
  }

  Future<void> update(EventModel model) async {
    if (model.id.isEmpty) throw Exception('Missing id');
    await _col.doc(model.id).update(model.toJson());
  }

  Future<void> delete(String id) async {
    await _col.doc(id).delete();
  }
}

extension _Copy on EventModel {}
