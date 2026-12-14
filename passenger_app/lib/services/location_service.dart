import 'dart:async';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';

class LocationService {
  static Timer? _timer;

  /// Start periodic location updates every [intervalSeconds]
  static Future<void> listenToLocation(
    Function(LatLng) onUpdate, {
    int intervalSeconds = 2,
  }) async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      print("⚠️ Location services disabled.");
      await Geolocator.openLocationSettings();
      return;
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      print("❌ Location permission denied.");
      return;
    }

    // Cancel any existing timer
    _timer?.cancel();

    // Start periodic updates
    _timer = Timer.periodic(Duration(seconds: intervalSeconds), (_) async {
      try {
        final position = await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.high,
        );
        final latLng = LatLng(position.latitude, position.longitude);
        onUpdate(latLng);
      } catch (e) {
        print("❌ Error getting location during listen: $e");
      }
    });
  }

  /// Stop the periodic location updates
  static void stop() {
    _timer?.cancel();
    _timer = null;
    print("🛑 Location updates stopped.");
  }

  /// Calculate distance between two LatLng points (in meters)
  static double getDistance(LatLng from, LatLng to) {
    final Distance distance = const Distance();
    return distance(from, to);
  }

  /// Get current location with permission checks
  static Future<LatLng?> getCurrentLocation() async {
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        print("❌ Location services are disabled.");
        await Geolocator.openLocationSettings();
        return null;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        print("❌ Location permission denied.");
        return null;
      }

      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );
      return LatLng(position.latitude, position.longitude);
    } catch (e) {
      print("❌ Error getting location: $e");
      return null;
    }
  }
}
