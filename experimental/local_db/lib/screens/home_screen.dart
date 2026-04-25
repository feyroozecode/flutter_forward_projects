import 'package:flutter/material.dart';
import 'package:hive_ce/hive.dart';

import '../models/note.dart';
import '../repositories/note_repository.dart';
import '../services/hive_service.dart';

class MyHomePage extends StatefulWidget {
  const MyHomePage({Key? key}) : super(key: key);

  @override
  _MyHomePageState createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  NoteRepository? _repo;
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    _repo = await NoteRepository.init();
    setState(() {}); // rafraichir l'UI
  }

  @override
  Widget build(BuildContext context) {
    if (_repo == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: AppBar(
        title: const Text("Notes d'étude"),
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.add_circle_outline),
            onPressed: () => _showAddEditSheet(),
            tooltip: 'Ajouter',
          )
        ],
      ),
      body: StreamBuilder<BoxEvent?>(
        stream: _repo?.watch, // faire un rebuild à chaque changement
        builder: (context, s) {
          final box = Hive.box<Note>(HiveService.noteBox);

          final entries = box.keys
              .map((k) => MapEntry(k as int, box.get(k)!))
              .toList()
              .reversed
              .toList();

          return CustomScrollView(controller: _scrollController, slivers: [
            SliverToBoxAdapter(
                child: _HeaderSection(count: entries.length, onAdd: () => _showAddEditSheet())),
            if (entries.isEmpty)
              SliverFillRemaining(
                hasScrollBody: false,
                child: Center(
                  child: Column(mainAxisSize: MainAxisSize.min, children: const [
                    Icon(Icons.menu_book_outlined, size: 72, color: Colors.grey),
                    SizedBox(height: 12),
                    Text('Aucune note. Appuyez sur + pour ajouter.', style: TextStyle(color: Colors.grey)),
                  ]),
                ),
              )
            else
              SliverList(
                delegate: SliverChildBuilderDelegate((context, index) {
                  final item = entries[index];
                  return AnimatedNoteCard(
                    key: ValueKey(item.key),
                    index: index,
                    noteKey: item.key,
                    note: item.value,
                    onEdit: () => _showAddEditSheet(editKey: item.key, note: item.value),
                    onDelete: () => _deleteNote(item.key),
                  );
                }, childCount: entries.length),
              )
          ]);
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddEditSheet(),
        icon: const Icon(Icons.add),
        label: const Text('Ajouter'),
      ),
    );
  }

  // helper to format dates (kept as simple; unused currently)

  Future<void> _showAddEditSheet({int? editKey, Note? note}) async {
    final titreCtl = TextEditingController(text: note?.titre ?? '');
    final descriptionCtl = TextEditingController(text: note?.description ?? '');
    final filiereCtl = TextEditingController(text: note?.filiere ?? '');
    final matiereCtl = TextEditingController(text: note?.matiere ?? '');

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(16))),
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
                child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Text(editKey == null ? 'Ajouter une note' : 'Modifier la note', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.of(ctx).pop()),
            ]),
            const SizedBox(height: 12),
            TextFormField(controller: titreCtl, decoration: const InputDecoration(labelText: 'Titre')),
            const SizedBox(height: 8),
            TextFormField(controller: descriptionCtl, maxLines: 3, decoration: const InputDecoration(labelText: 'Description')),
            const SizedBox(height: 8),
            TextFormField(controller: filiereCtl, decoration: const InputDecoration(labelText: 'Filière')),
            const SizedBox(height: 8),
            TextFormField(controller: matiereCtl, decoration: const InputDecoration(labelText: 'Matière')),
            const SizedBox(height: 16),
            Row(mainAxisAlignment: MainAxisAlignment.end, children: [
              TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('Annuler')),
              const SizedBox(width: 8),
              ElevatedButton(
                onPressed: () async {
                  final titre = titreCtl.text.trim();
                  if (titre.isEmpty) return;

                  final n = Note(titre: titre, description: descriptionCtl.text.trim(), filiere: filiereCtl.text.trim(), matiere: matiereCtl.text.trim());
                  if (editKey == null) {
                    await _repo!.add(n);
                    _scrollController.animateTo(0, duration: const Duration(milliseconds: 500), curve: Curves.easeOut);
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Note ajoutée')));
                  } else {
                    await _repo!.update(editKey, n);
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Note modifiée')));
                  }

                  Navigator.of(ctx).pop();
                },
                child: Text(editKey == null ? 'Ajouter' : 'Enregistrer'),
              ),
            ]),
          ]),
        ),
      ),
    );
  }

  void _deleteNote(int key) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Supprimer la note ?'),
        content: const Text('Êtes-vous sûr de vouloir supprimer cette note ?'),
        actions: [
          TextButton(onPressed: () => Navigator.of(c).pop(false), child: const Text('Annuler')),
          TextButton(onPressed: () => Navigator.of(c).pop(true), child: const Text('Supprimer')),
        ],
      ),
    );
    if (confirmed == true) {
      await _repo!.delete(key);
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Note supprimée')));
    }
  }
  }

class _HeaderSection extends StatelessWidget {
  final int count;
  final VoidCallback onAdd;
  const _HeaderSection({Key? key, required this.count, required this.onAdd}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      color: Colors.white,
      child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        Column(
            crossAxisAlignment: CrossAxisAlignment.start, 
            children: [
            const Text('Bonjour 👋', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            Text('$count notes', style: const TextStyle(color: Colors.grey)),
            ]),
            ElevatedButton.icon(onPressed: onAdd, icon: const Icon(Icons.add), label: const Text('Ajouter'))
      ]),
    );
  }
}

class AnimatedNoteCard extends StatelessWidget {
  final int index;
  final int noteKey;
  final Note note;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const AnimatedNoteCard({Key? key, required this.index, required this.noteKey, required this.note, required this.onEdit, required this.onDelete}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final duration = Duration(milliseconds: 350 + (index * 50));
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 30.0, end: 0.0),
        duration: duration,
        builder: (context, val, child) => Transform.translate(offset: Offset(0, val), child: Opacity(opacity: 1 - (val / 30), child: child)),
        child: Card(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          elevation: 2,
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            leading: CircleAvatar(backgroundColor: Colors.blue.shade600, child: Text(note.titre.isNotEmpty ? note.titre[0].toUpperCase() : '?')),
            title: Text(note.titre, style: const TextStyle(fontWeight: FontWeight.w600)),
            subtitle: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              if (note.matiere.isNotEmpty) Text('Matière: ${note.matiere}', style: const TextStyle(fontSize: 12)),
              if (note.filiere.isNotEmpty) Text('Filière: ${note.filiere}', style: const TextStyle(fontSize: 12)),
              if (note.description.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 6), child: Text(note.description, maxLines: 3, overflow: TextOverflow.ellipsis)),
            ]),
            isThreeLine: true,
            trailing: Row(mainAxisSize: MainAxisSize.min, children: [
              IconButton(icon: const Icon(Icons.edit_outlined), onPressed: onEdit),
              IconButton(icon: const Icon(Icons.delete_outline), onPressed: onDelete),
            ]),
          ),
        ),
      ),
    );
  }
}