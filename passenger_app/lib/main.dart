import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_application_3/services/notification_service.dart';
import 'package:overlay_support/overlay_support.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';
import 'package:awesome_notifications/awesome_notifications.dart';

import 'screens/home_screen.dart';
import 'screens/profile_screen.dart';
import 'data/local_storage.dart';
import 'services/firebase_service.dart';
import 'services/foreground_service.dart';
import 'utils/theme_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Firebase
  await Firebase.initializeApp();

  // Initialize local notifications
  await NotificationService.init();

  // Request permissions
  await _requestPermissions();

  // Listen for notification actions
  AwesomeNotifications().setListeners(
    onActionReceivedMethod: _onActionReceived,
  );

  // Load passenger info
  final passenger = await LocalStorage.getPassenger();

  // Launch app
  runApp(
    OverlaySupport.global(
      child: ChangeNotifierProvider(
        create: (_) => ThemeProvider(),
        child: MyApp(showProfile: passenger == null),
      ),
    ),
  );
}

/// Notification button handler (e.g., OK button from alert)
Future<void> _onActionReceived(ReceivedAction action) async {
  if (action.buttonKeyPressed == 'OK_BUTTON') {
    debugPrint("✅ OK button pressed from notification");

    // Clear passenger from Firebase
    await FirebaseService.removePassenger();

    // Clear ticket locally
    await LocalStorage.clearTicket();

    // Cancel repeating alerts
    await NotificationService.cancelRepeating();

    // Stop background tracking
    await ForegroundService.stop();

    // Optional feedback
    AwesomeNotifications().createNotification(
      content: NotificationContent(
        id: 999,
        channelKey: 'bus_reminder_channel',
        title: 'Journey Ended',
        body: 'You have been marked as exited from the bus.',
      ),
    );
  }
}

/// Ask user for required permissions
Future<void> _requestPermissions() async {
  // Location
  if (!await Permission.location.isGranted) {
    await Permission.location.request();
  }

  // Notifications
  if (!await Permission.notification.isGranted) {
    await Permission.notification.request();
  }
}

/// Root of app with optional profile flow
class MyApp extends StatelessWidget {
  final bool showProfile;

  const MyApp({super.key, required this.showProfile});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Passenger App',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.light(),
      darkTheme: ThemeData.dark(),
      themeMode: Provider.of<ThemeProvider>(context).themeMode,
      home: showProfile ? const ProfileScreen() : const HomeScreen(),
    );
  }
}
