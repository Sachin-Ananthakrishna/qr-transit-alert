import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';

class RouteService {
  static Future<List<LatLng>> getRoadRoute(LatLng start, LatLng end) async {
    final url = Uri.parse(
      'https://router.project-osrm.org/route/v1/driving/${start.longitude},${start.latitude};${end.longitude},${end.latitude}?overview=full&geometries=geojson',
    );

    final response = await http.get(url);

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final coords = data['routes'][0]['geometry']['coordinates'] as List;

      return coords.map<LatLng>((point) {
        return LatLng(point[1], point[0]); // [lng, lat] → [lat, lng]
      }).toList();
    } else {
      print("Failed to fetch OSRM route: ${response.statusCode}");
      return [start, end]; // fallback to straight line
    }
  }
}
