class Task {
  final int id;
  final String title;
  final String description;
  final String? deadline;

  int hp; // 🔥 HP system
  bool isDone;

  Task({
    required this.id,
    required this.title,
    required this.description,
    required this.isDone,
    this.deadline,
    this.hp = 100,
  });

  factory Task.fromJson(Map<String, dynamic> json) {
    return Task(
      id: json['id'],
      title: json['title'],
      description: json['description'],
      isDone: json['is_done'] ?? false,
      deadline: json['deadline'],
      hp: json['hp'] ?? 100,
    );
  }
}