import 'dart:convert';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';
import '../models/stop_model.dart';
import '../services/location_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class TicketService {
  static Future<String> getBusName() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('busName') ?? "MITE Express";
  }

  static Future<String> getBusNumber() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('busNumber') ?? "KA-19-AA-1234";
  }

  static Future<double> getRatePerKm() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getDouble('ratePerKm') ?? 2.0;
  }

  /// Fare calculation using real route distance from OSRM
  static Future<int> calculateFare(Stop from, Stop to, double ratePerKm) async {
    final url = Uri.parse(
      "https://api.openrouteservice.org/v2/directions/driving-car",
    );

    final body = json.encode({
      "coordinates": [
        [from.longitude, from.latitude],
        [to.longitude, to.latitude],
      ],
    });

    final response = await http.post(
      url,
      headers: {
        "Authorization":
            "eyJvcmciOiI1YjNjZTM1OTc4NTExMTAwMDFjZjYyNDgiLCJpZCI6IjY4ODRjOGRhZDNiZTRmYzE5Y2RmYmJhNDU4MGM0NGE2IiwiaCI6Im11cm11cjY0In0=", // replace with your key
        "Content-Type": "application/json",
      },
      body: body,
    );

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      final distanceMeters = data['routes'][0]['summary']['distance'];
      final distanceKm = distanceMeters / 1000.0;
      return (distanceKm * ratePerKm).round();
    } else {
      print("ORS ERROR: ${response.body}");
      throw Exception("Failed to fetch ORS route");
    }
  }

  /// Generate QR code data with origin and destination
  static Future<String> generateQRData({
    required String passengerId,
    required double destLat,
    required double destLng,
  }) async {
    final currentLocation = await LocationService.getCurrentLocation();

    final firebaseLink =
        "https://your-app.firebaseio.com/passengers/$passengerId.json";

    final mapsLink =
        "https://www.google.com/maps/dir/?api=1"
        "&origin=${currentLocation.latitude},${currentLocation.longitude}"
        "&destination=$destLat,$destLng"
        "&travelmode=driving";

    return '''
PassengerID: $passengerId
Track: $firebaseLink
Map: $mapsLink
''';
  }

  /// Generate a unique ticket ID
  static String generateTicketId() {
    return const Uuid().v4();
  }

  /// Format current date and time
  static String getFormattedDateTime() {
    return DateFormat('dd/MM/yyyy hh:mm a').format(DateTime.now());
  }
}
