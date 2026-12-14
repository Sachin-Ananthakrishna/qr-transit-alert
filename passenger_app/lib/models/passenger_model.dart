class Passenger {
  final String ticketId;
  final String name;
  final int age;
  final String photoPath;
  final String stopName;
  final double destinationLat;
  final double destinationLng;

  Passenger({
    required this.ticketId,
    required this.name,
    required this.age,
    required this.photoPath,
    required this.stopName,
    required this.destinationLat,
    required this.destinationLng,
  });

  Map<String, dynamic> toMap() => {
    'ticketId': ticketId,
    'name': name,
    'age': age,
    'photoPath': photoPath,
    'stopName': stopName,
    'destinationLat': destinationLat,
    'destinationLng': destinationLng,
  };

  factory Passenger.fromMap(Map<String, dynamic> map) => Passenger(
    ticketId: map['ticketId'] ?? "",
    name: map['name'],
    age: map['age'],
    photoPath: map['photoPath'],
    stopName: map['stopName'] ?? "",
    destinationLat: map['destinationLat']?.toDouble() ?? 0.0,
    destinationLng: map['destinationLng']?.toDouble() ?? 0.0,
  );
}
