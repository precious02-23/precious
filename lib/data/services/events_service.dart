import 'package:cloud_firestore/cloud_firestore.dart';

class EventsService {
  final _db = FirebaseFirestore.instance;

  Stream<QuerySnapshot<Map<String, dynamic>>> streamEvents() {
    return _db
        .collection('events')
        .orderBy('start', descending: false)
        .snapshots();
  }

  Future<DocumentReference<Map<String, dynamic>>> createEvent(
    Map<String, dynamic> data,
  ) async {
    final doc = await _db.collection('events').add({
      ...data,
      'created_at': FieldValue.serverTimestamp(),
    });
    return doc;
  }
}
