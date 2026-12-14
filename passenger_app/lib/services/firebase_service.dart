import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_application_3/data/local_storage.dart';
import '../models/passenger_model.dart';
import 'package:latlong2/latlong.dart';
import '../models/stop_model.dart';
import '../models/ticket_model.dart';

class FirebaseService {
  static final _db = FirebaseFirestore.instance;

  static Future<void> markAcknowledged(String ticketId) async {
    try {
      await _db.collection('passengers').doc(ticketId).set({
        'acknowledged': true,
      }, SetOptions(merge: true));
    } catch (e) {
      print('❌ Error updating Firebase: $e');
    }
  }

  static Future<List<Stop>> getRouteStops() async {
    final routeSnap = await _db.collection('routes').limit(1).get();

    if (routeSnap.docs.isEmpty) return [];

    final stopNumbers = List<int>.from(routeSnap.docs.first['stopNumbers']);

    final stopsSnap = await _db.collection('stops').get();

    final allStops =
        stopsSnap.docs.map((doc) => Stop.fromMap(doc.data())).toList();

    final routeStops =
        stopNumbers.map((num) {
          return allStops.firstWhere((s) => s.number == num);
        }).toList();

    return routeStops;
  }

  /// Returns the closest stop to [point], regardless of threshold.
  /// Prints a warning if closest stop is farther than [thresholdMeters].
  static Future<Stop?> getStopByLatLng(
    LatLng point, {
    double thresholdMeters = 200, // default threshold
  }) async {
    try {
      final snapshot = await _db.collection('stops').get();
      if (snapshot.docs.isEmpty) return null;

      final stops =
          snapshot.docs.map((doc) => Stop.fromMap(doc.data())).toList();
      final distance = const Distance();

      Stop? closestStop;
      double closestDistance = double.infinity;

      for (final stop in stops) {
        final stopLatLng = LatLng(stop.latitude, stop.longitude);
        final d = distance.as(LengthUnit.Meter, stopLatLng, point);

        print(
          '📏 Distance to ${stop.name} (Stop #${stop.number}): ${d.toStringAsFixed(2)} meters',
        );

        if (d < closestDistance) {
          closestDistance = d;
          closestStop = stop;
        }
      }

      if (closestStop == null) {
        print("⚠️ No stops found at all.");
        return null;
      }

      if (closestDistance > thresholdMeters) {
        print(
          "⚠️ No stop found within $thresholdMeters meters. Closest stop is at ${closestDistance.toStringAsFixed(2)} meters.",
        );
      }

      return closestStop;
    } catch (e) {
      print('❌ Error in getStopByLatLng: $e');
      return null;
    }
  }

  static Future<List<Stop>> getAllStops() async {
    final snapshot = await _db.collection('stops').get();
    return snapshot.docs.map((doc) => Stop.fromMap(doc.data())).toList();
  }

  static Future<void> savePassengerWithTicket(
    String ticketId,
    Passenger passenger,
    Ticket ticket,
  ) async {
    try {
      await _db.collection('passengers').doc(ticketId).set({
        'name': passenger.name,
        'age': passenger.age,
        'photoPath': passenger.photoPath,
        'destinationLat': ticket.destinationLat,
        'destinationLng': ticket.destinationLng,
        'stopName': ticket.stopName,
        'acknowledged': false,
        'timestamp': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      print('❌ Error saving passenger data: $e');
    }
  }

  static Future<bool> isAcknowledged(String ticketId) async {
    try {
      final doc = await _db.collection('passengers').doc(ticketId).get();
      if (doc.exists) {
        final data = doc.data();
        return data?['acknowledged'] == true;
      }
    } catch (e) {
      print("❌ Error checking acknowledgment: $e");
    }
    return false;
  }

  static Future<void> removePassenger() async {
    try {
      final passenger = await LocalStorage.getPassenger();

      if (passenger == null || passenger.ticketId == null) {
        print("🚫 No passenger info found locally");
        return;
      }

      await _db.collection('passengers').doc(passenger.ticketId).delete();
      print("✅ Passenger ${passenger.name} removed from Firebase");
    } catch (e) {
      print("❌ Error removing passenger: $e");
    }
  }
}
