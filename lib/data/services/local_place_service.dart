import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;

import '../models/place_model.dart';

class LocalPlaceService {
  Future<List<PlaceModel>> fetchPlacesOnce() async {
    final jsonStr = await rootBundle.loadString(
      'assets/data/cameroon_attractions.json',
    );
    final list = json.decode(jsonStr) as List<dynamic>;
    return list
        .map(
          (e) => PlaceModel.fromJson(
            e as Map<String, dynamic>,
            (e['id'] ?? '').toString(),
          ),
        )
        .toList();
  }

  Stream<List<PlaceModel>> getPlaces() async* {
    final data = await fetchPlacesOnce();
    yield data;
  }
}
