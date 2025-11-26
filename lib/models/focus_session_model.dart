import 'dart:convert';

class TimerPreset {
  final String name;
  final int focusMinutes;
  final int breakMinutes;

  TimerPreset({
    required this.name,
    required this.focusMinutes,
    required this.breakMinutes,
  });

  static final presets = [
    TimerPreset(name: '25-5', focusMinutes: 25, breakMinutes: 5),
    TimerPreset(name: '45-10', focusMinutes: 45, breakMinutes: 10),
    TimerPreset(name: '90-15', focusMinutes: 90, breakMinutes: 15),
  ];
}

class FocusSession {
  final String id;
  final String? taskId;
  final String? taskTitle;
  final DateTime startTime;
  final DateTime? endTime;
  final int durationMinutes;
  final String preset;
  final bool isCompleted;

  FocusSession({
    required this.id,
    this.taskId,
    this.taskTitle,
    required this.startTime,
    this.endTime,
    required this.durationMinutes,
    required this.preset,
    this.isCompleted = false,
  });

  FocusSession copyWith({
    String? id,
    String? taskId,
    String? taskTitle,
    DateTime? startTime,
    DateTime? endTime,
    int? durationMinutes,
    String? preset,
    bool? isCompleted,
  }) {
    return FocusSession(
      id: id ?? this.id,
      taskId: taskId ?? this.taskId,
      taskTitle: taskTitle ?? this.taskTitle,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      durationMinutes: durationMinutes ?? this.durationMinutes,
      preset: preset ?? this.preset,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'taskId': taskId,
      'taskTitle': taskTitle,
      'startTime': startTime.toIso8601String(),
      'endTime': endTime?.toIso8601String(),
      'durationMinutes': durationMinutes,
      'preset': preset,
      'isCompleted': isCompleted,
    };
  }

  factory FocusSession.fromMap(Map<String, dynamic> map) {
    return FocusSession(
      id: map['id'],
      taskId: map['taskId'],
      taskTitle: map['taskTitle'],
      startTime: DateTime.parse(map['startTime']),
      endTime: map['endTime'] != null ? DateTime.parse(map['endTime']) : null,
      durationMinutes: map['durationMinutes'],
      preset: map['preset'],
      isCompleted: map['isCompleted'] ?? false,
    );
  }

  String toJson() => json.encode(toMap());

  factory FocusSession.fromJson(String source) =>
      FocusSession.fromMap(json.decode(source));
}
