import 'package:flutter/material.dart';
import '../models/passenger_model.dart';

class PassengerTile extends StatelessWidget {
  final Passenger passenger;

  const PassengerTile({super.key, required this.passenger});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: CircleAvatar(
        backgroundImage: NetworkImage(passenger.profileUrl),
      ),
      title: Text(passenger.name),
      trailing: CircleAvatar(
        radius: 8,
        backgroundColor: passenger.isInBus ? Colors.green : Colors.red,
      ),
    );
  }
}
