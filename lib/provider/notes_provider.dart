import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:note/models/notes_model.dart';

class NotesProvider extends ChangeNotifier {
  late Box<Note> _notesBox;
  List<Note> _notes = [];
  bool _isLoading = false;

  List<Note> get notes => List.unmodifiable(_notes);
  bool get isLoading => _isLoading;
  bool get isEmpty => _notes.isEmpty;
  int get notesCount => _notes.length;

  Future<void> initializeHive() async {
    _isLoading = true;
    notifyListeners();

    await Hive.initFlutter();
    Hive.registerAdapter(NoteAdapter());
    _notesBox = await Hive.openBox<Note>('notes');
    
    _loadNotes();
    _isLoading = false;
    notifyListeners();
  }

  void _loadNotes() {
    _notes = _notesBox.values.toList();
    _sortNotesByUpdatedDate();
  }

  void _sortNotesByUpdatedDate() {
    _notes.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
  }

  Future<void> addNote({
    required String title,
    required String content,
  }) async {
    final now = DateTime.now();
    final note = Note(
      title: title,
      content: content,
      createdAt: now,
      updatedAt: now,
    );

    await _notesBox.add(note);
    _loadNotes();
    notifyListeners();
  }

  Future<void> updateNote({
    required Note note,
    required String title,
    required String content,
  }) async {
    note.title = title;
    note.content = content;
    note.updatedAt = DateTime.now();
    
    await note.save();
    _loadNotes();
    notifyListeners();
  }

  Future<void> deleteNote(Note note) async {
    await note.delete();
    _loadNotes();
    notifyListeners();
  }

  List<Note> searchNotes(String query) {
    if (query.isEmpty) return _notes;
    
    return _notes.where((note) {
      return note.title.toLowerCase().contains(query.toLowerCase()) ||
             note.content.toLowerCase().contains(query.toLowerCase());
    }).toList();
  }

  List<Note> getNotesByDateRange(DateTime start, DateTime end) {
    return _notes.where((note) {
      return note.createdAt.isAfter(start) && note.createdAt.isBefore(end);
    }).toList();
  }

  @override
  void dispose() {
    _notesBox.close();
    super.dispose();
  }
}
