class Stop {
  final int number;
  final String name;
  final double latitude;
  final double longitude;

  Stop({
    required this.number,
    required this.name,
    required this.latitude,
    required this.longitude,
  });

  factory Stop.fromMap(Map<String, dynamic> map) {
    return Stop(
      number: map['number'] ?? 0,
      name: map['name'] ?? 'Unknown',
      latitude: (map['latitude'] as num).toDouble(),
      longitude: (map['longitude'] as num).toDouble(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'number': number,
      'name': name,
      'latitude': latitude,
      'longitude': longitude,
    };
  }
}
