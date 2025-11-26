import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:task_strategy_app/models/task_model.dart';

class TaskProvider extends ChangeNotifier {
  List<Task> _tasks = [];

  List<Task> get tasks => _tasks;
  List<Task> get pendingTasks =>
      _tasks.where((t) => t.status != TaskStatus.done).toList();
  List<Task> get completedTasks =>
      _tasks.where((t) => t.status == TaskStatus.done).toList();

  TaskProvider() {
    _loadTasks();
  }

  Future<void> _loadTasks() async {
    final prefs = await SharedPreferences.getInstance();
    final String? tasksString = prefs.getString('tasks');
    if (tasksString != null) {
      // Decode list of JSON strings
      // Note: If stored as a JSON list string, decode accordingly.
      // Simple approach: Store as List<String>
      final List<String> taskList = prefs.getStringList('tasks_list') ?? [];
      _tasks = taskList.map((t) => Task.fromJson(t)).toList();
      notifyListeners();
    }
  }

  Future<void> _saveTasks() async {
    final prefs = await SharedPreferences.getInstance();
    final List<String> taskList = _tasks.map((t) => t.toJson()).toList();
    await prefs.setStringList('tasks_list', taskList);
  }

  void addTask(
    String title,
    String description,
    DateTime? dueDate,
    TaskPriority priority,
    TaskStatus status,
  ) {
    final newTask = Task(
      id: DateTime.now().toIso8601String(),
      title: title,
      description: description,
      createdAt: DateTime.now(),
      dueDate: dueDate,
      status: status,
      priority: priority,
    );
    _tasks.add(newTask);
    _saveTasks();
    notifyListeners();
  }

  void updateTask(
    String id, {
    String? title,
    String? description,
    DateTime? dueDate,
    TaskPriority? priority,
    TaskStatus? status,
  }) {
    final index = _tasks.indexWhere((t) => t.id == id);
    if (index != -1) {
      _tasks[index] = _tasks[index].copyWith(
        title: title,
        description: description,
        dueDate: dueDate,
        priority: priority,
        status: status,
      );
      _saveTasks();
      notifyListeners();
    }
  }

  void toggleTask(String id) {
    final index = _tasks.indexWhere((t) => t.id == id);
    if (index != -1) {
      final currentStatus = _tasks[index].status;
      final newStatus =
          currentStatus == TaskStatus.done ? TaskStatus.todo : TaskStatus.done;

      _tasks[index] = _tasks[index].copyWith(status: newStatus);
      _saveTasks();
      notifyListeners();
    }
  }

  void deleteTask(String id) {
    _tasks.removeWhere((t) => t.id == id);
    _saveTasks();
    notifyListeners();
  }
}
