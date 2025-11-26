import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:task_strategy_app/models/strategy_model.dart';

class StrategyProvider extends ChangeNotifier {
  List<Strategy> _strategies = [];

  List<Strategy> get strategies => _strategies;

  StrategyProvider() {
    _loadStrategies();
  }

  Future<void> _loadStrategies() async {
    final prefs = await SharedPreferences.getInstance();
    final List<String> strategyList =
        prefs.getStringList('strategies_list') ?? [];
    _strategies = strategyList.map((s) => Strategy.fromJson(s)).toList();
    notifyListeners();
  }

  Future<void> _saveStrategies() async {
    final prefs = await SharedPreferences.getInstance();
    final List<String> strategyList =
        _strategies.map((s) => s.toJson()).toList();
    await prefs.setStringList('strategies_list', strategyList);
  }

  void addStrategy(String title, String goal, List<String> steps) {
    final newStrategy = Strategy(
      id: DateTime.now().toIso8601String(),
      title: title,
      goal: goal,
      steps: steps
          .map((s) => StrategyStep(
                id: DateTime.now().millisecondsSinceEpoch.toString() + s,
                title: s,
              ))
          .toList(),
      createdAt: DateTime.now(),
    );
    _strategies.add(newStrategy);
    _saveStrategies();
    notifyListeners();
  }

  void toggleStep(String strategyId, String stepId) {
    final index = _strategies.indexWhere((s) => s.id == strategyId);
    if (index != -1) {
      final strategy = _strategies[index];
      final stepIndex = strategy.steps.indexWhere((s) => s.id == stepId);
      if (stepIndex != -1) {
        final updatedSteps = List<StrategyStep>.from(strategy.steps);
        updatedSteps[stepIndex] = updatedSteps[stepIndex]
            .copyWith(isCompleted: !updatedSteps[stepIndex].isCompleted);
        
        _strategies[index] = strategy.copyWith(steps: updatedSteps);
        _saveStrategies();
        notifyListeners();
      }
    }
  }

  void deleteStrategy(String id) {
    _strategies.removeWhere((s) => s.id == id);
    _saveStrategies();
    notifyListeners();
  }
}
