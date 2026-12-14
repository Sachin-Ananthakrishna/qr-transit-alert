import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../models/ticket_model.dart';
import '../models/passenger_model.dart';
import '../models/history_model.dart';
import '../models/stop_model.dart';
import '../data/local_storage.dart';
import '../services/firebase_service.dart';
import '../services/foreground_service.dart';
import 'home_screen.dart';

class ScanTicketScreen extends StatefulWidget {
  const ScanTicketScreen({super.key});

  @override
  State<ScanTicketScreen> createState() => _ScanTicketScreenState();
}

class _ScanTicketScreenState extends State<ScanTicketScreen> {
  Ticket? scannedTicket;
  bool scanned = false;

  LatLng? _originLatLng;
  LatLng? _destinationLatLng;

  void _onQRCodeScanned(BarcodeCapture capture) async {
    if (scanned) return;

    try {
      if (capture.barcodes.isEmpty) {
        print("⚠️ No barcodes detected.");
        return;
      }

      final raw = capture.barcodes.first.rawValue;
      if (raw == null) return;

      final uri = Uri.parse(raw);
      if (!uri.queryParameters.containsKey('destination') ||
          !uri.queryParameters.containsKey('origin')) {
        throw Exception("Invalid QR URL - missing origin or destination");
      }

      // Parse origin
      final origin = uri.queryParameters['origin']!;
      final originParts = origin.split(',');
      if (originParts.length != 2) throw Exception("Invalid origin format");
      final originLat = double.parse(originParts[0]);
      final originLng = double.parse(originParts[1]);
      final originLatLng = LatLng(originLat, originLng);

      // Parse destination
      final destination = uri.queryParameters['destination']!;
      final parts = destination.split(',');
      if (parts.length != 2) throw Exception("Invalid destination format");
      final destLat = double.parse(parts[0]);
      final destLng = double.parse(parts[1]);

      // Get stop name by lat/lng
      final stop = await FirebaseService.getStopByLatLng(
        LatLng(destLat, destLng),
      );
      final stopName = stop?.name ?? "Unknown Stop";

      final ticketId = DateTime.now().millisecondsSinceEpoch.toString();

      final ticket = Ticket(
        destinationLat: destLat,
        destinationLng: destLng,
        stopName: stopName,
        ticketId: ticketId,
      );

      await LocalStorage.saveTicket(ticket);
      await LocalStorage.clearJourneyFlag();

      if (!mounted) return;
      setState(() {
        scannedTicket = ticket;
        scanned = true;
        _originLatLng = originLatLng;
        _destinationLatLng = LatLng(destLat, destLng);
      });
    } catch (e) {
      print("❌ Error while scanning: $e");
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Invalid QR Code")));
    }
  }

  void _finishAndGoHome() async {
    final passenger = await LocalStorage.getPassenger();
    final ticket = scannedTicket;

    if (passenger != null && ticket != null) {
      final updatedPassenger = Passenger(
        ticketId: ticket.ticketId,
        name: passenger.name,
        age: passenger.age,
        photoPath: passenger.photoPath,
        stopName: ticket.stopName,
        destinationLat: ticket.destinationLat,
        destinationLng: ticket.destinationLng,
      );

      await FirebaseService.savePassengerWithTicket(
        ticket.ticketId,
        updatedPassenger,
        ticket,
      );

      await LocalStorage.savePassenger(updatedPassenger);

      if (_originLatLng == null) {
        print("Origin LatLng unknown. Cannot add travel history.");
      } else {
        final originStop = await FirebaseService.getStopByLatLng(
          _originLatLng!,
        );
        final fromStopName = originStop?.name ?? "Unknown";

        final travelEntry = TravelHistoryEntry(
          fromStopName: fromStopName,
          toStopName: ticket.stopName,
          dateTime: DateTime.now(),
        );

        await LocalStorage.addTravelHistoryEntry(travelEntry);
      }

      // Start location tracking for proximity notification
      await ForegroundService.start();
    }

    if (!mounted) return;

    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const HomeScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async => !scanned,
      child: Scaffold(
        appBar: AppBar(title: const Text('Scan Your Ticket')),
        body: Column(
          children: [
            Expanded(
              flex: 3,
              child: MobileScanner(
                controller: MobileScannerController(
                  facing: CameraFacing.back,
                  detectionSpeed: DetectionSpeed.normal,
                ),
                onDetect: _onQRCodeScanned,
              ),
            ),
            Expanded(
              flex: 2,
              child: Center(
                child:
                    scannedTicket == null
                        ? const Text('Scan QR to continue...')
                        : Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text("Destination: ${scannedTicket!.stopName}"),
                            Text(
                              "LatLng: ${scannedTicket!.destinationLat}, ${scannedTicket!.destinationLng}",
                            ),
                            const SizedBox(height: 20),
                            ElevatedButton(
                              onPressed: _finishAndGoHome,
                              child: const Text("Enter"),
                            ),
                          ],
                        ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
