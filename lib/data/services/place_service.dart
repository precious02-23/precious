import 'dart:async';

import '../models/place_model.dart';

class PlaceService {
  // For now we provide a mocked stream of places so the app runs without
  // Firebase configuration. Replace with Firestore implementation later.
  Stream<List<PlaceModel>> getPlaces() {
    final sample = <PlaceModel>[
      PlaceModel(
        id: '1',
        name: 'Bafut Palace',
        description: 'Historical palace and cultural site.',
        category: 'Historical',
        lat: 6.1086,
        lng: 10.1730,
        images: [
          'https://picsum.photos/800/400?image=10',
          'https://picsum.photos/800/400?image=20',
        ],
      ),
      PlaceModel(
        id: '2',
        name: 'Kribi Beach',
        description: 'Sandy beaches and coastal activities.',
        category: 'Beach',
        lat: 2.9436,
        lng: 9.9156,
        images: [
          'https://picsum.photos/800/400?image=30',
          'https://picsum.photos/800/400?image=40',
        ],
      ),
    ];

    return Stream<List<PlaceModel>>.value(sample);
  }
}
