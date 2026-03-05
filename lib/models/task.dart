class Task {
  int? id;
  String title;
  bool done;
  String createdAt;
  int userId;

  Task({this.id, required this.title, this.done = false, required this.createdAt, required this.userId});

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'done': done ? 1 : 0,
      'created_at': createdAt,
      'user_id': userId,
    };
  }

  factory Task.fromMap(Map<String, dynamic> map) {
    return Task(
      id: map['id'] as int?,
      title: map['title'] as String,
      done: (map['done'] as int) == 1,
      createdAt: map['created_at'] as String,
      userId: map['user_id'] as int,
    );
  }
}
