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
