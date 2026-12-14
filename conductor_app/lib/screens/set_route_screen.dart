import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:http/http.dart' as http;
import '../models/stop_model.dart';
import '../services/firebase_service.dart';

class SetRouteScreen extends StatefulWidget {
  const SetRouteScreen({super.key});

  @override
  State<SetRouteScreen> createState() => _SetRouteScreenState();
}

class _SetRouteScreenState extends State<SetRouteScreen> {
  List<Stop> allStops = [];
  List<Stop> selectedStops = [];
  List<LatLng> routePoints = [];
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    loadInitialData();
  }

  Future<void> loadInitialData() async {
    final stops = await FirebaseService().getAllStops();
    if (!mounted) return;

    setState(() => allStops = stops);

    final savedStopNumbers = await FirebaseService().getSavedRouteStopNumbers();
    final stopMap = {for (var s in stops) s.number: s};
    final routeStops =
        savedStopNumbers.map((n) => stopMap[n]).whereType<Stop>().toList();

    if (routeStops.length >= 2) {
      setState(() {
        selectedStops = routeStops;
      });
      await drawRoute(); // draw saved route
    }
  }

  Future<List<LatLng>> fetchRoadSegment(LatLng start, LatLng end) async {
    final url =
        'https://router.project-osrm.org/route/v1/driving/${start.longitude},${start.latitude};${end.longitude},${end.latitude}?overview=full&geometries=geojson';
    final response = await http.get(Uri.parse(url));
    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      final coords = data['routes'][0]['geometry']['coordinates'] as List;
      return coords.map((c) => LatLng(c[1], c[0])).toList();
    } else {
      throw Exception('Failed to fetch route segment');
    }
  }

  Future<void> drawRoute() async {
    if (selectedStops.length < 2) {
      setState(() => routePoints.clear());
      return;
    }

    setState(() => isLoading = true);
    List<LatLng> allSegments = [];

    for (int i = 0; i < selectedStops.length - 1; i++) {
      final start = LatLng(
        selectedStops[i].latitude,
        selectedStops[i].longitude,
      );
      final end = LatLng(
        selectedStops[i + 1].latitude,
        selectedStops[i + 1].longitude,
      );
      try {
        final segment = await fetchRoadSegment(start, end);
        allSegments.addAll(segment);
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text('Error fetching segment: $e')));
        }
      }
    }

    if (mounted) {
      setState(() {
        routePoints = allSegments;
        isLoading = false;
      });
    }
  }

  Future<void> handleMarkerTap(Stop stop) async {
    if (selectedStops.contains(stop)) return;

    setState(() => selectedStops.add(stop));
    await drawRoute();
  }

  Future<void> handleSetRoute() async {
    if (selectedStops.length < 2) return;

    setState(() => isLoading = true);
    await FirebaseService().saveRoute(selectedStops);
    if (!mounted) return;

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text("Route saved to Firebase")));
    setState(() => isLoading = false);
  }

  void handleClearRoute() {
    setState(() {
      selectedStops.clear();
      routePoints.clear();
    });
    FirebaseService().clearSavedRoute();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Set Route on Map')),
      body: Column(
        children: [
          Expanded(
            child: FlutterMap(
              options: MapOptions(
                center:
                    allStops.isNotEmpty
                        ? LatLng(allStops[0].latitude, allStops[0].longitude)
                        : const LatLng(13.06826, 74.99577),
                zoom: 13,
              ),
              children: [
                TileLayer(
                  urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                  userAgentPackageName: 'com.mite.ticket_track',
                ),
                MarkerLayer(
                  markers:
                      allStops.map((stop) {
                        final latlng = LatLng(stop.latitude, stop.longitude);
                        final isSelected = selectedStops.contains(stop);

                        return Marker(
                          point: latlng,
                          width: 40,
                          height: 40,
                          child: GestureDetector(
                            onTap: () => handleMarkerTap(stop),
                            child: Icon(
                              Icons.location_pin,
                              color: isSelected ? Colors.green : Colors.red,
                              size: 36,
                            ),
                          ),
                        );
                      }).toList(),
                ),
                PolylineLayer(
                  polylines: [
                    Polyline(
                      points: routePoints,
                      strokeWidth: 4.0,
                      color: Colors.blue,
                    ),
                  ],
                ),
              ],
            ),
          ),
          if (isLoading)
            const Padding(
              padding: EdgeInsets.all(8),
              child: CircularProgressIndicator(),
            ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              ElevatedButton(
                onPressed: selectedStops.length >= 2 ? handleSetRoute : null,
                child: const Text('Set Route'),
              ),
              ElevatedButton(
                onPressed: handleClearRoute,
                child: const Text('Clear Route'),
              ),
            ],
          ),
          const SizedBox(height: 10),
        ],
      ),
    );
  }
}
