import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/note.dart';
import '../services/DatabaseManager.dart';

class NoteEditor extends StatefulWidget {
  final int? userId;
  final Note? note;
  const NoteEditor({super.key, required this.userId, this.note});

  @override
  State<NoteEditor> createState() => _NoteEditorState();
}

class _NoteEditorState extends State<NoteEditor> {
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _contentController = TextEditingController();

  double _fontSize = 16;
  bool _bold = false;
  bool _italic = false;
  bool _isSaving = false;

  final List<String> _fontChoices = [
    'Roboto',
    'Lato',
    'Montserrat',
    'Open Sans',
    'Merriweather'
  ];
  String _fontFamily = 'Roboto';

  // color choices (hex)
  final List<String> _colorChoices = [
    '#000000',
    '#1A73E8',
    '#FF4F9A',
    '#FF8C00',
    '#2E7D32',
  ];
  String _textColor = '#000000';

  @override
  void initState() {
    super.initState();
    if (widget.note != null) {
      _titleController.text = widget.note!.title ?? '';
      _contentController.text = widget.note!.content ?? '';
      _fontSize = widget.note!.fontSize;
      _bold = widget.note!.bold;
      _italic = widget.note!.italic;
      _fontFamily = widget.note!.fontFamily;
      _textColor = widget.note!.textColor;
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  TextStyle _currentTextStyle() {
    final fontFunc = _fontFamily == 'Roboto'
        ? GoogleFonts.roboto
        : (_fontFamily == 'Lato' ? GoogleFonts.lato
            : (_fontFamily == 'Montserrat' ? GoogleFonts.montserrat
              : (_fontFamily == 'Open Sans' ? GoogleFonts.openSans
                : GoogleFonts.merriweather)));
    return fontFunc(
      fontSize: _fontSize,
      fontWeight: _bold ? FontWeight.bold : FontWeight.normal,
      fontStyle: _italic ? FontStyle.italic : FontStyle.normal,
      color: Color(int.parse(_textColor.replaceFirst('#', '0xFF'))),
    );
  }

  Future<void> _save() async {
    if (widget.userId == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Utilisateur non trouvé')));
      return;
    }
    setState(() => _isSaving = true);

    final now = DateTime.now().toIso8601String();
    if (widget.note == null) {
      final note = Note(
        title: _titleController.text.trim(),
        content: _contentController.text,
        createdAt: now,
        updatedAt: null,
        userId: widget.userId!,
        fontSize: _fontSize,
        bold: _bold,
        italic: _italic,
        fontFamily: _fontFamily,
        textColor: _textColor,
      );
      await DatabaseManager.instance.insertNote(note);
    } else {
      final n = widget.note!;
      n.title = _titleController.text.trim();
      n.content = _contentController.text;
      n.updatedAt = now;
      n.fontSize = _fontSize;
      n.bold = _bold;
      n.italic = _italic;
      n.fontFamily = _fontFamily;
      n.textColor = _textColor;
      await DatabaseManager.instance.updateNote(n);
    }

    if (!mounted) return;
    setState(() => _isSaving = false);
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final created = widget.note != null ? DateTime.tryParse(widget.note!.createdAt) ?? DateTime.now() : DateTime.now();
    final createdStr = '${created.day.toString().padLeft(2,'0')}/${created.month.toString().padLeft(2,'0')}/${created.year} ${created.hour.toString().padLeft(2,'0')}:${created.minute.toString().padLeft(2,'0')}';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Notes'),
        backgroundColor: const Color(0xFF1A73E8),
        leading: IconButton(icon: const Icon(Icons.arrow_back), onPressed: () => Navigator.of(context).pop(false)),
        actions: [
          IconButton(icon: const Icon(Icons.save), onPressed: _isSaving ? null : _save),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          children: [
            TextField(
              controller: _titleController,
              decoration: const InputDecoration(hintText: 'Titre', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 8),
            Align(alignment: Alignment.centerLeft, child: Text(createdStr, style: const TextStyle(fontSize: 12, color: Colors.grey))),
            const SizedBox(height: 8),
            Expanded(
              child: TextField(
                controller: _contentController,
                maxLines: null,
                expands: true,
                decoration: const InputDecoration(hintText: 'Prendre des notes', border: OutlineInputBorder()),
                style: _currentTextStyle(),
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                const Text('Taille'),
                Expanded(
                  child: Slider(min: 12, max: 32, value: _fontSize, onChanged: (v) => setState(() => _fontSize = v)),
                ),
              ],
            ),
            Row(
              children: [
                const Text('Police:'),
                const SizedBox(width: 8),
                DropdownButton<String>(
                  value: _fontFamily,
                  items: _fontChoices.map((f) => DropdownMenuItem(value: f, child: Text(f))).toList(),
                  onChanged: (v) => setState(() => _fontFamily = v ?? _fontChoices.first),
                ),
                const Spacer(),
                IconButton(icon: Icon(_bold ? Icons.format_bold : Icons.format_bold_outlined), onPressed: () => setState(() => _bold = !_bold)),
                IconButton(icon: Icon(_italic ? Icons.format_italic : Icons.format_italic_outlined), onPressed: () => setState(() => _italic = !_italic)),
                const SizedBox(width: 8),
                Row(
                  children: _colorChoices.map((hex) {
                    return GestureDetector(
                      onTap: () => setState(() => _textColor = hex),
                      child: Container(
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        width: 28,
                        height: 28,
                        decoration: BoxDecoration(
                          color: Color(int.parse(hex.replaceFirst('#', '0xFF'))),
                          shape: BoxShape.circle,
                          border: _textColor == hex ? Border.all(width: 2, color: Colors.black) : null,
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
            if (_isSaving) const LinearProgressIndicator(),
          ],
        ),
      ),
    );
  }
}
