import 'package:blue_thermal_printer/blue_thermal_printer.dart';

class BluetoothService {
  final BlueThermalPrinter _bluetooth = BlueThermalPrinter.instance;

  Future<void> init() async {
    bool? isOn = await _bluetooth.isOn;
  }

  Future<bool> isBluetoothOn() async {
    final isOn = await _bluetooth.isOn;
    return isOn ?? false;
  }

  void setConnectionListener(Function(bool isConnected) listener) {
    _bluetooth.onStateChanged().listen((state) {
      if (state == BlueThermalPrinter.CONNECTED) {
        listener(true);
      } else if (state == BlueThermalPrinter.DISCONNECTED) {
        listener(false);
      }
    });
  }

  List<BluetoothDevice> _devices = [];
  BluetoothDevice? _connectedDevice;

  // Get list of available devices
  Future<List<BluetoothDevice>> getDevices() async {
    try {
      _devices = await _bluetooth.getBondedDevices();
      return _devices;
    } catch (e) {
      rethrow;
    }
  }

  // Connect to selected printer
  Future<void> connectToDevice(BluetoothDevice device) async {
    try {
      if (await _bluetooth.isConnected ?? false) {
        if (_connectedDevice?.address == device.address) {
          return;
        } else {
          await _bluetooth.disconnect();
        }
      }

      await _bluetooth.connect(device);
      _connectedDevice = device;
    } catch (e) {
      rethrow;
    }
  }

  // Disconnect printer
  Future<void> disconnect() async {
    try {
      await _bluetooth.disconnect();
      _connectedDevice = null;
    } catch (e) {
      rethrow;
    }
  }

  // Get connection status
  Future<bool> isConnected() async {
    return await _bluetooth.isConnected ?? false;
  }

  // Getter for connected device
  BluetoothDevice? get connectedDevice => _connectedDevice;

  // Listen for connection state changes (optional)
  void setListener(
    Function(BluetoothDevice? device) onConnected,
    Function(BluetoothDevice? device) onDisconnected,
  ) {
    _bluetooth.onStateChanged().listen((state) {
      switch (state) {
        case BlueThermalPrinter.CONNECTED:
          onConnected(_connectedDevice);
          break;
        case BlueThermalPrinter.DISCONNECTED:
          onDisconnected(_connectedDevice);
          _connectedDevice = null;
          break;
        default:
          break;
      }
    });
  }
}
