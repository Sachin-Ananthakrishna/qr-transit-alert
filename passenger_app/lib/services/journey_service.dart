import 'package:flutter_application_3/data/local_storage.dart';
import 'firebase_service.dart';
import 'foreground_service.dart';
import 'journey_notifier.dart';

class JourneyService {
  static Future<void> endJourney() async {
    print("🛑 Ending journey...");
    await FirebaseService.removePassenger();
    await LocalStorage.clearTicket();
    await ForegroundService.stop();
    await LocalStorage.markJourneyEnded(); // ✅ Mark as ended
    JourneyNotifier.notifyReset();
  }
}
