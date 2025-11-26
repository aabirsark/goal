import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:task_strategy_app/models/focus_session_model.dart';

class FocusProvider extends ChangeNotifier {
  Timer? _timer;
  int _remainingSeconds = 0;
  bool _isRunning = false;
  bool _isBreakTime = false;
  TimerPreset _selectedPreset = TimerPreset.presets[0];
  String? _selectedTaskId;
  String? _selectedTaskTitle;
  FocusSession? _currentSession;
  List<FocusSession> _sessions = [];

  // Getters
  int get remainingSeconds => _remainingSeconds;
  bool get isRunning => _isRunning;
  bool get isBreakTime => _isBreakTime;
  TimerPreset get selectedPreset => _selectedPreset;
  String? get selectedTaskId => _selectedTaskId;
  String? get selectedTaskTitle => _selectedTaskTitle;
  List<FocusSession> get sessions => _sessions;

  int get totalSeconds =>
      _isBreakTime
          ? _selectedPreset.breakMinutes * 60
          : _selectedPreset.focusMinutes * 60;

  double get progress =>
      totalSeconds > 0 ? _remainingSeconds / totalSeconds : 0;

  String get timeDisplay {
    final minutes = _remainingSeconds ~/ 60;
    final seconds = _remainingSeconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  FocusProvider() {
    _loadSessions();
    _resetTimer();
  }

  Future<void> _loadSessions() async {
    final prefs = await SharedPreferences.getInstance();
    final List<String> sessionList =
        prefs.getStringList('focus_sessions') ?? [];
    _sessions = sessionList.map((s) => FocusSession.fromJson(s)).toList();
    notifyListeners();
  }

  Future<void> _saveSessions() async {
    final prefs = await SharedPreferences.getInstance();
    final List<String> sessionList = _sessions.map((s) => s.toJson()).toList();
    await prefs.setStringList('focus_sessions', sessionList);
  }

  void setPreset(TimerPreset preset) {
    if (!_isRunning) {
      _selectedPreset = preset;
      _resetTimer();
      notifyListeners();
    }
  }

  void setTask(String? taskId, String? taskTitle) {
    _selectedTaskId = taskId;
    _selectedTaskTitle = taskTitle;
    notifyListeners();
  }

  void start() {
    if (_isRunning) return;

    _isRunning = true;

    // Create new session if starting focus time
    if (!_isBreakTime && _currentSession == null) {
      _currentSession = FocusSession(
        id: DateTime.now().toIso8601String(),
        taskId: _selectedTaskId,
        taskTitle: _selectedTaskTitle,
        startTime: DateTime.now(),
        durationMinutes: _selectedPreset.focusMinutes,
        preset: _selectedPreset.name,
      );
    }

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_remainingSeconds > 0) {
        _remainingSeconds--;
        notifyListeners(); // This updates dashboard every second
      } else {
        _onTimerComplete();
      }
    });

    notifyListeners();
  }

  void pause() {
    _timer?.cancel();
    _isRunning = false;
    notifyListeners();
  }

  void reset() {
    _timer?.cancel();
    _isRunning = false;
    _isBreakTime = false;
    _currentSession = null;
    _resetTimer();
    notifyListeners();
  }

  void skip() {
    _timer?.cancel();
    _onTimerComplete();
  }

  void _resetTimer() {
    _remainingSeconds =
        _isBreakTime
            ? _selectedPreset.breakMinutes * 60
            : _selectedPreset.focusMinutes * 60;
  }

  void _onTimerComplete() {
    _timer?.cancel();
    _isRunning = false;

    if (!_isBreakTime) {
      // Focus session completed
      if (_currentSession != null) {
        final completedSession = _currentSession!.copyWith(
          endTime: DateTime.now(),
          isCompleted: true,
        );
        _sessions.insert(0, completedSession);
        _saveSessions();
        _currentSession = null;
      }

      // Switch to break
      _isBreakTime = true;
      _resetTimer();
    } else {
      // Break completed, back to focus
      _isBreakTime = false;
      _resetTimer();
    }

    notifyListeners();
  }

  // Statistics
  int getTotalFocusMinutes({DateTime? date}) {
    final targetDate = date ?? DateTime.now();
    final sessionsForDate = _sessions.where((s) {
      return s.isCompleted &&
          s.startTime.year == targetDate.year &&
          s.startTime.month == targetDate.month &&
          s.startTime.day == targetDate.day;
    });

    return sessionsForDate.fold(0, (sum, s) => sum + s.durationMinutes);
  }

  List<Map<String, dynamic>> getFocusHistory(int days) {
    final history = <Map<String, dynamic>>[];
    final now = DateTime.now();

    for (int i = days - 1; i >= 0; i--) {
      final date = now.subtract(Duration(days: i));
      final minutes = getTotalFocusMinutes(date: date);

      history.add({'date': date, 'minutes': minutes});
    }

    return history;
  }

  int get todayFocusMinutes => getTotalFocusMinutes();
  int get todaySessionsCount =>
      _sessions.where((s) {
        final today = DateTime.now();
        return s.isCompleted &&
            s.startTime.year == today.year &&
            s.startTime.month == today.month &&
            s.startTime.day == today.day;
      }).length;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
