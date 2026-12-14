import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../models/stop_model.dart';
import '../services/route_service.dart';

class MapView extends StatefulWidget {
  final LatLng currentLocation;
  final LatLng destination;
  final List<Stop> routeStops; // green route - passenger
  final List<Stop> fullRouteStops; // red route - full bus route

  const MapView({
    super.key,
    required this.currentLocation,
    required this.destination,
    required this.routeStops,
    required this.fullRouteStops,
  });

  @override
  State<MapView> createState() => _MapViewState();
}

class _MapViewState extends State<MapView> {
  List<LatLng> busRoutePoints = [];
  List<LatLng> passengerRoute = [];

  @override
  void initState() {
    super.initState();
    _drawBusRoute();
    _drawPassengerRoute();
  }

  @override
  void didUpdateWidget(covariant MapView oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.fullRouteStops != widget.fullRouteStops) {
      _drawBusRoute();
    }

    if (oldWidget.currentLocation != widget.currentLocation ||
        oldWidget.destination != widget.destination) {
      _drawPassengerRoute();
    }
  }

  Future<void> _drawBusRoute() async {
    if (widget.fullRouteStops.length < 2) {
      setState(() => busRoutePoints = []);
      return;
    }

    List<LatLng> polyline = [];

    for (int i = 0; i < widget.fullRouteStops.length - 1; i++) {
      final start = LatLng(
        widget.fullRouteStops[i].latitude,
        widget.fullRouteStops[i].longitude,
      );
      final end = LatLng(
        widget.fullRouteStops[i + 1].latitude,
        widget.fullRouteStops[i + 1].longitude,
      );

      final segment = await RouteService.getRoadRoute(start, end);
      polyline.addAll(segment);
    }

    if (mounted) {
      setState(() => busRoutePoints = polyline);
    }
  }

  Future<void> _drawPassengerRoute() async {
    if (widget.currentLocation == widget.destination) {
      setState(() => passengerRoute = []);
      return;
    }

    final segment = await RouteService.getRoadRoute(
      widget.currentLocation,
      widget.destination,
    );

    if (mounted) {
      setState(() => passengerRoute = segment);
    }
  }

  @override
  Widget build(BuildContext context) {
    return FlutterMap(
      options: MapOptions(
        initialCenter: widget.currentLocation,
        initialZoom: 14,
      ),
      children: [
        TileLayer(
          urlTemplate: "https://tile.openstreetmap.org/{z}/{x}/{y}.png",
          userAgentPackageName: 'com.mite.deep_sleep',
        ),
        MarkerLayer(
          markers: [
            Marker(
              point: widget.currentLocation,
              width: 50,
              height: 50,
              child: const Icon(
                Icons.person_pin_circle,
                size: 40,
                color: Colors.blue,
              ),
            ),
            if (widget.destination != widget.currentLocation)
              Marker(
                point: widget.destination,
                width: 50,
                height: 50,
                child: const Icon(Icons.flag, size: 40, color: Colors.red),
              ),
          ],
        ),
        if (busRoutePoints.isNotEmpty)
          PolylineLayer(
            polylines: [
              Polyline(
                points: busRoutePoints,
                color: Colors.red,
                strokeWidth: 4.0,
              ),
            ],
          ),
        if (passengerRoute.isNotEmpty)
          PolylineLayer(
            polylines: [
              Polyline(
                points: passengerRoute,
                color: Colors.green,
                strokeWidth: 4.0,
              ),
            ],
          ),
      ],
    );
  }
}
