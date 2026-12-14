import 'package:cloud_firestore/cloud_firestore.dart';

class Passenger {
  final String name;
  final String profileUrl;
  final bool isInBus;
  final String stopName;

  Passenger({
    required this.name,
    required this.profileUrl,
    required this.isInBus,
    required this.stopName,
  });

  factory Passenger.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Passenger(
      name: data['name'] ?? '',
      profileUrl: data['photoPath'] ?? '',
      isInBus: data['isInBus'] ?? true,
      stopName: (data['stopName'] ?? 'Unknown').toString(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'photoPath': profileUrl,
      'isInBus': isInBus,
      'stopName': stopName,
    };
  }
}
