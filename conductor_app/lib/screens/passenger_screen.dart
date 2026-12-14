import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../services/firebase_service.dart';

class PassengerScreen extends StatelessWidget {
  const PassengerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Passengers on Board")),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection('passengers').snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return const Center(child: Text("Error loading passengers"));
          }

          final docs = snapshot.data?.docs ?? [];

          if (docs.isEmpty) {
            return const Center(child: Text("No passengers on board"));
          }

          // Parse passengers
          final passengers =
              docs.map((doc) {
                final data = doc.data() as Map<String, dynamic>;
                return {
                  'id': doc.id,
                  'name': data['name'] ?? 'Unnamed',
                  'stopName': data['stopName'] ?? 'Unknown',
                };
              }).toList();

          // Group by stopName
          final Map<String, List<Map<String, dynamic>>> grouped = {};
          for (var p in passengers) {
            final stop = p['stopName']!;
            grouped.putIfAbsent(stop, () => []).add(p);
          }

          final sortedStops = grouped.keys.toList()..sort();

          return ListView.builder(
            itemCount: sortedStops.length,
            itemBuilder: (context, index) {
              final stop = sortedStops[index];
              final stopPassengers = grouped[stop]!;

              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                elevation: 3,
                child: Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Stop: $stop',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 10),
                      ...stopPassengers.map((p) {
                        return ListTile(
                          title: Text(p['name']),
                          trailing: IconButton(
                            icon: const Icon(Icons.delete, color: Colors.red),
                            onPressed:
                                () => _deletePassenger(
                                  context,
                                  p['id'],
                                  p['name'],
                                ),
                          ),
                        );
                      }),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  void _deletePassenger(BuildContext context, String id, String name) async {
    try {
      await FirebaseService().deletePassenger(id);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('$name deleted')));
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Failed to delete passenger: $e')));
    }
  }
}
