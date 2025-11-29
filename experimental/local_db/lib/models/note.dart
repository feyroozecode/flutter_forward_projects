import 'package:hive_ce/hive.dart';

class Note {
  String titre;
  String description;
  String filiere;
  String matiere;
  DateTime createdAt;

  Note({
    required this.titre,
    this.description = '',
    this.filiere = '',
    this.matiere = '',
    DateTime? createdAt,
  }) : this.createdAt = createdAt ?? DateTime.now();
}
class NoteAdapter extends TypeAdapter<Note> {
  @override
  final int typeId = 0;

  @override
  Note read(BinaryReader reader) {
    final titre = reader.readString();
    final content = reader.readString();
    final filiere = reader.readString();
    final matiere = reader.readString();
    final millis = reader.readInt();
    return Note(
      titre: titre,
      description: content,
      filiere: filiere,
      matiere: matiere,
      createdAt: DateTime.fromMillisecondsSinceEpoch(millis),
    );
  }

  @override
  void write(BinaryWriter writer, Note obj) {
    writer.writeString(obj.titre);
    writer.writeString(obj.description);
    writer.writeString(obj.filiere);
    writer.writeString(obj.matiere);
    writer.writeInt(obj.createdAt.millisecondsSinceEpoch);
  }
}