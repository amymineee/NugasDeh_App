import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../models/task.dart';

class TaskProvider with ChangeNotifier {
  List<Task> tasks = [];
  List<Task> filteredTasks = [];

  bool isLoading = false;

  int completed = 0;
  int total = 0;
  int xp = 0;
  int level = 1;
  String badge = "Pemula 😴";

  final String baseUrl = "http://127.0.0.1:8000/api";

  // 🔥 XP BERDASARKAN PROGRESS
  void calculateXP() {
    total = tasks.length;
    completed = tasks.where((t) => t.isDone).length;

    if (total == 0) {
      xp = 0;
    } else {
      xp = ((completed / total) * 100).toInt();
    }

    level = (xp ~/ 20) + 1;

    if (xp == 100) {
      badge = "🏆 Sempurna!";
    } else if (xp >= 70) {
      badge = "🔥 Rajin";
    } else if (xp >= 40) {
      badge = "💪 Lumayan";
    } else {
      badge = "😴 Pemula";
    }
  }

  double get progress => xp / 100;

  String getCountdown(String? deadline) {
    if (deadline == null) return "";

    final now = DateTime.now();
    final due = DateTime.parse(deadline);
    final diff = due.difference(now);

    if (diff.isNegative) return "Telat ❌";

    return "${diff.inHours} jam lagi";
  }

  Future<void> fetchTasks(String token) async {
    isLoading = true;
    notifyListeners();

    final response = await http.get(Uri.parse("$baseUrl/tasks"));
    final data = jsonDecode(response.body);

    tasks = List<Task>.from(data.map((e) => Task.fromJson(e)));
    filteredTasks = tasks;

    calculateXP();

    isLoading = false;
    notifyListeners();
  }

  Future<void> addTask(String title, String description, String token) async {
    await http.post(
      Uri.parse("$baseUrl/tasks"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "title": title,
        "description": description,
        "is_done": false
      }),
    );

    await fetchTasks(token);
  }

  Future<void> toggleTask(Task task) async {
    task.isDone = !task.isDone;

    calculateXP();
    notifyListeners();

    await http.put(
      Uri.parse("$baseUrl/tasks/${task.id}"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({"is_done": task.isDone}),
    );
  }

  void searchTask(String keyword) {
    if (keyword.isEmpty) {
      filteredTasks = tasks;
    } else {
      filteredTasks = tasks.where((task) {
        return task.title.toLowerCase().contains(keyword.toLowerCase()) ||
            task.description.toLowerCase().contains(keyword.toLowerCase());
      }).toList();
    }
    notifyListeners();
  }
}