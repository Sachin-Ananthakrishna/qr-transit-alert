import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/passenger_model.dart';
import '../models/stop_model.dart';

class FirebaseService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Add a new passenger entry
  Future<void> addPassenger(Passenger passenger) async {
    await _firestore.collection('passengers').add(passenger.toMap());
  }

  // Listen to passengers collection
  Stream<List<Passenger>> getPassengersStream() {
    return _firestore.collection('passengers').snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        return Passenger.fromFirestore(doc);
      }).toList();
    });
  }

  // Update passenger status (missed exit or not)
  Future<void> updatePassengerStatus(String id, bool isMissed) async {
    await _firestore.collection('passengers').doc(id).update({
      'missed': isMissed,
    });
  }

  // Add or update a stop
  Future<void> addStop(Stop stop) async {
    await _firestore
        .collection('stops')
        .doc(stop.number.toString())
        .set(stop.toMap());
  }

  // Get all stops as number -> name map
  Future<Map<int, String>> getStopsMap() async {
    final snapshot = await _firestore.collection('stops').get();
    Map<int, String> stops = {};
    for (var doc in snapshot.docs) {
      int num = int.parse(doc.id);
      String name = doc.data()['name'] ?? 'Unknown';
      stops[num] = name;
    }
    return stops;
  }

  // Get a single stop by stop number
  Future<Stop?> getStopByNumber(int stopNumber) async {
    final doc =
        await _firestore.collection('stops').doc(stopNumber.toString()).get();
    if (!doc.exists) return null;

    final data = doc.data()!;
    return Stop(
      id: doc.id,
      name: data['name'] ?? '',
      number: stopNumber,
      latitude: (data['latitude'] ?? 0.0).toDouble(),
      longitude: (data['longitude'] ?? 0.0).toDouble(),
    );
  }

  // Get all stops as List<Stop>
  Future<List<Stop>> getAllStops() async {
    final snapshot = await _firestore.collection('stops').get();
    return snapshot.docs.map((doc) {
      final data = doc.data();
      return Stop(
        id: doc.id,
        name: data['name'] ?? '',
        number: data['number'] ?? 0,
        latitude: (data['latitude'] ?? 0.0).toDouble(),
        longitude: (data['longitude'] ?? 0.0).toDouble(),
      );
    }).toList();
  }

  // Save or replace the only route in 'routes' collection
  Future<void> saveRoute(List<Stop> stops) async {
    final stopNumbers = stops.map((s) => s.number).toList();

    // Delete old route
    final existing = await _firestore.collection('routes').get();
    for (var doc in existing.docs) {
      await doc.reference.delete();
    }

    // Add new one
    await _firestore.collection('routes').add({
      'name': 'Route',
      'stopNumbers': stopNumbers,
      'timestamp': FieldValue.serverTimestamp(),
    });
  }

  // Fetch stop numbers of the saved route
  Future<List<int>> getSavedRouteStopNumbers() async {
    final snapshot =
        await _firestore
            .collection('routes')
            .orderBy('timestamp', descending: true)
            .limit(1)
            .get();

    if (snapshot.docs.isEmpty) return [];

    return List<int>.from(snapshot.docs.first['stopNumbers'] ?? []);
  }

  Future<void> clearSavedRoute() async {
    final routes = await _firestore.collection('routes').get();
    for (var doc in routes.docs) {
      await doc.reference.delete(); // always only 1 document anyway
    }
  }

  Future<void> deleteRoute() async {
    final qs = await _firestore.collection('routes').get();
    for (var doc in qs.docs) {
      await doc.reference.delete();
    }
  }

  Future<void> deletePassenger(String id) async =>
      await _firestore.collection('passengers').doc(id).delete();

  Future<void> markStopPassed(int stopNumber) async => await _firestore
      .collection('stops')
      .doc(stopNumber.toString())
      .update({'passed': true});

  Future<List<Passenger>> getAllPassengersOnce() async {
    final snapshot = await _firestore.collection('passengers').get();
    return snapshot.docs.map((doc) => Passenger.fromFirestore(doc)).toList();
  }
}
