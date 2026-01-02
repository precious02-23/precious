import 'package:cloud_firestore/cloud_firestore.dart';

class ItineraryService {
  final _db = FirebaseFirestore.instance;

  Stream<QuerySnapshot<Map<String, dynamic>>> streamUserItineraries(
    String uid,
  ) {
    return _db
        .collection('itineraries')
        .where('userId', isEqualTo: uid)
        .snapshots();
  }

  Future<DocumentReference<Map<String, dynamic>>> createItinerary(
    Map<String, dynamic> data,
  ) async {
    final doc = await _db.collection('itineraries').add({
      ...data,
      'created_at': FieldValue.serverTimestamp(),
    });
    return doc;
  }
}
