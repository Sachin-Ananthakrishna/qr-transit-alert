import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:latlong2/latlong.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_application_2/models/stop_model.dart';
import 'package:flutter_application_2/screens/map_picker_screen.dart';
import 'package:flutter_application_2/screens/set_route_screen.dart';

class AddStopScreen extends StatefulWidget {
  const AddStopScreen({super.key});

  @override
  State<AddStopScreen> createState() => _AddStopScreenState();
}

class _AddStopScreenState extends State<AddStopScreen> {
  final _formKey = GlobalKey<FormState>();
  final _stopNameController = TextEditingController();
  final _stopNumberController = TextEditingController();

  final _busNameController = TextEditingController();
  final _busNumberController = TextEditingController();
  final _ratePerKmController = TextEditingController();

  LatLng? _selectedLocation;
  bool _isLoading = false;
  List<Stop> _allStops = [];

  // ExpansionTile state trackers
  bool _busDetailsExpanded = false;
  bool _addStopExpanded = false;
  bool _allStopsExpanded = false;

  @override
  void initState() {
    super.initState();
    _loadStops();
    _loadBusDetails();
  }

  Future<void> _loadStops() async {
    final snapshot = await FirebaseFirestore.instance.collection('stops').get();
    setState(() {
      _allStops =
          snapshot.docs.map((doc) {
            final data = doc.data();
            return Stop(
              id: doc.id,
              name: data['name'] ?? '',
              number: data['number'] ?? 0,
              latitude: (data['latitude'] ?? 0.0).toDouble(),
              longitude: (data['longitude'] ?? 0.0).toDouble(),
            );
          }).toList();
    });
  }

