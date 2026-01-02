import 'package:cloud_firestore/cloud_firestore.dart';

class MarketplaceService {
  final _db = FirebaseFirestore.instance;

  Stream<QuerySnapshot<Map<String, dynamic>>> streamListings() {
    return _db
        .collection('marketplace')
        .orderBy('created_at', descending: true)
        .snapshots();
  }

  Future<DocumentReference<Map<String, dynamic>>> createListing(
    Map<String, dynamic> data,
  ) async {
    final doc = await _db.collection('marketplace').add({
      ...data,
      'created_at': FieldValue.serverTimestamp(),
    });
    return doc;
  }
}
