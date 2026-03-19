import 'package:flutter/foundation.dart';

import '../../../services/task_upload_file.dart';
import '../data/task.dart';
import '../data/tasks_repository.dart';

class TasksController extends ChangeNotifier {
  TasksController(this._repo);

  final TasksRepository _repo;

  bool _loading = false;
  String? _error;
  List<Task> _tasks = const [];

  bool get loading => _loading;
  String? get error => _error;
  List<Task> get tasks => _tasks;

  Future<void> load() async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      _tasks = await _repo.fetchTasks();
    } catch (e) {
      _error = e.toString();
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<void> addTask({
    required String title,
    String? description,
    required String category,
    DateTime? dueTime,
    List<TaskUploadFile> files = const [],
  }) async {
    _error = null;
    notifyListeners();
    try {
      final created = await _repo.createTask(
        title: title,
        description: description,
        category: category,
        dueTime: dueTime,
      );
      var next = created;
      if (files.isNotEmpty) {
        final uploaded = await _repo.uploadTaskFiles(
          taskId: created.id,
          files: files,
        );
        next = await _repo.updateTaskFiles(taskId: created.id, files: uploaded);
      }
      _tasks = [next, ..._tasks.where((t) => t.id != next.id)];
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      rethrow;
    }
  }

  Future<void> toggleCompleted(Task task) async {
    final updated = task.copyWith(isCompleted: !task.isCompleted);
    _tasks = _tasks
        .map((t) => t.id == task.id ? updated : t)
        .toList(growable: false);
    notifyListeners();
    try {
      await _repo.updateTask(updated);
      await load();
    } catch (_) {
      await load();
    }
  }

  Future<void> deleteById(String id) async {
    _tasks = _tasks.where((t) => t.id != id).toList(growable: false);
    notifyListeners();
    try {
      await _repo.deleteTask(id);
    } catch (_) {}
    await load();
  }

  List<Task> tasksForDay(DateTime day) {
    final start = DateTime(day.year, day.month, day.day);
    final end = start.add(const Duration(days: 1));
    return _tasks
        .where((t) {
          final due = t.dueTime;
          if (due == null) return false;
          return !due.isBefore(start) && due.isBefore(end);
        })
        .toList(growable: false);
  }

  double progressFor(List<Task> tasks) {
    if (tasks.isEmpty) return 0;
    final completed = tasks.where((t) => t.isCompleted).length;
    return completed / tasks.length;
  }

  int completedCount(List<Task> tasks) =>
      tasks.where((t) => t.isCompleted).length;
}