  Future<void> _loadBusDetails() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _busNameController.text = prefs.getString('busName') ?? '';
      _busNumberController.text = prefs.getString('busNumber') ?? '';
      _ratePerKmController.text =
          prefs.getDouble('ratePerKm')?.toString() ?? '';
    });
  }

  Future<void> _saveBusDetails() async {
    if (_busNameController.text.isEmpty ||
        _busNumberController.text.isEmpty ||
        _ratePerKmController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill all bus details')),
      );
      return;
    }

    final rate = double.tryParse(_ratePerKmController.text);
    if (rate == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Invalid rate per km')));
      return;
    }

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('busName', _busNameController.text.trim());
    await prefs.setString('busNumber', _busNumberController.text.trim());
    await prefs.setDouble('ratePerKm', rate);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Bus details saved successfully')),
    );
  }

  Future<void> _pickLocation() async {
    final LatLng? pickedLocation = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const MapPickerScreen()),
    );

    if (pickedLocation != null) {
      setState(() {
        _selectedLocation = pickedLocation;
      });
    }
  }

  Future<void> _addStop() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedLocation == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Please select a location')));
      return;
    }

    final stopName = _stopNameController.text.trim();
    final stopNumber = int.parse(_stopNumberController.text.trim());

    setState(() => _isLoading = true);

    try {
      final existing =
          await FirebaseFirestore.instance
              .collection('stops')
              .doc(stopNumber.toString())
              .get();

      if (existing.exists) {
        final existingName = existing.data()?['name'] ?? 'Unknown';
        final shouldReplace = await showDialog<bool>(
          context: context,
          builder:
              (context) => AlertDialog(
                title: const Text('Duplicate Stop Number'),
                content: Text(
                  'Stop number $stopNumber is already assigned to "$existingName".\nDo you want to replace it?',
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(context, false),
                    child: const Text('Cancel'),
                  ),
                  ElevatedButton(
                    onPressed: () => Navigator.pop(context, true),
                    child: const Text('Replace'),
                  ),
                ],
              ),
        );

        if (shouldReplace != true) {
          setState(() => _isLoading = false);
          return;
        }
      }

      final newStop = Stop(
        id: '',
        name: stopName,
        number: stopNumber,
        latitude: _selectedLocation!.latitude,
        longitude: _selectedLocation!.longitude,
      );

      await FirebaseFirestore.instance
          .collection('stops')
          .doc(stopNumber.toString())
          .set(newStop.toMap());

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Stop added successfully')));

      _stopNameController.clear();
      _stopNumberController.clear();
      setState(() {
        _selectedLocation = null;
      });

      _loadStops();
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Failed to add stop: $e')));
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _deleteStop(String stopId) async {
    try {
      await FirebaseFirestore.instance.collection('stops').doc(stopId).delete();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Stop deleted successfully')),
      );
      _loadStops();
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Failed to delete stop: $e')));
    }
  }

  @override
  void dispose() {
    _stopNameController.dispose();
    _stopNumberController.dispose();
    _busNameController.dispose();
    _busNumberController.dispose();
    _ratePerKmController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final locationText =
        _selectedLocation == null
            ? 'No location selected'
            : 'Lat: ${_selectedLocation!.latitude.toStringAsFixed(5)}, '
                'Lng: ${_selectedLocation!.longitude.toStringAsFixed(5)}';

    return Scaffold(
      appBar: AppBar(title: const Text('Add Stop & Bus Details')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Expanded(
              child: ListView(
                children: [
                  // Bus Details ExpansionTile
                  ExpansionTile(
                    initiallyExpanded: _busDetailsExpanded,
                    onExpansionChanged: (expanded) {
                      setState(() {
                        _busDetailsExpanded = expanded;
                      });
                    },
                    leading: const Icon(Icons.directions_bus),
                    title: const Text('Bus Details'),
                    children: [
                      TextFormField(
                        controller: _busNameController,
                        decoration: const InputDecoration(
                          labelText: 'Bus Name',
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: _busNumberController,
                        decoration: const InputDecoration(
                          labelText: 'Bus Number',
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: _ratePerKmController,
                        decoration: const InputDecoration(
                          labelText: 'Rate Per Km',
                        ),
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                      ),
                      const SizedBox(height: 8),
                      ElevatedButton.icon(
                        onPressed: _saveBusDetails,
                        icon: const Icon(Icons.save),
                        label: const Text('Save Bus Details'),
                      ),
                      const SizedBox(height: 16),
                    ],
                  ),

                  // Add Stop ExpansionTile
                  ExpansionTile(
                    initiallyExpanded: _addStopExpanded,
                    onExpansionChanged: (expanded) {
                      setState(() {
                        _addStopExpanded = expanded;
                      });
                    },
                    leading: const Icon(Icons.add_location_alt),
                    title: const Text('Add Stop'),
                    children: [
                      Form(
                        key: _formKey,
                        child: Column(
                          children: [
                            TextFormField(
                              controller: _stopNameController,
                              decoration: const InputDecoration(
                                labelText: 'Stop Name',
                              ),
                              validator:
                                  (value) =>
                                      value == null || value.isEmpty
                                          ? 'Enter stop name'
                                          : null,
                            ),
                            const SizedBox(height: 12),
                            TextFormField(
                              controller: _stopNumberController,
                              decoration: const InputDecoration(
                                labelText: 'Stop Number',
                              ),
                              keyboardType: TextInputType.number,
                              validator:
                                  (value) =>
                                      value == null || value.isEmpty
                                          ? 'Enter stop number'
                                          : null,
                            ),
                            const SizedBox(height: 20),
                            ElevatedButton.icon(
                              onPressed: _pickLocation,
                              icon: const Icon(Icons.map),
                              label: const Text('Pick Location from Map'),
                            ),
                            const SizedBox(height: 8),
                            Text(locationText),
                            const SizedBox(height: 20),
                            _isLoading
                                ? const Center(
                                  child: CircularProgressIndicator(),
                                )
                                : ElevatedButton.icon(
                                  onPressed: _addStop,
                                  icon: const Icon(Icons.add_location_alt),
                                  label: const Text('Add Stop'),
                                ),
                            const SizedBox(height: 16),
                          ],
                        ),
                      ),
                    ],
                  ),

                  // All Stops ExpansionTile
                  ExpansionTile(
                    initiallyExpanded: _allStopsExpanded,
                    onExpansionChanged: (expanded) {
                      setState(() {
                        _allStopsExpanded = expanded;
                      });
                    },
                    leading: const Icon(Icons.list),
                    title: const Text('All Stops'),
                    children: [
                      SizedBox(
                        height: 300, // fixed height for scrollable list
                        child:
                            _allStops.isEmpty
                                ? const Center(
                                  child: Text('No stops available'),
                                )
                                : ListView.builder(
                                  itemCount: _allStops.length,
                                  itemBuilder: (context, index) {
                                    final stop = _allStops[index];
                                    return ListTile(
                                      leading: const Icon(
                                        Icons.location_on,
                                        color: Colors.green,
                                      ),
                                      title: Text(stop.name),
                                      subtitle: Text('Stop No: ${stop.number}'),
                                      trailing: IconButton(
                                        icon: const Icon(
                                          Icons.delete,
                                          color: Colors.red,
                                        ),
                                        onPressed: () {
                                          showDialog(
                                            context: context,
                                            builder:
                                                (context) => AlertDialog(
                                                  title: const Text(
                                                    'Delete Stop',
                                                  ),
                                                  content: Text(
                                                    'Are you sure you want to delete stop "${stop.name}"?',
                                                  ),
                                                  actions: [
                                                    TextButton(
                                                      onPressed:
                                                          () => Navigator.pop(
                                                            context,
                                                          ),
                                                      child: const Text(
                                                        'Cancel',
                                                      ),
                                                    ),
                                                    ElevatedButton(
                                                      onPressed: () {
                                                        Navigator.pop(context);
                                                        _deleteStop(
                                                          stop.number
                                                              .toString(),
                                                        );
                                                      },
                                                      style:
                                                          ElevatedButton.styleFrom(
                                                            backgroundColor:
                                                                Colors.red,
                                                          ),
                                                      child: const Text(
                                                        'Delete',
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                          );
                                        },
                                      ),
                                    );
                                  },
                                ),
                      ),
                      const SizedBox(height: 16),
                    ],
                  ),

                  ElevatedButton.icon(
                    icon: const Icon(Icons.route),
                    label: const Text('Set Route on Map'),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const SetRouteScreen(),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
