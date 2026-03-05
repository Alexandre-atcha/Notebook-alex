import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/note.dart';
import '../services/DatabaseManager.dart';
import 'note_editor.dart';

class NoteView extends StatelessWidget {
  final Note note;
  const NoteView({super.key, required this.note});

  TextStyle _styleFromNote(Note note) {
    final fontFunc = note.fontFamily == 'Roboto'
        ? GoogleFonts.roboto
        : (note.fontFamily == 'Lato' ? GoogleFonts.lato
          : (note.fontFamily == 'Montserrat' ? GoogleFonts.montserrat
            : (note.fontFamily == 'Open Sans' ? GoogleFonts.openSans
              : GoogleFonts.merriweather)));
    return fontFunc(
      fontSize: note.fontSize,
      fontWeight: note.bold ? FontWeight.bold : FontWeight.normal,
      fontStyle: note.italic ? FontStyle.italic : FontStyle.normal,
      color: Color(int.parse(note.textColor.replaceFirst('#', '0xFF'))),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Lecture'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () async {
              final changed = await Navigator.push<bool>(
                context,
                MaterialPageRoute(builder: (_) => NoteEditor(userId: note.userId, note: note)),
              );
              if (changed == true) {
                final reloaded = await DatabaseManager.instance.getNoteById(note.id!);
                if (reloaded != null) {
                  Navigator.of(context).pop(reloaded);
                } else {
                  Navigator.of(context).pop();
                }
              }
            },
          ),
          IconButton(
            icon: const Icon(Icons.delete),
            onPressed: () async {
              final ok = await showDialog<bool>(
                context: context,
                builder: (ctx) => AlertDialog(
                  title: const Text('Supprimer la note'),
                  content: const Text('Confirmer la suppression ?'),
                  actions: [
                    TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: const Text('Annuler')),
                    TextButton(onPressed: () => Navigator.of(ctx).pop(true), child: const Text('Supprimer')),
                  ],
                ),
              );
              if (ok == true) {
                await DatabaseManager.instance.deleteNote(note.id!);
                Navigator.of(context).pop();
              }
            },
          ),
        ],
        backgroundColor: const Color(0xFF1A73E8),
      ),
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(note.title ?? 'Sans titre', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Text('Créé le ${note.createdAt}', style: const TextStyle(fontSize: 12, color: Colors.grey)),
              const SizedBox(height: 12),
              Text(note.content ?? '', style: _styleFromNote(note)),
            ],
          ),
        ),
      ),
    );
  }
}
