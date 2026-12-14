import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:blue_thermal_printer/blue_thermal_printer.dart';
import '../models/stop_model.dart';
import '../services/ticket_service.dart';
import '../services/firebase_service.dart';
import '../widgets/ticket_display.dart';
import '../widgets/calculator_input.dart';

class TicketScreen extends StatefulWidget {
  const TicketScreen({super.key});

  @override
  State<TicketScreen> createState() => _TicketScreenState();
}

class _TicketScreenState extends State<TicketScreen> {
  final BlueThermalPrinter bluetooth = BlueThermalPrinter.instance;

  String fromInput = '';
  String toInput = '';
  String seatCountInput = '';
  bool enteringFrom = true;
  String _busName = '';
  String _busNumber = '';

  Stop? fromStop;
  Stop? toStop;
  int calculatedFare = 0;
  String qrData = '';
  DateTime ticketDateTime = DateTime.now();
  List<Stop> stops = [];

  @override
  void initState() {
    super.initState();
    loadStops();
    _loadBusDetails();
  }

  Future<void> _loadBusDetails() async {
    final busName = await TicketService.getBusName();
    final busNumber = await TicketService.getBusNumber();

    if (!mounted) return;
    setState(() {
      _busName = busName;
      _busNumber = busNumber;
    });
  }

  Future<void> loadStops() async {
    final fetchedStops = await FirebaseService().getAllStops();
    if (!mounted) return;
    setState(() {
      stops = fetchedStops;
    });
  }

  void handleInput(String value) {
    setState(() {
      if (value == '+') {
        enteringFrom = false;
      } else {
        if (enteringFrom) {
          fromInput += value;
        } else {
          toInput += value;
        }
      }
    });
  }

  void handleClear() {
    setState(() {
      fromInput = '';
      toInput = '';
      enteringFrom = true;
    });
  }

  Future<void> handleEnter() async {
    if (fromInput.isEmpty || toInput.isEmpty || seatCountInput.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please enter from, to, and seat count")),
      );
      return;
    }

    final fromNumber = int.tryParse(fromInput);
    final toNumber = int.tryParse(toInput);
    final seatCount = int.tryParse(seatCountInput);

    if (fromNumber == null || toNumber == null || seatCount == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Invalid number entered")));
      return;
    }

    final f = stops.firstWhere(
      (s) => s.number == fromNumber,
      orElse:
          () => Stop(id: '', name: '', number: -1, latitude: 0, longitude: 0),
    );
    final t = stops.firstWhere(
      (s) => s.number == toNumber,
      orElse:
          () => Stop(id: '', name: '', number: -1, latitude: 0, longitude: 0),
    );

    if (f.number == -1) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Stop number $fromNumber has no location assigned"),
        ),
      );
      return;
    }

    if (t.number == -1) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Stop number $toNumber has no location assigned"),
        ),
      );
      return;
    }

    final basefare = await TicketService.calculateFare(f, t, 2.0);
    final fare = basefare * seatCount;

    try {
      final qr =
          'https://www.google.com/maps/dir/?api=1'
          '&origin=${f.latitude},${f.longitude}'
          '&destination=${t.latitude},${t.longitude}';

      setState(() {
        fromStop = f;
        toStop = t;
        calculatedFare = fare;
        qrData = qr;
        ticketDateTime = DateTime.now();
      });
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Failed to generate QR: $e")));
    }
  }

  void _printTicket() async {
    if (await bluetooth.isConnected ?? false) {
      bluetooth.printNewLine();
      bluetooth.printCustom(_busName, 3, 1);
      bluetooth.printCustom("Bus No: $_busNumber", 2, 1);
      bluetooth.printCustom("From: ${fromStop!.name}", 1, 0);
      bluetooth.printCustom("To: ${toStop!.name}", 1, 0);
      bluetooth.printCustom("Fare: Rs. $calculatedFare", 1, 0);
      bluetooth.printCustom(
        "Date: ${DateFormat('dd/MM/yyyy hh:mm a').format(ticketDateTime)}",
        1,
        0,
      );
      bluetooth.printNewLine();
      bluetooth.printQRcode(qrData, 200, 200, 1);
      bluetooth.printNewLine();
      bluetooth.printNewLine();
    } else {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Printer not connected!")));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Generate Ticket")),
      body:
          stops.isEmpty
              ? const Center(child: CircularProgressIndicator())
              : SingleChildScrollView(
                child: Column(
                  children: [
                    CalculatorInput(
                      fromStop: fromInput,
                      toStop: toInput,
                      onInput: handleInput,
                      onClear: handleClear,
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16.0,
                        vertical: 8,
                      ),
                      child: TextFormField(
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Number of Seats',
                          border: OutlineInputBorder(),
                        ),
                        onChanged: (val) => seatCountInput = val,
                      ),
                    ),
                    ElevatedButton(
                      onPressed: handleEnter,
                      child: const Text("Enter"),
                    ),
                    const SizedBox(height: 10),
                    if (fromStop != null &&
                        toStop != null &&
                        calculatedFare > 0)
                      TicketDisplay(
                        fromStop: fromStop!.name,
                        toStop: toStop!.name,
                        seatNumber: '$seatCountInput seats',
                        busName: _busName,
                        busNumber: _busNumber,
                        fare: calculatedFare.toDouble(),
                        dateTime: ticketDateTime,
                        qrData: qrData,
                        onPrint: _printTicket,
                      ),
                  ],
                ),
              ),
    );
  }
}
