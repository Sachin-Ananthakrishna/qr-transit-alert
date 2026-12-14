import 'package:flutter/material.dart';
import '../models/ticket_model.dart';

class TicketDisplay extends StatelessWidget {
  final Ticket ticket;

  const TicketDisplay({super.key, required this.ticket});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.all(12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "🎫 Digital Ticket",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const Divider(height: 20, thickness: 1.2),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  "Stop Name:",
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                Text(ticket.stopName),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  "Destination:",
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                Text(
                  "${ticket.destinationLat.toStringAsFixed(5)}, ${ticket.destinationLng.toStringAsFixed(5)}",
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  "Ticket ID:",
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                Text(ticket.ticketId),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
