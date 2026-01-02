class PlaceModel {
  final String id;
  final String name;
  final String description;
  final String category;
  final double lat;
  final double lng;
  final List<String> images;

  PlaceModel({
    required this.id,
    required this.name,
    required this.description,
    required this.category,
    required this.lat,
    required this.lng,
    required this.images,
  });

  factory PlaceModel.fromJson(Map<String, dynamic> json, String id) {
    return PlaceModel(
      id: id,
      name: json['name'] ?? '',
      description: json['description'] ?? '',
      category: json['category'] ?? '',
      lat: (json['lat'] ?? 0).toDouble(),
      lng: (json['lng'] ?? 0).toDouble(),
      images: json['images'] != null
          ? List<String>.from(json['images'])
          : <String>[],
    );
  }
}
