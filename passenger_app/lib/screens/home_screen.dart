import 'dart:async';

import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';

import '../utils/theme_provider.dart';
import 'scan_ticket_screen.dart';
import 'profile_screen.dart';
import 'developer_screen.dart';
import '../services/location_service.dart';
import '../services/firebase_service.dart';
import '../data/local_storage.dart';
import '../models/ticket_model.dart';
import '../models/stop_model.dart';
import '../widgets/map_view.dart';
import '../widgets/ticket_display.dart';
import '../services/foreground_service.dart';
import '../services/journey_service.dart';
import '../services/journey_notifier.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with WidgetsBindingObserver {
  Ticket? ticket;
  LatLng? _currentLocation;
  Stop? destinationStop;
  List<Stop> routeStops = [];
  List<Stop> fullRouteStops = [];
  bool hasActiveTicket = false;
  bool loading = true;

  Timer? _journeyCheckTimer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    JourneyNotifier.addListener(_onJourneyEnded);
    _loadInitialData();

    // Periodically check journey ended status every 5 seconds
    _journeyCheckTimer = Timer.periodic(const Duration(seconds: 2), (_) async {
      final isEnded = await LocalStorage.isJourneyEnded();
      if (isEnded && hasActiveTicket) {
        print("🕵️‍♂️ Detected journey ended via periodic check");
        _onJourneyEnded();
      }
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    JourneyNotifier.removeListener(_onJourneyEnded);
    _journeyCheckTimer?.cancel();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      print("🔄 App resumed — refreshing journey state...");
      _loadInitialData();
    }
  }

  void _onJourneyEnded() {
    print("📢 JourneyNotifier triggered UI reset");
    if (mounted) {
      setState(() {
        _resetState();
      });
      _loadInitialData();
    }
  }

  Future<void> _loadInitialData() async {
    print("📍 Loading current location...");

    try {
      final isEnded = await LocalStorage.isJourneyEnded();
      if (isEnded) {
        print("🛑 Journey already marked as ended. Skipping ticket load.");
        if (mounted) {
          setState(() {
            loading = false;
            _resetState();
          });
        }
        return;
      }

      final location = await LocationService.getCurrentLocation();
      if (location == null) {
        print("❌ Failed to get location.");
        if (mounted) {
          setState(() {
            loading = false;
            _resetState();
          });
        }
        return;
      }

      _currentLocation = location;
      await _checkForActiveTicket();
    } catch (e) {
      print("❌ Error: $e");
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  Future<void> _checkForActiveTicket() async {
    final storedTicket = await LocalStorage.getTicket();

    if (storedTicket == null) {
      print("📝 No ticket found.");
      if (mounted) {
        setState(() {
          _resetState();
        });
      }
      return;
    }

    final isAck = await FirebaseService.isAcknowledged(storedTicket.ticketId);
    if (isAck) {
      print("✅ Ticket acknowledged — clearing.");
      await LocalStorage.clearTicket();
      if (mounted) {
        setState(() {
          _resetState();
        });
      }
      return;
    }

    final destination = LatLng(
      storedTicket.destinationLat,
      storedTicket.destinationLng,
    );

    final stop = await FirebaseService.getStopByLatLng(
      destination,
      thresholdMeters: 1000,
    );
    final route = await FirebaseService.getRouteStops();

    if (_currentLocation == null || stop == null || route.isEmpty) {
      print("❌ Incomplete route data.");
      return;
    }

    final currentStop = await FirebaseService.getStopByLatLng(
      _currentLocation!,
      thresholdMeters: 1000,
    );

    if (currentStop == null) {
      print("❌ Could not resolve current stop.");
      return;
    }

    final startIndex = route.indexWhere((s) => s.number == currentStop.number);
    final endIndex = route.indexWhere((s) => s.number == stop.number);

    if (startIndex == -1 || endIndex == -1) {
      print("❌ Route mismatch.");
      return;
    }

    final from = startIndex <= endIndex ? startIndex : endIndex;
    final to = startIndex <= endIndex ? endIndex : startIndex;
    final partialRoute = route.sublist(from, to + 1);

    if (mounted) {
      setState(() {
        ticket = storedTicket;
        destinationStop = stop;
        fullRouteStops = route;
        routeStops = partialRoute;
        hasActiveTicket = true;
      });
    }

    print("✅ Ticket active. Route length: ${partialRoute.length}");
  }

  Future<void> _endJourney() async {
    await JourneyService.endJourney();
    if (mounted) {
      setState(() {
        _resetState();
      });
    }
    await _loadInitialData();

    if (mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Journey ended.")));
    }
  }

  void _resetState() {
    ticket = null;
    destinationStop = null;
    routeStops = [];
    fullRouteStops = [];
    hasActiveTicket = false;
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Passenger Home'),
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            icon: Icon(
              themeProvider.isDarkMode ? Icons.dark_mode : Icons.light_mode,
            ),
            onPressed: () => themeProvider.toggleTheme(),
          ),
        ],
      ),
      body: Column(
        children: [
          const SizedBox(height: 12),
          _buildButton(
            icon: Icons.qr_code_scanner,
            label: 'Scan Ticket & View Route',
            onTap: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ScanTicketScreen()),
              );
              await _loadInitialData();
            },
          ),
          _buildButton(
            icon: Icons.person,
            label: 'Passenger Info',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ProfileScreen()),
              );
            },
          ),
          _buildButton(
            icon: Icons.info_outline,
            label: 'Developer Info',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const DeveloperScreen()),
              );
            },
          ),
          if (hasActiveTicket)
            _buildButton(
              icon: Icons.exit_to_app,
              label: 'End Journey',
              onTap: _endJourney,
            ),
          const SizedBox(height: 10),
          if (loading)
            const Expanded(child: Center(child: CircularProgressIndicator()))
          else if (_currentLocation != null)
            Expanded(
              flex: 6,
              child: Column(
                children: [
                  Expanded(
                    flex: 4,
                    child: MapView(
                      currentLocation: _currentLocation!,
                      destination:
                          hasActiveTicket && destinationStop != null
                              ? LatLng(
                                destinationStop!.latitude,
                                destinationStop!.longitude,
                              )
                              : _currentLocation!,
                      routeStops: hasActiveTicket ? routeStops : [],
                      fullRouteStops: hasActiveTicket ? fullRouteStops : [],
                    ),
                  ),
                  if (hasActiveTicket && ticket != null)
                    Expanded(flex: 2, child: TicketDisplay(ticket: ticket!)),
                ],
              ),
            )
          else
            const Expanded(
              child: Center(child: Text("Unable to get your location.")),
            ),
        ],
      ),
    );
  }

  Widget _buildButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
      child: ElevatedButton.icon(
        icon: Icon(icon),
        label: Text(label),
        style: ElevatedButton.styleFrom(minimumSize: const Size.fromHeight(48)),
        onPressed: onTap,
      ),
    );
  }
}
