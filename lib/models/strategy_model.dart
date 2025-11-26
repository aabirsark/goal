import 'dart:convert';

class StrategyStep {
  final String id;
  final String title;
  final bool isCompleted;

  StrategyStep({
    required this.id,
    required this.title,
    this.isCompleted = false,
  });

  StrategyStep copyWith({
    String? id,
    String? title,
    bool? isCompleted,
  }) {
    return StrategyStep(
      id: id ?? this.id,
      title: title ?? this.title,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'isCompleted': isCompleted,
    };
  }

  factory StrategyStep.fromMap(Map<String, dynamic> map) {
    return StrategyStep(
      id: map['id'],
      title: map['title'],
      isCompleted: map['isCompleted'] ?? false,
    );
  }
}

class Strategy {
  final String id;
  final String title;
  final String goal;
  final List<StrategyStep> steps;
  final DateTime createdAt;

  Strategy({
    required this.id,
    required this.title,
    required this.goal,
    required this.steps,
    required this.createdAt,
  });

  Strategy copyWith({
    String? id,
    String? title,
    String? goal,
    List<StrategyStep>? steps,
    DateTime? createdAt,
  }) {
    return Strategy(
      id: id ?? this.id,
      title: title ?? this.title,
      goal: goal ?? this.goal,
      steps: steps ?? this.steps,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'goal': goal,
      'steps': steps.map((x) => x.toMap()).toList(),
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory Strategy.fromMap(Map<String, dynamic> map) {
    return Strategy(
      id: map['id'],
      title: map['title'],
      goal: map['goal'],
      steps: List<StrategyStep>.from(
          map['steps']?.map((x) => StrategyStep.fromMap(x)) ?? []),
      createdAt: DateTime.parse(map['createdAt']),
    );
  }

  String toJson() => json.encode(toMap());

  factory Strategy.fromJson(String source) =>
      Strategy.fromMap(json.decode(source));
}
