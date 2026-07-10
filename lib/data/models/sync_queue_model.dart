import 'package:hive/hive.dart';

part 'sync_queue_model.g.dart';

@HiveType(typeId: 1)
class SyncQueueModel extends HiveObject {
  @HiveField(0)
  late String id;

  @HiveField(1)
  late String noteId;

  @HiveField(2)
  late String action; // 'create', 'update', 'delete'

  @HiveField(3)
  late String noteData;

  @HiveField(4)
  late DateTime createdAt;

  @HiveField(5)
  late int retryCount;

  @HiveField(6)
  late String status; // 'pending', 'syncing', 'failed'

  SyncQueueModel({
    required this.id,
    required this.noteId,
    required this.action,
    required this.noteData,
    DateTime? createdAt,
    this.retryCount = 0,
    this.status = 'pending',
  }) {
    this.createdAt = createdAt ?? DateTime.now();
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'noteId': noteId,
      'action': action,
      'noteData': noteData,
      'createdAt': createdAt.toIso8601String(),
      'retryCount': retryCount,
      'status': status,
    };
  }

  factory SyncQueueModel.fromMap(Map<String, dynamic> map) {
    return SyncQueueModel(
      id: map['id'] as String,
      noteId: map['noteId'] as String,
      action: map['action'] as String,
      noteData: map['noteData'] as String,
      createdAt: DateTime.parse(map['createdAt'] as String),
      retryCount: map['retryCount'] as int? ?? 0,
      status: map['status'] as String? ?? 'pending',
    );
  }
}