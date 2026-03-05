import 'package:flutter/material.dart';
import '../models/task.dart';
import '../services/DatabaseManager.dart';

class TaskEditor extends StatefulWidget {
  final int? userId;
  final Task? task;
  const TaskEditor({super.key, required this.userId, this.task});

  @override
  State<TaskEditor> createState() => _TaskEditorState();
}

class _TaskEditorState extends State<TaskEditor> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _titleController = TextEditingController();
  bool _isSaving = false;
  bool _done = false;

  @override
  void initState() {
    super.initState();
    if (widget.task != null) {
      _titleController.text = widget.task!.title;
      _done = widget.task!.done;
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (widget.userId == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Utilisateur non trouvé')));
      return;
    }
    setState(() => _isSaving = true);

    final now = DateTime.now().toIso8601String();
    if (widget.task == null) {
      final t = Task(title: _titleController.text.trim(), done: _done, createdAt: now, userId: widget.userId!);
      await DatabaseManager.instance.insertTask(t);
    } else {
      final t = widget.task!;
      t.title = _titleController.text.trim();
      t.done = _done;
      await DatabaseManager.instance.updateTask(t);
    }

    if (!mounted) return;
    setState(() => _isSaving = false);
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.task == null ? 'Nouvelle tâche' : 'Modifier la tâche'),
        backgroundColor: const Color(0xFF1A73E8),
        actions: [
          TextButton(
            onPressed: _isSaving ? null : _save,
            child: _isSaving ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2)) : const Text('Enregistrer', style: TextStyle(color: Colors.white)),
          )
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(labelText: 'Titre de la tâche', border: OutlineInputBorder()),
                validator: (v) => (v == null || v.trim().isEmpty) ? 'Le titre est requis' : null,
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  const Text('Marquée comme faite'),
                  Checkbox(value: _done, onChanged: (v) => setState(() => _done = v ?? false)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
