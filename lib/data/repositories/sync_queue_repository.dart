import 'package:hive/hive.dart';
import '../models/sync_queue_model.dart';

class SyncQueueRepository {
  late Box<SyncQueueModel> _syncQueueBox;

  Future<void> init() async {
    _syncQueueBox = Hive.box<SyncQueueModel>('sync_queue');
  }

  Future<void> addToQueue(SyncQueueModel item) async {
    await _syncQueueBox.put(item.id, item);
  }

  Future<List<SyncQueueModel>> getPendingItems() async {
    return _syncQueueBox.values
        .where((item) => item.status == 'pending')
        .toList();
  }

  Future<List<SyncQueueModel>> getFailedItems() async {
    return _syncQueueBox.values
        .where((item) => item.status == 'failed')
        .toList();
  }

  Future<void> updateStatus(String itemId, String newStatus) async {
    final item = _syncQueueBox.get(itemId);
    if (item != null) {
      item.status = newStatus;
      await item.save();
    }
  }

  Future<void> incrementRetryCount(String itemId) async {
    final item = _syncQueueBox.get(itemId);
    if (item != null) {
      item.retryCount++;
      await item.save();
    }
  }

  Future<void> removeFromQueue(String itemId) async {
    await _syncQueueBox.delete(itemId);
  }

  Future<void> clearQueue() async {
    await _syncQueueBox.clear();
  }

  Future<int> getQueueLength() async {
    return _syncQueueBox.length;
  }
}
