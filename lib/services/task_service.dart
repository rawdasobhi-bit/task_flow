import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'auth_service.dart';

class Task {
  String title;
  bool done;

  Task({required this.title, this.done = false});

  Map<String, dynamic> toMap() => {'title': title, 'done': done};

  factory Task.fromMap(Map<String, dynamic> map) {
    return Task(
      title: map['title'] ?? '',
      done: map['done'] ?? false,
    );
  }
}

class TaskService {
  // كل يوزر له مهامه الخاصة، المفتاح بيعتمد على إيميله
  static Future<String> _key() async {
    final user = await AuthService.currentUser();
    return 'tasks_${user?['email'] ?? 'guest'}';
  }

  static Future<List<Task>> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(await _key());
    if (raw == null) return [];
    final list = jsonDecode(raw) as List;
    return list
        .map((e) => Task.fromMap(Map<String, dynamic>.from(e)))
        .toList();
  }

  static Future<void> save(List<Task> tasks) async {
    final prefs = await SharedPreferences.getInstance();
    final data = tasks.map((t) => t.toMap()).toList();
    await prefs.setString(await _key(), jsonEncode(data));
  }
}