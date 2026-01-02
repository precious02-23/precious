import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class BookingService {
  final _db = FirebaseFirestore.instance;

  Future<DocumentReference<Map<String, dynamic>>> createBusBooking({
    required String userId,
    required String from,
    required String to,
    required DateTime departure,
    required int seats,
    required double price,
  }) async {
    final doc = await _db.collection('bookings').add({
      'type': 'bus',
      'userId': userId,
      'from': from,
      'to': to,
      'departure': Timestamp.fromDate(departure),
      'seats': seats,
      'price': price,
      'status': 'confirmed',
      'created_at': FieldValue.serverTimestamp(),
    });
    return doc;
  }

  Future<DocumentReference<Map<String, dynamic>>> createGuideBooking({
    required String userId,
    required String location,
    required DateTime date,
    required int guests,
    String? notes,
  }) async {
    final doc = await _db.collection('bookings').add({
      'type': 'guide',
      'userId': userId,
      'location': location,
      'date': Timestamp.fromDate(date),
      'guests': guests,
      'notes': notes ?? '',
      'status': 'pending',
      'created_at': FieldValue.serverTimestamp(),
    });
    return doc;
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> bookingsForUser(String userId) {
    return _db
        .collection('bookings')
        .where('userId', isEqualTo: userId)
        .orderBy('created_at', descending: true)
        .snapshots();
  }

  /// Convenience method: create a bus booking for the currently signed-in user.
  Future<DocumentReference<Map<String, dynamic>>>
  createBusBookingForCurrentUser({
    required String from,
    required String to,
    required DateTime departure,
    required int seats,
    required double price,
  }) async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) throw Exception('Not authenticated');
    return createBusBooking(
      userId: uid,
      from: from,
      to: to,
      departure: departure,
      seats: seats,
      price: price,
    );
  }

  /// Convenience method: create a guide booking for the currently signed-in user.
  Future<DocumentReference<Map<String, dynamic>>>
  createGuideBookingForCurrentUser({
    required String location,
    required DateTime date,
    required int guests,
    String? notes,
  }) async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) throw Exception('Not authenticated');
    return createGuideBooking(
      userId: uid,
      location: location,
      date: date,
      guests: guests,
      notes: notes,
    );
  }
}
