import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter_bluetooth_serial/flutter_bluetooth_serial.dart';
import '../models/note_model.dart';

class BluetoothService {
  final _discoveredDevices = <BluetoothDevice>[];
  BluetoothConnection? _connection;
  late StreamSubscription<Uint8List> _inputListener;

  Future<List<BluetoothDevice>> getAvailableDevices() async {
    if (kIsWeb || !Platform.isAndroid) return [];
    try {
      final devices = await FlutterBluetoothSerial.instance.getBondedDevices();
      _discoveredDevices.clear();
      _discoveredDevices.addAll(devices);
      return devices;
    } catch (e) {
      debugPrint('Error getting devices: $e');
      return [];
    }
  }

  Future<void> connectToDevice(BluetoothDevice device) async {
    if (kIsWeb || !Platform.isAndroid) return;
    try {
      _connection = await BluetoothConnection.toAddress(device.address);
      debugPrint('Connected to ${device.name}');
      _setupInputListener();
    } catch (e) {
      debugPrint('Connection error: $e');
      rethrow;
    }
  }

  void _setupInputListener() {
    if (_connection == null) return;
    _inputListener = _connection!.input!.listen((data) {
      try {
        final json = utf8.decode(data);
        debugPrint('Received: $json');
      } catch (e) {
        debugPrint('Decode error: $e');
      }
    });
  }

  Future<void> sendNoteOverBluetooth(NoteModel note) async {
    if (_connection == null || !_connection!.isConnected) return;
    try {
      final json = jsonEncode(note.toMap());
      _connection!.output.add(utf8.encode(json));
      await _connection!.output.allSent;
      debugPrint('Note sent successfully');
    } catch (e) {
      debugPrint('Send error: $e');
    }
  }

  Future<void> disconnectDevice() async {
    try {
      await _inputListener.cancel();
      await _connection?.finish();
      _connection = null;
    } catch (e) {
      debugPrint('Disconnect error: $e');
    }
  }

  bool get isConnected => _connection != null && _connection!.isConnected;
}
