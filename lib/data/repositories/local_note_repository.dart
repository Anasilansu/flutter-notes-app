import 'package:hive/hive.dart';
import '../models/note_model.dart';

class LocalNoteRepository {
  late Box<NoteModel> _notesBox;

  Future<void> init() async {
    _notesBox = Hive.box<NoteModel>('notes');
  }

  Future<void> addNote(NoteModel note) async {
    await _notesBox.put(note.id, note);
  }

  Future<void> updateNote(NoteModel note) async {
    await _notesBox.put(note.id, note);
  }

  Future<void> deleteNote(String noteId) async {
    await _notesBox.delete(noteId);
  }

  Future<NoteModel?> getNoteById(String noteId) async {
    return _notesBox.get(noteId);
  }

  Future<List<NoteModel>> getAllNotes(String userId) async {
    final notes = _notesBox.values
        .where((note) => note.userId == userId && !note.isDeleted)
        .toList();
    notes.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    return notes;
  }

  Future<List<NoteModel>> searchNotes(String userId, String query) async {
    final notes = _notesBox.values
        .where((note) =>
            note.userId == userId &&
            !note.isDeleted &&
            (note.title.toLowerCase().contains(query.toLowerCase()) ||
                note.content.toLowerCase().contains(query.toLowerCase())))
        .toList();
    notes.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    return notes;
  }

  Future<List<NoteModel>> getUnsyncedNotes(String userId) async {
    final notes = _notesBox.values
        .where((note) => note.userId == userId && !note.isSynced)
        .toList();
    return notes;
  }

  Future<List<NoteModel>> getNotesByTag(String userId, String tag) async {
    final notes = _notesBox.values
        .where((note) => note.userId == userId && note.tags.contains(tag))
        .toList();
    notes.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    return notes;
  }

  Future<List<NoteModel>> getNotesByColor(String userId, String color) async {
    final notes = _notesBox.values
        .where((note) => note.userId == userId && note.color == color)
        .toList();
    notes.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    return notes;
  }

  Future<int> getTotalNotes(String userId) async {
    return _notesBox.values.where((note) => note.userId == userId).length;
  }

  Future<void> clearOldNotes(String userId, int daysOld) async {
    final cutoffDate = DateTime.now().subtract(Duration(days: daysOld));
    final notesToDelete = _notesBox.values
        .where((note) =>
            note.userId == userId &&
            note.updatedAt.isBefore(cutoffDate) &&
            note.isSynced)
        .toList();

    for (var note in notesToDelete) {
      await _notesBox.delete(note.id);
    }
  }
}
