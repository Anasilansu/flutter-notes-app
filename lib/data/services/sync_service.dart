import 'dart:async';
import 'dart:convert';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart';
import '../models/note_model.dart';
import '../models/sync_queue_model.dart';
import 'firebase_note_repository.dart';
import 'local_note_repository.dart';
import 'sync_queue_repository.dart';

class SyncService {
  final FirebaseNoteRepository _firebaseRepo;
  final LocalNoteRepository _localRepo;
  final SyncQueueRepository _syncQueueRepo;
  final Connectivity _connectivity = Connectivity();

  bool _isSyncing = false;
  late StreamSubscription<List<ConnectivityResult>> _connectivitySubscription;

  SyncService(
    this._firebaseRepo,
    this._localRepo,
    this._syncQueueRepo,
  );

  void initialize() {
    _connectivitySubscription = _connectivity.onConnectivityChanged.listen((results) {
      if (results.any((result) => result != ConnectivityResult.none)) {
        syncPendingNotes();
      }
    });
  }

  Future<void> addNoteForSync(NoteModel note) async {
    final queueItem = SyncQueueModel(
      id: '${note.id}_${DateTime.now().millisecondsSinceEpoch}',
      noteId: note.id,
      action: 'create',
      noteData: jsonEncode(note.toMap()),
    );
    await _syncQueueRepo.addToQueue(queueItem);
    syncPendingNotes();
  }

  Future<void> updateNoteForSync(NoteModel note) async {
    final queueItem = SyncQueueModel(
      id: '${note.id}_${DateTime.now().millisecondsSinceEpoch}',
      noteId: note.id,
      action: 'update',
      noteData: jsonEncode(note.toMap()),
    );
    await _syncQueueRepo.addToQueue(queueItem);
    syncPendingNotes();
  }

  Future<void> deleteNoteForSync(String noteId) async {
    final queueItem = SyncQueueModel(
      id: '${noteId}_${DateTime.now().millisecondsSinceEpoch}',
      noteId: noteId,
      action: 'delete',
      noteData: '{}',
    );
    await _syncQueueRepo.addToQueue(queueItem);
    syncPendingNotes();
  }

  Future<void> syncPendingNotes() async {
    if (_isSyncing) return;
    _isSyncing = true;

    try {
      final connectivityResult = await _connectivity.checkConnectivity();
      if (connectivityResult.any((result) => result == ConnectivityResult.none)) {
        _isSyncing = false;
        return;
      }

      final pendingItems = await _syncQueueRepo.getPendingItems();

      for (var item in pendingItems) {
        try {
          await _syncQueueRepo.updateStatus(item.id, 'syncing');

          switch (item.action) {
            case 'create':
            case 'update':
              final noteData = jsonDecode(item.noteData) as Map<String, dynamic>;
              final note = NoteModel.fromMap(noteData);
              await _firebaseRepo.uploadNote(note);
              break;
            case 'delete':
              await _firebaseRepo.deleteNote(item.noteId);
              break;
          }

          await _syncQueueRepo.removeFromQueue(item.id);
        } catch (e) {
          await _syncQueueRepo.incrementRetryCount(item.id);
          final retryCount = (await _syncQueueRepo.getPendingItems())
              .firstWhere((i) => i.id == item.id)
              .retryCount;

          if (retryCount > 5) {
            await _syncQueueRepo.updateStatus(item.id, 'failed');
          } else {
            await _syncQueueRepo.updateStatus(item.id, 'pending');
          }

          debugPrint('Sync error for ${item.id}: $e');
        }
      }
    } catch (e) {
      debugPrint('Sync service error: $e');
    } finally {
      _isSyncing = false;
    }
  }

  void dispose() {
    _connectivitySubscription.cancel();
  }
}
