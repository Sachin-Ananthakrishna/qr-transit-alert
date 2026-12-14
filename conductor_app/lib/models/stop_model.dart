class Stop {
  final String id; // Unique identifier (e.g. from Firebase)
  final String name;
  final int number;
  final double latitude;
  final double longitude;

  Stop({
    required this.id,
    required this.name,
    required this.number,
    required this.latitude,
    required this.longitude,
  });

  factory Stop.fromMap(Map<String, dynamic> map, String id) {
    return Stop(
      id: id,
      name: map['name'] ?? '',
      number: map['number'] ?? 0,
      latitude: map['latitude']?.toDouble() ?? 0.0,
      longitude: map['longitude']?.toDouble() ?? 0.0,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'number': number,
      'latitude': latitude,
      'longitude': longitude,
    };
  }
}
