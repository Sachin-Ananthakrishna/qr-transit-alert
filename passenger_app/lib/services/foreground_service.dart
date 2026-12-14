import 'dart:async';
import 'dart:ui';
import 'dart:isolate';

import 'package:flutter_foreground_task/flutter_foreground_task.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';

import '../models/ticket_model.dart';
import '../data/local_storage.dart';
import 'firebase_service.dart';
import 'notification_service.dart';

/// Task handler that runs in foreground service isolate
class LocationTaskHandler extends TaskHandler {
  Ticket? _ticket;
  bool _notified1km = false;
  bool _startedReminders = false;
  bool _notified500m = false;

  @override
  Future<void> onStart(DateTime timestamp, SendPort? sendPort) async {
    _ticket = await LocalStorage.getTicket();
    _notified1km = false;
    _startedReminders = false;
    _notified500m = false;
  }

  @override
  Future<void> onRepeatEvent(DateTime timestamp, SendPort? sendPort) async {
    if (_ticket == null) return;

    try {
      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      final currentLatLng = LatLng(position.latitude, position.longitude);
      final destLatLng = LatLng(
        _ticket!.destinationLat,
        _ticket!.destinationLng,
      );
      final distance = Distance().as(
        LengthUnit.Meter,
        currentLatLng,
        destLatLng,
      );

      // When within 1 km, show initial alert once, then start reminders
      if (distance <= 1000 && !_notified1km) {
        _notified1km = true;

        // Show initial bus alert notification
        await NotificationService.showOneTimeNotification(
          "You're near your stop!",
        );

        // Start repeating reminders after a short delay
        Future.delayed(const Duration(seconds: 1), () async {
          if (!_startedReminders) {
            _startedReminders = true;
            await NotificationService.startRepeatingReminder(
              "You're near your stop!",
              intervalSeconds: 10,
            );
          }
        });
      }
    } catch (e) {
      print("📍 Foreground location error: $e");
    }
  }

  @override
  Future<void> onDestroy(DateTime timestamp, SendPort? sendPort) async {
    await NotificationService.cancelRepeating();
  }

  @override
  void onButtonPressed(String id) async {
    if (id == 'ok') {
      print("🛑 Notification 'End Journey' pressed");

      await FirebaseService.removePassenger();
      await LocalStorage.clearTicket();
      await FlutterForegroundTask.stopService();

      print("✅ End journey via notification button");
    }
  }

  @override
  void onNotificationPressed() {
    // Optional: Handle tap on notification (e.g., bring app to front)
  }
}

/// Manages foreground task lifecycle
class ForegroundService {
  /// Start foreground service with location tracking
  static Future<void> start() async {
    FlutterForegroundTask.init(
      androidNotificationOptions: AndroidNotificationOptions(
        channelId: 'location_channel',
        channelName: 'Foreground Location Tracking',
        channelDescription: 'Tracks location in foreground',
        channelImportance: NotificationChannelImportance.HIGH,
        priority: NotificationPriority.HIGH,
        iconData: const NotificationIconData(
          resType: ResourceType.mipmap,
          resPrefix: ResourcePrefix.ic,
          name: 'launcher', // Ensure 'ic_launcher' exists
        ),
        buttons: [NotificationButton(id: 'ok', text: 'End Journey')],
      ),
      iosNotificationOptions: const IOSNotificationOptions(),
      foregroundTaskOptions: const ForegroundTaskOptions(
        interval: 5000, // 5 seconds
        isOnceEvent: false,
        autoRunOnBoot: false,
        allowWakeLock: true,
        allowWifiLock: true,
      ),
    );

    await FlutterForegroundTask.startService(
      notificationTitle: 'Bus Reminder Active',
      notificationText: 'Tracking your stop distance...',
      callback: startCallback,
    );
  }

  /// Stop foreground service
  static Future<void> stop() async {
    await FlutterForegroundTask.stopService();
  }
}

/// This links the isolate to the task handler
@pragma('vm:entry-point')
void startCallback() {
  FlutterForegroundTask.setTaskHandler(LocationTaskHandler());
}
