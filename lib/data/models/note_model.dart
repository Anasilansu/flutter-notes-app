import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';

part 'note_model.g.dart';

@HiveType(typeId: 0)
class NoteModel extends HiveObject {
  @HiveField(0)
  late String id;

  @HiveField(1)
  late String title;

  @HiveField(2)
  late String content;

  @HiveField(3)
  late DateTime createdAt;

  @HiveField(4)
  late DateTime updatedAt;

  @HiveField(5)
  late String userId;

  @HiveField(6)
  late bool isSynced;

  @HiveField(7)
  late String? color;

  @HiveField(8)
  late List<String> tags;

  @HiveField(9)
  late bool isDeleted;

  @HiveField(10)
  late String? sharedWith;

  @HiveField(11)
  late int syncAttempts;

  NoteModel({
    String? id,
    required this.title,
    required this.content,
    required this.userId,
    DateTime? createdAt,
    DateTime? updatedAt,
    this.isSynced = false,
    this.color,
    this.tags = const [],
    this.isDeleted = false,
    this.sharedWith,
    this.syncAttempts = 0,
  }) {
    this.id = id ?? const Uuid().v4();
    this.createdAt = createdAt ?? DateTime.now();
    this.updatedAt = updatedAt ?? DateTime.now();
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'content': content,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'userId': userId,
      'isSynced': isSynced,
      'color': color,
      'tags': tags,
      'isDeleted': isDeleted,
      'sharedWith': sharedWith,
      'syncAttempts': syncAttempts,
    };
  }

  factory NoteModel.fromMap(Map<String, dynamic> map) {
    return NoteModel(
      id: map['id'] as String?,
      title: map['title'] as String,
      content: map['content'] as String,
      userId: map['userId'] as String,
      createdAt: DateTime.parse(map['createdAt'] as String),
      updatedAt: DateTime.parse(map['updatedAt'] as String),
      isSynced: map['isSynced'] as bool? ?? false,
      color: map['color'] as String?,
      tags: List<String>.from(map['tags'] as List? ?? []),
      isDeleted: map['isDeleted'] as bool? ?? false,
      sharedWith: map['sharedWith'] as String?,
      syncAttempts: map['syncAttempts'] as int? ?? 0,
    );
  }

  NoteModel copyWith({
    String? id,
    String? title,
    String? content,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? userId,
    bool? isSynced,
    String? color,
    List<String>? tags,
    bool? isDeleted,
    String? sharedWith,
    int? syncAttempts,
  }) {
    return NoteModel(
      id: id ?? this.id,
      title: title ?? this.title,
      content: content ?? this.content,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      userId: userId ?? this.userId,
      isSynced: isSynced ?? this.isSynced,
      color: color ?? this.color,
      tags: tags ?? this.tags,
      isDeleted: isDeleted ?? this.isDeleted,
      sharedWith: sharedWith ?? this.sharedWith,
      syncAttempts: syncAttempts ?? this.syncAttempts,
    );
  }
}