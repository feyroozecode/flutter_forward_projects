import 'package:hive_ce/hive.dart';

import '../models/note.dart';
import '../services/hive_service.dart';

class NoteRepository {
  final Box<Note> _box;

  NoteRepository._(this._box);

  static Future<NoteRepository> init() async {
    // ensure HiveService.init has already opened the box
    try {
      Box<Note> box = HiveService.noteBoxRef;
      return NoteRepository._(box);
    } catch (e) {
      throw Exception('Failed to initialize NoteRepository: $e');
    }
  }

  /// Stream of raw box events; use this in UI to rebuild the list when events occur.
  Stream<BoxEvent> get watch => _box.watch();

  List<Note> getAll() {
    return _box.values.toList();
  }

  Future<int> add(Note note) async {
    return _box.add(note);
  }

  Future<void> update(int key, Note note) async {
    await _box.put(key, note);
  }

  Future<void> delete(int key) async {
    await _box.delete(key);
  }
}
