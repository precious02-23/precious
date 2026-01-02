class UserProfile {
  final String uid;
  final String name;
  final String email;
  final String? phone;
  final String? role;
  final double? lat;
  final double? lng;

  UserProfile({
    required this.uid,
    required this.name,
    required this.email,
    this.phone,
    this.role,
    this.lat,
    this.lng,
  });

  factory UserProfile.fromMap(String uid, Map<String, dynamic> m) =>
      UserProfile(
        uid: uid,
        name: (m['name'] ?? '') as String,
        email: (m['email'] ?? '') as String,
        phone: m['phone'] as String?,
        role: m['role'] as String?,
        lat: (m['lat'] is num) ? (m['lat'] as num).toDouble() : null,
        lng: (m['lng'] is num) ? (m['lng'] as num).toDouble() : null,
      );

  Map<String, dynamic> toMap() => {
    'name': name,
    'email': email,
    'phone': phone,
    'role': role,
    'lat': lat,
    'lng': lng,
  };
}
