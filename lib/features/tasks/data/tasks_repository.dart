import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';
import 'package:mime/mime.dart';

import '../../../config/supabase_bootstrap.dart';
import '../../../services/task_upload_file.dart';
import 'task.dart';

class TasksRepository {
  SupabaseClient get _client => SupabaseBootstrap.client;
  static final _uuid = Uuid();
  static List<Task> _local = _seedLocal();

  static List<Task> _seedLocal() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    DateTime at(int hour) => today.copyWith(hour: hour);
    final todayTasks = <Task>[
      Task(
        id: 'local-1',
        title: 'Morning Workout',
        description: null,
        isCompleted: false,
        category: 'Sport',
        dueTime: at(8),
        createdAt: now,
        files: const [],
      ),
      Task(
        id: 'local-2',
        title: 'Reading Book',
        description: null,
        isCompleted: false,
        category: 'Education',
        dueTime: at(10),
        createdAt: now,
        files: const [],
      ),
      Task(
        id: 'local-3',
        title: 'Job Tasks',
        description: null,
        isCompleted: false,
        category: 'Job',
        dueTime: at(11),
        createdAt: now,
        files: const [],
      ),
      Task(
        id: 'local-4',
        title: 'Eating Breakfast',
        description: null,
        isCompleted: true,
        category: 'Healthy',
        dueTime: at(6),
        createdAt: now,
        files: const [],
      ),
      Task(
        id: 'local-5',
        title: 'Healthy Snack',
        description: null,
        isCompleted: true,
        category: 'Healthy',
        dueTime: at(9),
        createdAt: now,
        files: const [],
      ),
      Task(
        id: 'local-6',
        title: 'Design Review',
        description: null,
        isCompleted: true,
        category: 'Design',
        dueTime: at(12),
        createdAt: now,
        files: const [],
      ),
      Task(
        id: 'local-7',
        title: 'Water Break',
        description: null,
        isCompleted: true,
        category: 'Healthy',
        dueTime: at(13),
        createdAt: now,
        files: const [],
      ),
      Task(
        id: 'local-8',
        title: 'Education Video',
        description: null,
        isCompleted: true,
        category: 'Education',
        dueTime: at(15),
        createdAt: now,
        files: const [],
      ),
      Task(
        id: 'local-9',
        title: 'Sport Stretch',
        description: null,
        isCompleted: true,
        category: 'Sport',
        dueTime: at(17),
        createdAt: now,
        files: const [],
      ),
      Task(
        id: 'local-10',
        title: 'Wrap-up Notes',
        description: null,
        isCompleted: true,
        category: 'Job',
        dueTime: at(19),
        createdAt: now,
        files: const [],
      ),
    ];

    final weeklyExtra = <Task>[];
    for (var i = 0; i < 28; i++) {
      final due = today
          .add(Duration(days: (i % 6) + 1))
          .copyWith(hour: 9 + (i % 8));
      final completed = i < 25;
      weeklyExtra.add(
        Task(
          id: 'local-week-$i',
          title: completed
              ? 'Weekly Completed ${i + 1}'
              : 'Weekly Pending ${i - 24}',
          description: null,
          isCompleted: completed,
          category: completed ? 'More' : 'Job',
          files: const [],
          dueTime: due,
          createdAt: now,
        ),
      );
    }

    return [...todayTasks, ...weeklyExtra];
  }

  Future<List<Task>> fetchTasks() async {
    if (!SupabaseBootstrap.isConfigured) {
      return _local;
    }
    final rows = await _client
        .from('tasks')
        .select()
        .order('is_completed', ascending: true)
        .order('due_time', ascending: true, nullsFirst: false)
        .order('created_at', ascending: false);

    return (rows as List<dynamic>)
        .cast<Map<String, dynamic>>()
        .map(Task.fromJson)
        .toList();
  }

  Future<Task> createTask({
    required String title,
    String? description,
    required String category,
    DateTime? dueTime,
  }) async {
    if (!SupabaseBootstrap.isConfigured) {
      final now = DateTime.now();
      final created = Task(
        id: _uuid.v4(),
        title: title,
        description: description,
        isCompleted: false,
        category: category,
        dueTime: dueTime,
        createdAt: now,
        files: const [],
      );
      _local = [created, ..._local];
      return created;
    }
    final row = await _client
        .from('tasks')
        .insert({
          'title': title,
          'description': description,
          'is_completed': false,
          'category': category,
          'due_time': dueTime?.toIso8601String(),
        })
        .select()
        .single();

    return Task.fromJson(row);
  }

  Future<Task> updateTask(Task task) async {
    if (!SupabaseBootstrap.isConfigured) {
      _local = _local
          .map((t) => t.id == task.id ? task : t)
          .toList(growable: false);
      return task;
    }
    final row = await _client
        .from('tasks')
        .update(task.toUpdateJson())
        .eq('id', task.id)
        .select()
        .single();
    return Task.fromJson(row);
  }

  Future<Task> updateTaskFiles({
    required String taskId,
    required List<TaskFile> files,
  }) async {
    if (!SupabaseBootstrap.isConfigured) {
      _local = _local
          .map((t) => t.id == taskId ? t.copyWith(files: files) : t)
          .toList(growable: false);
      return _local.firstWhere((t) => t.id == taskId);
    }

    final row = await _client
        .from('tasks')
        .update({'files': files.map((f) => f.toJson()).toList(growable: false)})
        .eq('id', taskId)
        .select()
        .single();
    return Task.fromJson(row);
  }

  Future<List<TaskFile>> uploadTaskFiles({
    required String taskId,
    required List<TaskUploadFile> files,
  }) async {
    if (!SupabaseBootstrap.isConfigured) {
      return files
          .map(
            (f) => TaskFile(
              name: f.name,
              storagePath: 'local',
              url: null,
              size: f.size,
              mimeType: f.mimeType,
            ),
          )
          .toList(growable: false);
    }

    final bucket = _client.storage.from('task-files');
    final uploaded = <TaskFile>[];
    for (final file in files) {
      final safeName = file.name.replaceAll(RegExp(r'[^A-Za-z0-9._-]'), '_');
      final storagePath = 'tasks/$taskId/${_uuid.v4()}_$safeName';
      final mimeType =
          file.mimeType ??
          lookupMimeType(file.name) ??
          'application/octet-stream';
      await bucket.uploadBinary(
        storagePath,
        file.bytes,
        fileOptions: FileOptions(contentType: mimeType),
      );
      final url = bucket.getPublicUrl(storagePath);
      uploaded.add(
        TaskFile(
          name: file.name,
          storagePath: storagePath,
          url: url,
          size: file.size,
          mimeType: mimeType,
        ),
      );
    }
    return uploaded;
  }

  Future<void> deleteTask(String id) async {
    if (!SupabaseBootstrap.isConfigured) {
      _local = _local.where((t) => t.id != id).toList(growable: false);
      return;
    }
    await _client.from('tasks').delete().eq('id', id);
  }
}
