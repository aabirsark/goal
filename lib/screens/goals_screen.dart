import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:task_strategy_app/providers/goal_provider.dart';
import 'package:task_strategy_app/models/goal_model.dart';
import 'package:task_strategy_app/theme/theme.dart';
import 'package:task_strategy_app/widgets/circular_progress_chart.dart';
import 'package:task_strategy_app/screens/add_goal_screen.dart';

class GoalsScreen extends StatelessWidget {
  const GoalsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F0FF),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'My Goals',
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
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildGoalSection(
                  context,
                  'Daily Goal',
                  goalProvider.currentDailyGoal,
                  GoalType.daily,
                  AppTheme.statusInProgress,
                ),
                const SizedBox(height: 20),
                _buildGoalSection(
                  context,
                  'Weekly Goal',
                  goalProvider.currentWeeklyGoal,
                  GoalType.weekly,
                  AppTheme.statusInReview,
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildGoalSection(
    BuildContext context,
    String title,
    Goal? goal,
    GoalType type,
    Color color,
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              IconButton(
                icon: Icon(
                  goal == null ? Icons.add_circle : Icons.edit,
                  color: color,
                ),
                onPressed: () => _showGoalDialog(context, type, goal),
              ),
            ],
          ),
          if (goal != null) ...[
            const SizedBox(height: 16),
            Text(
              goal.title,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
            if (goal.description.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(
                goal.description,
                style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
              ),
            ],
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: CircularProgressChart(
                    percentage: goal.progressPercentage,
                    color: color,
                    size: 80,
                  ),
                ),
                const SizedBox(width: 20),
                Expanded(
                  flex: 2,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${goal.currentValue.toInt()} / ${goal.targetValue.toInt()}',
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${goal.progressPercentage.toStringAsFixed(0)}% Complete',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ] else ...[
            const SizedBox(height: 16),
            Center(
              child: Text(
                'No $title set',
                style: TextStyle(fontSize: 14, color: Colors.grey.shade500),
              ),
            ),
          ],
        ],
      ),
    );
  }

  void _showGoalDialog(
    BuildContext context,
    GoalType type,
    Goal? existingGoal,
  ) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AddGoalScreen(goalToEdit: existingGoal),
      ),
    );
  }
}
