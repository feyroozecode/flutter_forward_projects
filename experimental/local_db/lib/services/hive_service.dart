import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:hive_ce/hive.dart';
import 'package:local_db/models/note_adapter.dart';
import 'package:path_provider/path_provider.dart';
// use hive_ce package API via the import above

import '../models/note.dart';

class HiveService {
  static const String noteBox = 'notes';

  /// Call this at app startup to initialize Hive and open boxes
  static Future<void> init() async {
    if (!kIsWeb) {
      Directory dir = await getApplicationDocumentsDirectory();
      Hive.init(dir.path);
    }

    // Register adapters
    try {
      Hive.registerAdapter<Note>(NoteAdapter());
    } catch (e) {
        debugPrint('Adapter NoteAdapter already registered: $e');
    }

    await Hive.openBox<Note>(noteBox);
  }

  static Box<Note> get noteBoxRef => Hive.box<Note>(noteBox);
}
