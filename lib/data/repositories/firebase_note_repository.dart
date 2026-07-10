import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/note_model.dart';

class FirebaseNoteRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  Future<void> uploadNote(NoteModel note) async {
    final userId = _auth.currentUser?.uid;
    if (userId == null) throw Exception('User not authenticated');

    await _firestore.collection('users').doc(userId).collection('notes').doc(note.id).set(
          note.toMap(),
          SetOptions(merge: true),
        );
  }

  Future<void> deleteNote(String noteId) async {
    final userId = _auth.currentUser?.uid;
    if (userId == null) throw Exception('User not authenticated');

    await _firestore
        .collection('users')
        .doc(userId)
        .collection('notes')
        .doc(noteId)
        .delete();
  }

  Future<List<NoteModel>> fetchAllNotes() async {
    final userId = _auth.currentUser?.uid;
    if (userId == null) throw Exception('User not authenticated');

    final snapshot = await _firestore
        .collection('users')
        .doc(userId)
        .collection('notes')
        .get();

    return snapshot.docs.map((doc) => NoteModel.fromMap(doc.data())).toList();
  }

  Future<NoteModel?> fetchNote(String noteId) async {
    final userId = _auth.currentUser?.uid;
    if (userId == null) throw Exception('User not authenticated');

    final doc = await _firestore
        .collection('users')
        .doc(userId)
        .collection('notes')
        .doc(noteId)
        .get();

    if (doc.exists) {
      return NoteModel.fromMap(doc.data()!);
    }
    return null;
  }

  Stream<List<NoteModel>> watchNotes() {
    final userId = _auth.currentUser?.uid;
    if (userId == null) throw Exception('User not authenticated');

    return _firestore
        .collection('users')
        .doc(userId)
        .collection('notes')
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) => NoteModel.fromMap(doc.data())).toList());
  }

  Future<void> shareNote(String noteId, String sharedWithEmail) async {
    final userId = _auth.currentUser?.uid;
    if (userId == null) throw Exception('User not authenticated');

    await _firestore
        .collection('users')
        .doc(userId)
        .collection('notes')
        .doc(noteId)
        .update({
      'sharedWith': FieldValue.arrayUnion([sharedWithEmail]),
    });
  }

  Future<void> unshareNote(String noteId, String sharedWithEmail) async {
    final userId = _auth.currentUser?.uid;
    if (userId == null) throw Exception('User not authenticated');

    await _firestore
        .collection('users')
        .doc(userId)
        .collection('notes')
        .doc(noteId)
        .update({
      'sharedWith': FieldValue.arrayRemove([sharedWithEmail]),
    });
  }
}
