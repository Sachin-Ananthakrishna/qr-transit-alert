import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'package:cloud_firestore/cloud_firestore.dart';

import '../services/theme_service.dart';
import '../services/firebase_service.dart';
import '../models/stop_model.dart';
import 'ticket_screen.dart';
import 'printer_screen.dart';
import 'passenger_screen.dart';
import 'add_stop_screen.dart';
import 'developer_info_screen.dart';
import '../services/background_notification_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late BackgroundNotificationService _backgroundNotificationService;
  List<Stop> routeStops = [];
  List<LatLng> routePoints = [];
  LatLng? currentLocation;
  Timer? locationTimer;
  StreamSubscription<QuerySnapshot>? passengerSub;
  Set<String> stopNamesWithPassengers = {};

  @override
  void initState() {
    super.initState();
    _backgroundNotificationService = BackgroundNotificationService();
    _backgroundNotificationService.start();
    loadMapData();
    startLiveLocationUpdates();
    startPassengerListener();
  }

  @override
  void dispose() {
    _backgroundNotificationService.stop();
    locationTimer?.cancel();
    passengerSub?.cancel();
    super.dispose();
  }

  Future<void> loadMapData() async {
    final stops = await FirebaseService().getAllStops();
    final stopMap = {for (var s in stops) s.number: s};

    final savedRoute = await FirebaseService().getSavedRouteStopNumbers();
    final route = savedRoute.map((n) => stopMap[n]).whereType<Stop>().toList();

    List<LatLng> routePolyline = [];

    for (int i = 0; i < route.length - 1; i++) {
      final segment = await fetchRouteSegment(
        LatLng(route[i].latitude, route[i].longitude),
        LatLng(route[i + 1].latitude, route[i + 1].longitude),
      );
      routePolyline.addAll(segment);
    }

    if (!mounted) return;
    setState(() {
      routeStops = route;
      routePoints = routePolyline;
    });
  }

  void startPassengerListener() {
    passengerSub = FirebaseFirestore.instance
        .collection('passengers')
        .snapshots()
        .listen((snapshot) {
          final names =
              snapshot.docs
                  .map((d) => d.data()['stopName']?.toString())
                  .whereType<String>()
                  .toSet();
          if (!mounted) return;
          setState(() {
            stopNamesWithPassengers = names;
          });
        });
  }

  void startLiveLocationUpdates() {
    updateCurrentLocation();
    locationTimer = Timer.periodic(const Duration(seconds: 5), (_) {
      updateCurrentLocation();
    });
  }

  Future<void> updateCurrentLocation() async {
    try {
      var perm = await Geolocator.checkPermission();
      if (perm == LocationPermission.denied) {
        perm = await Geolocator.requestPermission();
      }
      if (perm == LocationPermission.denied ||
          perm == LocationPermission.deniedForever)
        return;

      final pos = await Geolocator.getCurrentPosition();
      final updated = LatLng(pos.latitude, pos.longitude);
      if (mounted && updated != currentLocation) {
        setState(() => currentLocation = updated);
      }
    } catch (_) {
      // Fail silently
    }
  }

  Future<List<LatLng>> fetchRouteSegment(LatLng f, LatLng t) async {
    final url =
        'https://router.project-osrm.org/route/v1/driving/${f.longitude},${f.latitude};${t.longitude},${t.latitude}?overview=full&geometries=geojson';
    final res = await http.get(Uri.parse(url));
    if (res.statusCode == 200) {
      final data = json.decode(res.body);
      final coords = data['routes'][0]['geometry']['coordinates'] as List;
      return coords.map((c) => LatLng(c[1], c[0])).toList();
    }
    return [];
  }

  @override
  Widget build(BuildContext context) {
    final themeNotifier = Provider.of<ThemeNotifier>(context);
    final options = [
      _HomeOption(
        "Generate Ticket",
        Icons.confirmation_number,
        const TicketScreen(),
      ),
      _HomeOption("Printer Settings", Icons.print, const PrinterScreen()),
      _HomeOption("Passenger Status", Icons.people, const PassengerScreen()),
      _HomeOption("Add Stop", Icons.add_location, const AddStopScreen()),
      _HomeOption(
        "Developer Info",
        Icons.info_outline,
        const DeveloperScreen(),
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text("Bus Ticketing App"),
        actions: [
          Icon(themeNotifier.isDarkMode ? Icons.dark_mode : Icons.light_mode),
          Switch(
            value: themeNotifier.isDarkMode,
            onChanged: themeNotifier.toggleTheme,
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            ListView.builder(
              itemCount: options.length,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemBuilder: (context, i) {
                final o = options[i];
                return Card(
                  margin: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  child: ListTile(
                    leading: Icon(o.icon, size: 30),
                    title: Text(o.title),
                    trailing: const Icon(Icons.arrow_forward_ios),
                    onTap:
                        () => Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => o.screen),
                        ),
                  ),
                );
              },
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 250,
              child: FlutterMap(
                options: MapOptions(
                  center: currentLocation ?? const LatLng(13.06826, 74.99577),
                  zoom: 13,
                ),
                children: [
                  TileLayer(
                    urlTemplate:
                        'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                    userAgentPackageName: 'com.mite.ticket_track',
                  ),
                  if (routePoints.isNotEmpty)
                    PolylineLayer(
                      polylines: [
                        Polyline(
                          points: routePoints,
                          color: Colors.blue,
                          strokeWidth: 4,
                        ),
                      ],
                    ),
                  if (routeStops.isNotEmpty)
                    MarkerLayer(
                      markers:
                          routeStops.map((s) {
                            final hasPassenger = stopNamesWithPassengers
                                .contains(s.name);
                            return Marker(
                              point: LatLng(s.latitude, s.longitude),
                              width: 30,
                              height: 30,
                              child: Icon(
                                Icons.location_pin,
                                color: hasPassenger ? Colors.red : Colors.green,
                              ),
                            );
                          }).toList(),
                    ),
                  if (currentLocation != null)
                    MarkerLayer(
                      markers: [
                        Marker(
                          point: currentLocation!,
                          width: 30,
                          height: 30,
                          child: const Icon(
                            Icons.directions_bus,
                            color: Colors.blue,
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}

class _HomeOption {
  final String title;
  final IconData icon;
  final Widget screen;
  _HomeOption(this.title, this.icon, this.screen);
}
