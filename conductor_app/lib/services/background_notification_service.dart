import 'dart:async';
import 'package:geolocator/geolocator.dart';
import 'package:awesome_notifications/awesome_notifications.dart';
import 'package:latlong2/latlong.dart';
import 'firebase_service.dart';
import '../models/stop_model.dart';
import '../models/passenger_model.dart';

class BackgroundNotificationService {
  Timer? _timer;

  void start() {
    print("🔔 Starting BackgroundNotificationService");
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 10), (_) => _checkStops());
  }

  void stop() {
    print("🔔 Stopping BackgroundNotificationService");
    _timer?.cancel();
  }

  Future<void> _checkStops() async {
    print("🔔 Checking stops for passengers...");
    try {
      final position = await Geolocator.getCurrentPosition();
      final LatLng busLocation = LatLng(position.latitude, position.longitude);

      final passengers = await FirebaseService().getAllPassengersOnce();
      final stops = await FirebaseService().getAllStops();

      print('Passengers: ${passengers.length}, Stops: ${stops.length}');

      for (final stop in stops) {
        final distance = Distance().as(
          LengthUnit.Meter,
          busLocation,
          LatLng(stop.latitude, stop.longitude),
        );

        final hasPassenger = passengers.any(
          (p) =>
              p.stopName.trim().toLowerCase() == stop.name.trim().toLowerCase(),
        );

        print(
          'Stop: ${stop.name}, Distance: ${distance.toStringAsFixed(2)}, HasPassenger: $hasPassenger',
        );

        if (distance < 1000 && hasPassenger) {
          print('🔔 Triggering notification for stop: ${stop.name}');
          _showNotification(stop.name);
          break; // only one alert per cycle
        }
      }
    } catch (e) {
      print("❌ Error in _checkStops: $e");
    }
  }

  void _showNotification(String stopName) {
    AwesomeNotifications().createNotification(
      content: NotificationContent(
        id: DateTime.now().millisecondsSinceEpoch.remainder(100000),
        channelKey: 'passenger_alerts',
        title: 'Passenger Stop Reached',
        body: 'You have passengers to get down at "$stopName"',
        notificationLayout: NotificationLayout.Default,
      ),
    );
  }
}
