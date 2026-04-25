

import 'package:hive_ce/hive.dart';
import 'package:local_db/models/note.dart';

class NoteAdapter extends TypeAdapter<Note> {
  @override
  final int typeId = 0;

  @override
  Note read(BinaryReader reader) {
    final title = reader.readString();
    final content = reader.readString();
    final millis = reader.readInt();
    return Note(
      titre: title,
      description: content,
      createdAt: DateTime.fromMillisecondsSinceEpoch(millis), 
    );
  }

  @override
  void write(BinaryWriter writer, Note obj) {
    writer.writeString(obj.titre);
    writer.writeString(obj.description);
    writer.writeInt(obj.createdAt.millisecondsSinceEpoch);
  }
}
