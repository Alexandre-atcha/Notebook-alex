import 'package:flutter/material.dart';
import '../models/task.dart';
import '../services/DatabaseManager.dart';
import 'task_editor.dart';

class TasksPage extends StatefulWidget {
  final int? userId;
  const TasksPage({super.key, required this.userId});

  @override
  State<TasksPage> createState() => _TasksPageState();
}

class _TasksPageState extends State<TasksPage> {
  bool _isLoading = true;
  List<Task> _tasks = [];

  @override
  void initState() {
    super.initState();
    _loadTasksAndSeedIfEmpty();
  }

  Future<void> _loadTasksAndSeedIfEmpty() async {
    setState(() => _isLoading = true);
    if (widget.userId == null) {
      _tasks = [];
      setState(() => _isLoading = false);
      return;
    }

    _tasks = await DatabaseManager.instance.getAllTasks(widget.userId!);

    if (_tasks.isEmpty) {
      final now = DateTime.now().toIso8601String();
      final seed = <Task>[
        Task(title: 'Bienvenue sur tâche', done: false, createdAt: now, userId: widget.userId!),
        Task(title: 'Créer une tâche', done: false, createdAt: now, userId: widget.userId!),
        Task(title: 'Appuyer pour modifier', done: false, createdAt: now, userId: widget.userId!),
      ];
      for (final t in seed) {
        await DatabaseManager.instance.insertTask(t);
      }
      _tasks = await DatabaseManager.instance.getAllTasks(widget.userId!);
    }

    if (!mounted) return;
    setState(() => _isLoading = false);
  }

  Future<void> _refresh() async {
    if (widget.userId == null) return;
    setState(() => _isLoading = true);
    _tasks = await DatabaseManager.instance.getAllTasks(widget.userId!);
    if (!mounted) return;
    setState(() => _isLoading = false);
  }

  Future<void> _toggleDone(Task task) async {
    task.done = !task.done;
    await DatabaseManager.instance.updateTask(task);
    await _refresh();
  }

  Future<void> _deleteTaskConfirm(Task task) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Supprimer la tâche'),
        content: const Text('Voulez-vous vraiment supprimer cette tâche ?'),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: const Text('Annuler')),
          TextButton(onPressed: () => Navigator.of(ctx).pop(true), child: const Text('Supprimer')),
        ],
      ),
    );
    if (ok == true) {
      await DatabaseManager.instance.deleteTask(task.id!);
      await _refresh();
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Tâche supprimée')));
    }
  }

  Future<void> _openEditor({Task? task}) async {
    final changed = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => TaskEditor(userId: widget.userId, task: task)),
    );
    if (changed == true) await _refresh();
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_tasks.isEmpty) {
      return RefreshIndicator(
        onRefresh: _refresh,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: const [
            SizedBox(height: 120),
            Icon(Icons.check_box_outline_blank, size: 64, color: Colors.grey),
            SizedBox(height: 12),
            Center(child: Text('Aucune tâche pour le moment', style: TextStyle(fontSize: 16))),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _refresh,
      child: ListView.separated(
        padding: const EdgeInsets.all(12),
        itemCount: _tasks.length,
        separatorBuilder: (_, __) => const SizedBox(height: 8),
        itemBuilder: (context, index) {
          final t = _tasks[index];
          return Card(
            child: ListTile(
              leading: Checkbox(
                value: t.done,
                onChanged: (_) => _toggleDone(t),
              ),
              title: Text(
                t.title,
                style: TextStyle(decoration: t.done ? TextDecoration.lineThrough : null),
              ),
              subtitle: Text(_formatCreated(t.createdAt)),
              onTap: () => _openEditor(task: t),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(icon: const Icon(Icons.edit, color: Colors.blue), onPressed: () => _openEditor(task: t)),
                  IconButton(icon: const Icon(Icons.delete, color: Colors.red), onPressed: () => _deleteTaskConfirm(t)),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  String _formatCreated(String iso) {
    final dt = DateTime.tryParse(iso) ?? DateTime.now();
    return '${dt.day.toString().padLeft(2,'0')}/${dt.month.toString().padLeft(2,'0')}/${dt.year} ${dt.hour.toString().padLeft(2,'0')}:${dt.minute.toString().padLeft(2,'0')}';
  }
}
