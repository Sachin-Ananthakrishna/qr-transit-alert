import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';

class TicketDisplay extends StatelessWidget {
  final String fromStop;
  final String toStop;
  final String seatNumber;
  final String busName;
  final String busNumber;
  final double fare;
  final DateTime dateTime;
  final String qrData;
  final VoidCallback onPrint;

  const TicketDisplay({
    super.key,
    required this.fromStop,
    required this.toStop,
    required this.seatNumber,
    required this.busName,
    required this.busNumber,
    required this.fare,
    required this.dateTime,
    required this.qrData,
    required this.onPrint,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.all(16),
      elevation: 8,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Text(
              busName,
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            Text(
              busNumber,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.location_on),
              title: Text('From: $fromStop'),
            ),
            ListTile(
              leading: const Icon(Icons.flag),
              title: Text('To: $toStop'),
            ),
            ListTile(
              leading: const Icon(Icons.event_seat),
              title: Text('Seat No: $seatNumber'),
            ),
            ListTile(
              leading: const Icon(Icons.attach_money),
              title: Text('Fare: ₹${fare.toStringAsFixed(2)}'),
            ),
            ListTile(
              leading: const Icon(Icons.access_time),
              title: Text('Date & Time: ${dateTime.toLocal()}'),
            ),
            const SizedBox(height: 16),
            QrImageView(data: qrData, version: QrVersions.auto, size: 200),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: onPrint,
              icon: const Icon(Icons.print),
              label: const Text('Print Ticket'),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 12,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
