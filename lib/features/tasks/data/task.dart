class Task {
  final String id;
  final String title;
  final String? description;
  final bool isCompleted;
  final String category;
  final DateTime? dueTime;
  final DateTime createdAt;
  final List<TaskFile> files;

  const Task({
    required this.id,
    required this.title,
    required this.description,
    required this.isCompleted,
    required this.category,
    required this.dueTime,
    required this.createdAt,
    required this.files,
  });

  factory Task.fromJson(Map<String, dynamic> json) {
    final rawFiles = json['files'];
    final files = rawFiles is List
        ? rawFiles
              .whereType<Map<String, dynamic>>()
              .map(TaskFile.fromJson)
              .toList(growable: false)
        : const <TaskFile>[];
    return Task(
      id: json['id'] as String,
      title: (json['title'] as String?) ?? '',
      description: json['description'] as String?,
      isCompleted: (json['is_completed'] as bool?) ?? false,
      category: (json['category'] as String?) ?? 'More',
      dueTime: json['due_time'] == null
          ? null
          : DateTime.parse(json['due_time'] as String),
      createdAt: DateTime.parse(json['created_at'] as String),
      files: files,
    );
  }

  Map<String, dynamic> toInsertJson() {
    return {
      'title': title,
      'description': description,
      'is_completed': isCompleted,
      'category': category,
      'due_time': dueTime?.toIso8601String(),
    };
  }

  Map<String, dynamic> toUpdateJson() {
    return {
      'title': title,
      'description': description,
      'is_completed': isCompleted,
      'category': category,
      'due_time': dueTime?.toIso8601String(),
    };
  }

  Task copyWith({
    String? id,
    String? title,
    String? description,
    bool? isCompleted,
    String? category,
    DateTime? dueTime,
    DateTime? createdAt,
    List<TaskFile>? files,
  }) {
    return Task(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      isCompleted: isCompleted ?? this.isCompleted,
      category: category ?? this.category,
      dueTime: dueTime ?? this.dueTime,
      createdAt: createdAt ?? this.createdAt,
      files: files ?? this.files,
    );
  }
}

class TaskFile {
  final String name;
  final String storagePath;
  final String? url;
  final int size;
  final String? mimeType;

  const TaskFile({
    required this.name,
    required this.storagePath,
    required this.url,
    required this.size,
    required this.mimeType,
  });

  factory TaskFile.fromJson(Map<String, dynamic> json) {
    return TaskFile(
      name: (json['name'] as String?) ?? '',
      storagePath: (json['storage_path'] as String?) ?? '',
      url: json['url'] as String?,
      size: (json['size'] as num?)?.toInt() ?? 0,
      mimeType: json['mime_type'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'storage_path': storagePath,
      'url': url,
      'size': size,
      'mime_type': mimeType,
    };
  }
}
