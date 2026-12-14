import 'package:flutter/material.dart';
import '../widgets/profile_form.dart';
import '../models/passenger_model.dart';
import '../models/history_model.dart';
import '../data/local_storage.dart';
import 'home_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  Passenger? passenger;
  List<TravelHistoryEntry> history = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    _loadPassengerAndHistory();
  }

  Future<void> _loadPassengerAndHistory() async {
    final storedPassenger = await LocalStorage.getPassenger();
    final storedHistory = await LocalStorage.getTravelHistory();
    if (!mounted) return;

    setState(() {
      passenger = storedPassenger;
      history = storedHistory;
      loading = false;
    });
  }

  void saveAndContinue(
    BuildContext context,
    String name,
    int age,
    String photoPath,
  ) async {
    final newPassenger = Passenger(
      ticketId: "",
      name: name,
      age: age,
      photoPath: photoPath,
      stopName: "",
      destinationLat: 0.0,
      destinationLng: 0.0,
    );

    await LocalStorage.savePassenger(newPassenger);

    if (!mounted) return;

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const HomeScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Passenger Profile')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child:
            loading
                ? const Center(child: CircularProgressIndicator())
                : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ProfileForm(
                      initialName: passenger?.name,
                      initialAge: passenger?.age,
                      initialPhotoPath: passenger?.photoPath,
                      onSubmit: (name, age, photoPath) {
                        saveAndContinue(context, name, age, photoPath);
                      },
                    ),
                    const SizedBox(height: 24),
                    const Text(
                      'Travel History',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Expanded(
                      child:
                          history.isEmpty
                              ? const Text('No travel history available')
                              : ListView.builder(
                                itemCount: history.length,
                                itemBuilder: (context, index) {
                                  final entry = history[index];
                                  final formattedDate = TimeOfDay.fromDateTime(
                                    entry.dateTime,
                                  ).format(context);
                                  return Card(
                                    margin: const EdgeInsets.symmetric(
                                      vertical: 6,
                                    ),
                                    child: ListTile(
                                      leading: const Icon(Icons.history),
                                      title: Text(
                                        '${entry.fromStopName} → ${entry.toStopName}',
                                      ),
                                      subtitle: Text(
                                        '${entry.dateTime.day}/${entry.dateTime.month}/${entry.dateTime.year} at $formattedDate',
                                      ),
                                      trailing: IconButton(
                                        icon: const Icon(
                                          Icons.delete,
                                          color: Colors.red,
                                        ),
                                        onPressed: () async {
                                          await LocalStorage.deleteTravelHistoryEntry(
                                            index,
                                          );
                                          setState(() {
                                            history.removeAt(index);
                                          });
                                        },
                                      ),
                                    ),
                                  );
                                },
                              ),
                    ),
                  ],
                ),
      ),
    );
  }
}
