import 'package:hive_flutter/hive_flutter.dart';
import '../models/note_model.dart';
import '../models/user_model.dart';
import '../models/sync_queue_model.dart';
import 'database_helper.dart';

class DatabaseInit {
  static Future<void> initialize() async {
    // Initialize Hive
    await Hive.initFlutter();

    // Register adapters
    Hive.registerAdapter(NoteModelAdapter());
    Hive.registerAdapter(UserModelAdapter());
    Hive.registerAdapter(SyncQueueModelAdapter());

    // Open boxes
    await Hive.openBox<NoteModel>('notes');
    await Hive.openBox<UserModel>('users');
    await Hive.openBox<SyncQueueModel>('sync_queue');
    await Hive.openBox<String>('preferences');

    // Initialize SQLite
    final db = DatabaseHelper();
    await db.database;
  }

  static Future<void> clearAll() async {
    await Hive.deleteFromDisk();
  }
}
