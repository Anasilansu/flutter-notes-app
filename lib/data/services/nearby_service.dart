import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:nearby_connections/nearby_connections.dart';
import '../models/note_model.dart';

class NearbyService {
  static const String SERVICE_ID = 'com.notes.app';
  
  final List<String> _connectedDevices = [];
  final Map<String, StreamController<NoteModel>> _noteReceivedControllers = {};

  Future<void> startAdvertising() async {
    if (kIsWeb || !Platform.isAndroid) return;

    try {
      await Nearby().startAdvertising(
        'NoteUser',
        SERVICE_ID,
        onConnectionInitiated: _onConnectionInitiated,
        onConnectionResult: _onConnectionResult,
        onDisconnected: _onDisconnected,
      );
    } catch (e) {
      debugPrint('Advertising error: $e');
    }
  }

  Future<void> startDiscovery() async {
    if (kIsWeb || !Platform.isAndroid) return;

    try {
      await Nearby().startDiscovery(
        SERVICE_ID,
        onEndpointFound: _onEndpointFound,
        onEndpointLost: _onEndpointLost,
      );
    } catch (e) {
      debugPrint('Discovery error: $e');
    }
  }

  void _onConnectionInitiated(String endpointId, ConnectionInfo connectionInfo) {
    showDialog(
      context: null,
      builder: (_) => AlertDialog(
        title: const Text('Connect?'),
        content: Text('${connectionInfo.endpointName} wants to share notes'),
        actions: [
          TextButton(
            onPressed: () => Nearby().rejectConnection(endpointId),
            child: const Text('Reject'),
          ),
          TextButton(
            onPressed: () => Nearby().acceptConnection(
              endpointId,
              onPayloadReceived: _onPayloadReceived,
              onPayloadTransferUpdate: _onPayloadTransferUpdate,
            ),
            child: const Text('Accept'),
          ),
        ],
      ),
    );
  }

  void _onConnectionResult(String endpointId, Status status) {
    if (status == Status.connected) {
      _connectedDevices.add(endpointId);
    }
  }

  void _onDisconnected(String endpointId) {
    _connectedDevices.remove(endpointId);
  }

  void _onEndpointFound(String endpointId, String endpointName, String serviceId) {
    Nearby().requestConnection(
      endpointName,
      endpointId,
      onConnectionInitiated: _onConnectionInitiated,
      onConnectionResult: _onConnectionResult,
      onDisconnected: _onDisconnected,
    );
  }

  void _onEndpointLost(String endpointId) {
    // Handle endpoint lost
  }

  void _onPayloadReceived(String endpointId, Payload payload) {
    if (payload.type == PayloadType.BYTES) {
      try {
        final json = utf8.decode(payload.bytes!);
        final noteMap = jsonDecode(json) as Map<String, dynamic>;
        final note = NoteModel.fromMap(noteMap);

        _noteReceivedControllers.putIfAbsent(
          endpointId,
          () => StreamController<NoteModel>.broadcast(),
        );
        _noteReceivedControllers[endpointId]?.add(note);
      } catch (e) {
        debugPrint('Payload decode error: $e');
      }
    }
  }

  void _onPayloadTransferUpdate(String endpointId, PayloadTransferUpdate update) {
    debugPrint('Transfer progress: ${update.bytesTransferred}/${update.totalBytes}');
  }

  Future<void> sendNoteNearby(NoteModel note) async {
    if (kIsWeb || !Platform.isAndroid || _connectedDevices.isEmpty) return;

    try {
      final json = jsonEncode(note.toMap());
      final bytes = utf8.encode(json);

      for (var deviceId in _connectedDevices) {
        await Nearby().sendBytesPayload(deviceId, bytes);
      }
    } catch (e) {
      debugPrint('Send error: $e');
    }
  }

  Stream<NoteModel> getNoteStream(String deviceId) {
    _noteReceivedControllers.putIfAbsent(
      deviceId,
      () => StreamController<NoteModel>.broadcast(),
    );
    return _noteReceivedControllers[deviceId]!.stream;
  }

  Future<void> stopAdvertising() async {
    if (kIsWeb || !Platform.isAndroid) return;
    await Nearby().stopAdvertising();
  }

  Future<void> stopDiscovery() async {
    if (kIsWeb || !Platform.isAndroid) return;
    await Nearby().stopDiscovery();
  }

  void dispose() {
    for (var controller in _noteReceivedControllers.values) {
      controller.close();
    }
    _noteReceivedControllers.clear();
  }
}
