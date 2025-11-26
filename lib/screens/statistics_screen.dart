import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:task_strategy_app/providers/goal_provider.dart';
import 'package:task_strategy_app/models/goal_model.dart';
import 'package:task_strategy_app/widgets/animated_line_chart.dart';
import 'package:task_strategy_app/theme/theme.dart';
import 'package:intl/intl.dart';

class StatisticsScreen extends StatefulWidget {
  const StatisticsScreen({super.key});

  @override
  State<StatisticsScreen> createState() => _StatisticsScreenState();
}

class _StatisticsScreenState extends State<StatisticsScreen> {
  GoalType _selectedType = GoalType.daily;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F0FF),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'Statistics',
          style: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.bold,
            fontSize: 24,
          ),
        ),
        centerTitle: true,
      ),
      body: Consumer<GoalProvider>(
        builder: (context, goalProvider, child) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                // Tab selector
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      Expanded(child: _buildTabButton('Daily', GoalType.daily)),
                      Expanded(
                        child: _buildTabButton('Weekly', GoalType.weekly),
                      ),
                      Expanded(
                        child: _buildTabButton('Monthly', GoalType.monthly),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                // Graph
                _buildGraphSection(goalProvider),
                const SizedBox(height: 24),
                // Stats cards
                _buildStatsCards(goalProvider),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildTabButton(String label, GoalType type) {
    final isSelected = _selectedType == type;
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedType = type;
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? AppTheme.statusInProgress : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: isSelected ? Colors.white : Colors.black54,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ),
    );
  }

  Widget _buildGraphSection(GoalProvider goalProvider) {
    int days;
    switch (_selectedType) {
      case GoalType.daily:
        days = 7;
        break;
      case GoalType.weekly:
        days = 28; // 4 weeks
        break;
      case GoalType.monthly:
        days = 180; // 6 months
        break;
    }

    final history = goalProvider.getProgressHistory(_selectedType, days);
    final data = history.map((h) => h['progress'] as double).toList();
    final labels =
        history.map((h) {
          final date = h['date'] as DateTime;
          if (_selectedType == GoalType.daily) {
            return DateFormat('E').format(date)[0];
          } else if (_selectedType == GoalType.weekly) {
            return 'W${((date.difference(history.first['date'] as DateTime).inDays) / 7).ceil()}';
          } else {
            return DateFormat('MMM').format(date).substring(0, 1);
          }
        }).toList();

    final maxValue =
        data.isEmpty ? 100.0 : data.reduce((a, b) => a > b ? a : b);

    return Container(
      height: 250,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${_selectedType.name.toUpperCase()} Progress',
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: AnimatedLineChart(
              data: data,
              labels: labels,
              maxValue: maxValue,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsCards(GoalProvider goalProvider) {
    final goals =
        _selectedType == GoalType.daily
            ? goalProvider.dailyGoals
            : _selectedType == GoalType.weekly
            ? goalProvider.weeklyGoals
            : goalProvider.monthlyGoals;

    final completedGoals = goals.where((g) => g.isCompleted).length;
    final totalGoals = goals.length;
    final successRate =
        totalGoals > 0
            ? (completedGoals / totalGoals * 100).toStringAsFixed(0)
            : '0';

    return Row(
      children: [
        Expanded(
          child: _buildStatCard(
            'Completed',
            '$completedGoals',
            AppTheme.statusCompleted,
            Icons.check_circle,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: _buildStatCard(
            'Success Rate',
            '$successRate%',
            AppTheme.statusInProgress,
            Icons.trending_up,
          ),
        ),
      ],
    );
  }

  Widget _buildStatCard(
    String title,
    String value,
    Color color,
    IconData icon,
  ) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 28),
          ),
          const SizedBox(height: 12),
          Text(
            value,
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
          ),
        ],
      ),
    );
  }
}
