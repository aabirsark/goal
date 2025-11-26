import 'dart:convert';

enum TaskStatus { todo, inProgress, inReview, done }

enum TaskPriority { high, medium, low }

class Task {
  final String id;
  final String title;
  final String description;
  final TaskStatus status;
  final TaskPriority priority;
  final DateTime createdAt;
  final DateTime? dueDate;
  final int commentsCount;
  final int attachmentsCount;
  final List<String> assignees;
  final List<String> tags;

  // Helper getter for backward compatibility if needed, though we should migrate usage
  bool get isDone => status == TaskStatus.done;

  Task({
    required this.id,
    required this.title,
    this.description = '',
    this.status = TaskStatus.todo,
    this.priority = TaskPriority.medium,
    required this.createdAt,
    this.dueDate,
    this.commentsCount = 0,
    this.attachmentsCount = 0,
    this.assignees = const [],
    this.tags = const [],
  });

  Task copyWith({
    String? id,
    String? title,
    String? description,
    TaskStatus? status,
    TaskPriority? priority,
    DateTime? createdAt,
    DateTime? dueDate,
    int? commentsCount,
    int? attachmentsCount,
    List<String>? assignees,
    List<String>? tags,
  }) {
    return Task(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      status: status ?? this.status,
      priority: priority ?? this.priority,
      createdAt: createdAt ?? this.createdAt,
      dueDate: dueDate ?? this.dueDate,
      commentsCount: commentsCount ?? this.commentsCount,
      attachmentsCount: attachmentsCount ?? this.attachmentsCount,
      assignees: assignees ?? this.assignees,
      tags: tags ?? this.tags,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'status': status.index,
      'priority': priority.index,
      'createdAt': createdAt.toIso8601String(),
      'dueDate': dueDate?.toIso8601String(),
      'commentsCount': commentsCount,
      'attachmentsCount': attachmentsCount,
      'assignees': assignees,
      'tags': tags,
    };
  }

  factory Task.fromMap(Map<String, dynamic> map) {
    return Task(
      id: map['id'],
      title: map['title'],
      description: map['description'] ?? '',
      status:
          map['status'] != null
              ? TaskStatus.values[map['status']]
              : (map['isDone'] == true ? TaskStatus.done : TaskStatus.todo),
      priority:
          map['priority'] != null
              ? TaskPriority.values[map['priority']]
              : TaskPriority.medium,
      createdAt: DateTime.parse(map['createdAt']),
      dueDate: map['dueDate'] != null ? DateTime.parse(map['dueDate']) : null,
      commentsCount: map['commentsCount'] ?? 0,
      attachmentsCount: map['attachmentsCount'] ?? 0,
      assignees: List<String>.from(map['assignees'] ?? []),
      tags: List<String>.from(map['tags'] ?? []),
    );
  }

  String toJson() => json.encode(toMap());

  factory Task.fromJson(String source) => Task.fromMap(json.decode(source));
}
