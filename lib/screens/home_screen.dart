import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/note.dart';
import '../services/DatabaseManager.dart';

// Écrans liés
import 'note_editor.dart';
import 'note_view.dart';
import 'tasks_page.dart';
import 'task_editor.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _isLoading = true;
  List<Note> _notes = [];
  int? _userId;
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    _initAndLoad();
  }

  Future<void> _initAndLoad() async {
    setState(() => _isLoading = true);
    try {
      final prefs = await SharedPreferences.getInstance();
      final id = prefs.getInt('user_id');
      _userId = id;
      if (_userId != null) {
        _notes = await DatabaseManager.instance.getAllNotes(_userId!);
      } else {
        _notes = [];
      }
    } catch (e) {
      _notes = [];
    }
    if (!mounted) return;
    setState(() => _isLoading = false);
  }

  Future<void> _refreshNotes() async {
    if (_userId == null) return;
    setState(() => _isLoading = true);
    _notes = await DatabaseManager.instance.getAllNotes(_userId!);
    if (!mounted) return;
    setState(() => _isLoading = false);
  }

  Future<void> _fabCreateNote() async {
    final changed = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => NoteEditor(userId: _userId, note: null)),
    );
    if (changed == true) await _refreshNotes();
  }

  Future<void> _fabCreateTask() async {
    final changed = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => TaskEditor(userId: _userId, task: null)),
    );
    if (changed == true) setState(() {});
  }

  Future<void> _openNoteView(Note note) async {
    await Navigator.push<Note?>(
      context,
      MaterialPageRoute(builder: (_) => NoteView(note: note)),
    );
    await _refreshNotes();
  }

  Future<void> _logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('user_id');
    if (!mounted) return;
    Navigator.pushReplacementNamed(context, '/');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notebook'),
        centerTitle: true,
        backgroundColor: const Color(0xFF1A73E8),
        actions: [
          IconButton(
            tooltip: 'Déconnexion',
            icon: const Icon(Icons.logout),
            onPressed: _logout,
          ),
        ],
      ),
      body: _selectedIndex == 0 ? _buildNotesPage() : _buildTasksPage(),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          if (_selectedIndex == 0) {
            await _fabCreateNote();
          } else {
            await _fabCreateTask();
          }
        },
        backgroundColor: const Color(0xFF1A73E8),
        child: const Icon(Icons.add),
        tooltip: _selectedIndex == 0 ? 'Ajouter une note' : 'Ajouter une tâche',
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        selectedItemColor: const Color(0xFF1A73E8),
        unselectedItemColor: Colors.grey,
        onTap: (index) {
          if (index == _selectedIndex) return;
          setState(() {
            _selectedIndex = index;
          });
        },
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.notes), label: 'Notes'),
          BottomNavigationBarItem(icon: Icon(Icons.check_box), label: 'Tâches'),
        ],
      ),
    );
  }

  Widget _buildNotesPage() {
    if (_isLoading) return const Center(child: CircularProgressIndicator());

    if (_notes.isEmpty) {
      return RefreshIndicator(
        onRefresh: _refreshNotes,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: const [
            SizedBox(height: 120),
            Icon(Icons.note_outlined, size: 64, color: Colors.grey),
            SizedBox(height: 12),
            Center(child: Text('Aucune note pour le moment', style: TextStyle(fontSize: 16))),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _refreshNotes,
      child: ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: _notes.length,
        itemBuilder: (context, index) {
          final note = _notes[index];
          final title = note.title ?? 'Sans titre';
          final subtitle = _makeSubtitle(note);
          return Card(
            margin: const EdgeInsets.symmetric(vertical: 8),
            child: ListTile(
              title: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis),
              subtitle: Text(subtitle, maxLines: 2, overflow: TextOverflow.ellipsis),
              onTap: () => _openNoteView(note),
              trailing: IconButton(
                icon: const Icon(Icons.delete, color: Colors.red),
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
                    if (note.id != null) {
                      await DatabaseManager.instance.deleteNote(note.id!);
                      await _refreshNotes();
                      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Note supprimée')));
                    }
                  }
                },
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildTasksPage() {
    return TasksPage(userId: _userId);
  }

  String _makeSubtitle(Note note) {
    final created = DateTime.tryParse(note.createdAt) ?? DateTime.now();
    final formatted =
        '${created.day.toString().padLeft(2,'0')}/${created.month.toString().padLeft(2,'0')}/${created.year} ${created.hour.toString().padLeft(2,'0')}:${created.minute.toString().padLeft(2,'0')}';
    final content = note.content ?? '';
    if (content.isEmpty) return formatted;
    final snippet = content.length > 80 ? '${content.substring(0, 80)}…' : content;
    return '$formatted — $snippet';
  }
}