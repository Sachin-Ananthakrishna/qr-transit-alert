import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class MapPickerScreen extends StatefulWidget {
  const MapPickerScreen({super.key});

  @override
  State<MapPickerScreen> createState() => _MapPickerScreenState();
}

class _MapPickerScreenState extends State<MapPickerScreen> {
  LatLng? _selectedLocation;
  final LatLng _initialCenter = LatLng(13.06826, 74.99577);
  List<LatLng> _existingStops = [];

  @override
  void initState() {
    super.initState();
    _loadExistingStops();
  }

  Future<void> _loadExistingStops() async {
    final snapshot = await FirebaseFirestore.instance.collection('stops').get();
    final List<LatLng> stops =
        snapshot.docs.map((doc) {
          final data = doc.data();
          return LatLng(
            (data['latitude'] ?? 0.0).toDouble(),
            (data['longitude'] ?? 0.0).toDouble(),
          );
        }).toList();

    setState(() {
      _existingStops = stops;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Pick Location")),
      body: FlutterMap(
        options: MapOptions(
          center: _initialCenter,
          zoom: 13,
          onTap: (tapPosition, point) {
            setState(() {
              _selectedLocation = point;
            });
          },
        ),
        children: [
          TileLayer(
            urlTemplate: "https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png",
            subdomains: const ['a', 'b', 'c'],
            userAgentPackageName: 'com.mite.ticket_track',
          ),

          // Show existing stop markers (green)
          MarkerLayer(
            markers:
                _existingStops
                    .map(
                      (stop) => Marker(
                        point: stop,
                        width: 30,
                        height: 30,
                        child: const Icon(
                          Icons.location_on,
                          color: Colors.green,
                        ),
                      ),
                    )
                    .toList(),
          ),

          // Show selected location (red)
          if (_selectedLocation != null)
            MarkerLayer(
              markers: [
                Marker(
                  width: 40,
                  height: 40,
                  point: _selectedLocation!,
                  child: const Icon(
                    Icons.location_pin,
                    size: 40,
                    color: Colors.red,
                  ),
                ),
              ],
            ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed:
            _selectedLocation == null
                ? null
                : () {
                  Navigator.pop(context, _selectedLocation);
                },
        label: const Text('Confirm Location'),
        icon: const Icon(Icons.check),
      ),
    );
  }
}
