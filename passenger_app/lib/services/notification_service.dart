import 'dart:async';
import 'dart:ui';

import 'package:awesome_notifications/awesome_notifications.dart';

import '../services/journey_service.dart'; // ✅ Use shared journey cleanup logic

class NotificationService {
  static const _channelKey = 'bus_reminder_channel';
  static Timer? _reminderTimer;

  /// Initialize Awesome Notifications and listen for actions
  static Future<void> init() async {
    await AwesomeNotifications().initialize(null, [
      NotificationChannel(
        channelKey: _channelKey,
        channelName: 'Bus Stop Alerts',
        channelDescription: 'Notifies when you are near your stop',
        defaultColor: const Color(0xFF2196F3),
        ledColor: const Color(0xFFFFFFFF),
        playSound: true,
        enableVibration: true,
        importance: NotificationImportance.High,
        locked: false,
      ),
    ], debug: true);

    AwesomeNotifications().setListeners(
      onActionReceivedMethod: _onNotificationAction,
    );
  }

  /// Handle 'OK' button in notifications
  static Future<void> _onNotificationAction(
    ReceivedAction receivedAction,
  ) async {
    if (receivedAction.buttonKeyPressed == 'OK_BUTTON') {
      print("🟢 OK button tapped from notification");

      await cancelRepeating(); // Cancel reminders
      await JourneyService.endJourney(); // ✅ Use shared cleanup logic

      // Optionally: bring app to foreground if needed (platform dependent)
      // This usually happens by default with ActionType.Default
    }
  }

  /// Show one-time bus alert
  static Future<void> showOneTimeNotification(String message) async {
    await AwesomeNotifications().createNotification(
      content: NotificationContent(
        id: DateTime.now().millisecondsSinceEpoch.remainder(100000),
        channelKey: _channelKey,
        title: '🚍 Bus Alert',
        body: message,
        notificationLayout: NotificationLayout.Default,
        wakeUpScreen: true,
        autoDismissible: true,
      ),
      actionButtons: [
        NotificationActionButton(
          key: 'OK_BUTTON',
          label: 'OK',
          actionType: ActionType.Default, // Brings app to foreground
          showInCompactView: true,
        ),
      ],
    );
  }

  /// Show reminder every [intervalSeconds] until acknowledged
  static Future<void> startRepeatingReminder(
    String message, {
    int intervalSeconds = 10,
  }) async {
    _reminderTimer?.cancel();

    _reminderTimer = Timer.periodic(Duration(seconds: intervalSeconds), (
      _,
    ) async {
      await AwesomeNotifications().createNotification(
        content: NotificationContent(
          id: DateTime.now().millisecondsSinceEpoch.remainder(100000),
          channelKey: _channelKey,
          title: '⏰ Reminder!',
          body: message,
          wakeUpScreen: true,
          autoDismissible: true,
          notificationLayout: NotificationLayout.Default,
        ),
        actionButtons: [
          NotificationActionButton(
            key: 'OK_BUTTON',
            label: 'OK',
            actionType: ActionType.Default,
            showInCompactView: true,
          ),
        ],
      );
    });

    print("🔁 Repeating reminder started every $intervalSeconds seconds.");
  }

  /// Stop repeating reminders and clear all notifications
  static Future<void> cancelRepeating() async {
    _reminderTimer?.cancel();
    _reminderTimer = null;

    await AwesomeNotifications().cancelAll();
    print("🛑 Repeating reminders cancelled.");
  }
}
