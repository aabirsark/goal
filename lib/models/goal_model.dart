import 'dart:convert';

enum GoalType { daily, weekly, monthly }

class Goal {
  final String id;
  final String title;
  final String description;
  final double targetValue;
  final double currentValue;
  final GoalType type;
  final DateTime startDate;
  final DateTime endDate;
  final bool isCompleted;

  Goal({
    required this.id,
    required this.title,
    this.description = '',
    required this.targetValue,
    this.currentValue = 0,
    required this.type,
    required this.startDate,
    required this.endDate,
    this.isCompleted = false,
  });

  double get progressPercentage {
    if (targetValue == 0) return 0;
    return (currentValue / targetValue * 100).clamp(0, 100);
  }

  Goal copyWith({
    String? id,
    String? title,
    String? description,
    double? targetValue,
    double? currentValue,
    GoalType? type,
    DateTime? startDate,
    DateTime? endDate,
    bool? isCompleted,
  }) {
    return Goal(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      targetValue: targetValue ?? this.targetValue,
      currentValue: currentValue ?? this.currentValue,
      type: type ?? this.type,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'targetValue': targetValue,
      'currentValue': currentValue,
      'type': type.name,
      'startDate': startDate.toIso8601String(),
      'endDate': endDate.toIso8601String(),
      'isCompleted': isCompleted,
    };
  }

  factory Goal.fromMap(Map<String, dynamic> map) {
    return Goal(
      id: map['id'],
      title: map['title'],
      description: map['description'] ?? '',
      targetValue: (map['targetValue'] as num).toDouble(),
      currentValue: (map['currentValue'] as num?)?.toDouble() ?? 0,
      type: GoalType.values.firstWhere((e) => e.name == map['type']),
      startDate: DateTime.parse(map['startDate']),
      endDate: DateTime.parse(map['endDate']),
      isCompleted: map['isCompleted'] ?? false,
    );
  }

  String toJson() => json.encode(toMap());

  factory Goal.fromJson(String source) => Goal.fromMap(json.decode(source));
}
