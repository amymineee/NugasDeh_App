import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/task_model.dart';

class ApiService {
  final String baseUrl = "http://localhost:8000/api";

  Future<List<Task>> getTasks(String token) async {
    final response = await http.get(
      Uri.parse("$baseUrl/tasks"),
      headers: {
        "Authorization": "Bearer $token",
      },
    );

    if (response.statusCode == 200) {
      List data = json.decode(response.body);
      return data.map((e) => Task(
        id: e['id'],
        title: e['title'],
        description: e['description'],
      )).toList();
    } else {
      throw Exception("Gagal ambil data");
    }
  }

  Future<void> addTask(String token, String title, String desc) async {
    await http.post(
      Uri.parse("$baseUrl/tasks"),
      headers: {
        "Authorization": "Bearer $token",
      },
      body: {
        "title": title,
        "description": desc,
      },
    );
  }
}