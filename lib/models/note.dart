class Note {
  int? id;
  String? title;
  String? content;
  String createdAt;
  String? updatedAt;
  int userId;

  double fontSize;
  bool bold;
  bool italic;
  String fontFamily;
  String textColor;

  Note({
    this.id,
    this.title,
    this.content,
    required this.createdAt,
    this.updatedAt,
    required this.userId,
    this.fontSize = 16.0,
    this.bold = false,
    this.italic = false,
    this.fontFamily = 'Roboto',
    this.textColor = '#000000',
  });

  Map<String, dynamic> toMap() {
    final map = <String, dynamic>{
      'title': title,
      'content': content,
      'created_at': createdAt,
      'updated_at': updatedAt,
      'user_id': userId,
      'font_size': fontSize,
      'bold': bold ? 1 : 0,
      'italic': italic ? 1 : 0,
      'font_family': fontFamily,
      'text_color': textColor,
    };
    if (id != null) map['id'] = id;
    return map;
  }

  factory Note.fromMap(Map<String, dynamic> map) {
    return Note(
      id: map['id'] as int?,
      title: map['title'] as String?,
      content: map['content'] as String?,
      createdAt: map['created_at'] as String,
      updatedAt: map['updated_at'] as String?,
      userId: map['user_id'] as int,
      fontSize: (map['font_size'] is num) ? (map['font_size'] as num).toDouble() : double.tryParse('${map['font_size']}') ?? 16.0,
      bold: (map['bold'] == 1 || map['bold'] == '1'),
      italic: (map['italic'] == 1 || map['italic'] == '1'),
      fontFamily: (map['font_family'] as String?) ?? 'Roboto',
      textColor: (map['text_color'] as String?) ?? '#000000',
    );
  }
}
