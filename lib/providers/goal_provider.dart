import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:task_strategy_app/models/goal_model.dart';

class GoalProvider extends ChangeNotifier {
  List<Goal> _goals = [];

  List<Goal> get goals => _goals;
  List<Goal> get dailyGoals =>
      _goals.where((g) => g.type == GoalType.daily).toList();
  List<Goal> get weeklyGoals =>
      _goals.where((g) => g.type == GoalType.weekly).toList();
  List<Goal> get monthlyGoals =>
      _goals.where((g) => g.type == GoalType.monthly).toList();

  Goal? get currentDailyGoal {
    final today = DateTime.now();
    return dailyGoals.where((g) {
          return g.startDate.isBefore(today) && g.endDate.isAfter(today);
        }).isNotEmpty
        ? dailyGoals.first
        : null;
  }

  Goal? get currentWeeklyGoal {
    final today = DateTime.now();
    return weeklyGoals.where((g) {
          return g.startDate.isBefore(today) && g.endDate.isAfter(today);
        }).isNotEmpty
        ? weeklyGoals.first
        : null;
  }

  Goal? get currentMonthlyGoal {
    final today = DateTime.now();
    return monthlyGoals.where((g) {
          return g.startDate.isBefore(today) && g.endDate.isAfter(today);
        }).isNotEmpty
        ? monthlyGoals.first
        : null;
  }

  GoalProvider() {
    _loadGoals();
  }

  Future<void> _loadGoals() async {
    final prefs = await SharedPreferences.getInstance();
    final List<String> goalList = prefs.getStringList('goals_list') ?? [];
    _goals = goalList.map((g) => Goal.fromJson(g)).toList();
    notifyListeners();
  }

  Future<void> _saveGoals() async {
    final prefs = await SharedPreferences.getInstance();
    final List<String> goalList = _goals.map((g) => g.toJson()).toList();
    await prefs.setStringList('goals_list', goalList);
  }

  void addGoal(Goal goal) {
    _goals.add(goal);
    _saveGoals();
    notifyListeners();
  }

  void updateGoal(
    String id, {
    String? title,
    String? description,
    double? targetValue,
    double? currentValue,
    bool? isCompleted,
  }) {
    final index = _goals.indexWhere((g) => g.id == id);
    if (index != -1) {
      _goals[index] = _goals[index].copyWith(
        title: title,
        description: description,
        targetValue: targetValue,
        currentValue: currentValue,
        isCompleted: isCompleted,
      );
      _saveGoals();
      notifyListeners();
    }
  }

  void incrementGoalProgress(String id, double value) {
    final index = _goals.indexWhere((g) => g.id == id);
    if (index != -1) {
      final newValue = _goals[index].currentValue + value;
      final isCompleted = newValue >= _goals[index].targetValue;
      _goals[index] = _goals[index].copyWith(
        currentValue: newValue,
        isCompleted: isCompleted,
      );
      _saveGoals();
      notifyListeners();
    }
  }

  void deleteGoal(String id) {
    _goals.removeWhere((g) => g.id == id);
    _saveGoals();
    notifyListeners();
  }

  List<Map<String, dynamic>> getProgressHistory(GoalType type, int days) {
    // Return progress data for graphs
    final history = <Map<String, dynamic>>[];
    final now = DateTime.now();

    for (int i = days - 1; i >= 0; i--) {
      final date = now.subtract(Duration(days: i));
      final goalsOnDate =
          _goals.where((g) {
            return g.type == type &&
                g.startDate.isBefore(date) &&
                g.endDate.isAfter(date);
          }).toList();

      double totalProgress = 0;
      if (goalsOnDate.isNotEmpty) {
        totalProgress =
            goalsOnDate
                .map((g) => g.progressPercentage)
                .reduce((a, b) => a + b) /
            goalsOnDate.length;
      }

      history.add({'date': date, 'progress': totalProgress});
    }

    return history;
  }
}
