import 'package:flutter/material.dart';
import 'package:blue_thermal_printer/blue_thermal_printer.dart';
import '../services/bluetooth_service.dart';

class PrinterScreen extends StatefulWidget {
  const PrinterScreen({Key? key}) : super(key: key);

  @override
  State<PrinterScreen> createState() => _PrinterScreenState();
}

class _PrinterScreenState extends State<PrinterScreen> {
  final BluetoothService bluetoothService = BluetoothService();
  List<BluetoothDevice> devices = [];
  BluetoothDevice? selectedDevice;
  bool isConnected = false;
  bool bluetoothIsOn = false;

  @override
  void initState() {
    super.initState();
    initBluetooth();
  }

  Future<void> initBluetooth() async {
    await bluetoothService.init();

    // Check if Bluetooth is ON
    bool isOn = await bluetoothService.isBluetoothOn();
    setState(() {
      bluetoothIsOn = isOn ?? false;
    });

    // Refresh device list
    final devs = await bluetoothService.getDevices();

    // Check connection status
    final connected = await bluetoothService.isConnected();
    bluetoothService.setConnectionListener((status) {
      if (mounted) {
        setState(() {
          isConnected = status;
        });
      }
    });

    if (mounted) {
      setState(() {
        devices = devs;
        isConnected = connected;
        // Optionally reset selectedDevice if disconnected
        if (!isConnected) selectedDevice = null;
      });
    }
  }

  Future<void> connectToDevice(BluetoothDevice device) async {
    await bluetoothService.connectToDevice(device);
    if (mounted) {
      setState(() {
        selectedDevice = device;
        isConnected = true;
      });
    }
  }

  Future<void> disconnectDevice() async {
    await bluetoothService.disconnect();
    if (mounted) {
      setState(() {
        selectedDevice = null;
        isConnected = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Connect to Printer'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Refresh Bluetooth Devices',
            onPressed: () => initBluetooth(),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Available Devices:'),
            const SizedBox(height: 8),
            Expanded(
              child: ListView.builder(
                itemCount: devices.length,
                itemBuilder: (context, index) {
                  final device = devices[index];
                  return ListTile(
                    title: Text(device.name ?? 'Unknown'),
                    subtitle: Text(device.address ?? ''),
                    trailing:
                        selectedDevice?.address == device.address && isConnected
                            ? const Icon(
                              Icons.check_circle,
                              color: Colors.green,
                            )
                            : null,
                    onTap: () {
                      if (selectedDevice?.address == device.address &&
                          isConnected) {
                        disconnectDevice();
                      } else {
                        connectToDevice(device);
                      }
                    },
                  );
                },
              ),
            ),
            const SizedBox(height: 16),

            // Bluetooth ON/OFF status bar at bottom
            Row(
              children: [
                Icon(
                  bluetoothIsOn ? Icons.bluetooth : Icons.bluetooth_disabled,
                  color: bluetoothIsOn ? Colors.blue : Colors.red,
                ),
                const SizedBox(width: 8),
                Text(
                  bluetoothIsOn ? 'Bluetooth is ON' : 'Bluetooth is OFF',
                  style: TextStyle(
                    color: bluetoothIsOn ? Colors.blue : Colors.red,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
