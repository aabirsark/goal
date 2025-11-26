import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:task_strategy_app/providers/task_provider.dart';
import 'package:task_strategy_app/theme/theme.dart';
import 'package:task_strategy_app/widgets/summary_card.dart';
import 'package:task_strategy_app/models/task_model.dart';
import 'package:intl/intl.dart';
import 'package:task_strategy_app/widgets/animated_line_chart.dart';
import 'package:task_strategy_app/providers/notification_provider.dart';
import 'package:task_strategy_app/screens/notifications_screen.dart';
import 'package:task_strategy_app/providers/focus_provider.dart';
import 'package:task_strategy_app/providers/goal_provider.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<TaskProvider>(
      builder: (context, taskProvider, child) {
        final tasks = taskProvider.tasks;
        final inProgressCount =
            tasks.where((t) => t.status == TaskStatus.inProgress).length;
        final inReviewCount =
            tasks.where((t) => t.status == TaskStatus.inReview).length;
        final onHoldCount =
            tasks
                .where((t) => t.status == TaskStatus.todo)
                .length; // Using Todo as On Hold/Pending for now
        final completedCount =
            tasks.where((t) => t.status == TaskStatus.done).length;

        return Scaffold(
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeader(context),
                  const SizedBox(height: 24),
                  const Text(
                    'Project Summary',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 16),
                  GridView.count(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisCount: 2,
                    mainAxisSpacing: 16,
                    crossAxisSpacing: 16,
                    childAspectRatio: 1.3,
                    children: [
                      SummaryCard(
                        title: 'In Progress',
                        count: '$inProgressCount',
                        subtitle: 'In Progress',
                        color: AppTheme.statusInProgress,
                      ),
                      SummaryCard(
                        title: 'In Review',
                        count: '$inReviewCount',
                        subtitle: 'In Review',
                        color: AppTheme.statusInReview,
                      ),
                      SummaryCard(
                        title: 'On Hold',
                        count: '$onHoldCount',
                        subtitle: 'On Hold',
                        color: AppTheme.statusOnHold,
                      ),
                      SummaryCard(
                        title: 'Completed',
                        count: '$completedCount',
                        subtitle: 'Completed',
                        color: AppTheme.statusCompleted,
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  _buildStatisticsSection(context, tasks),
                  const SizedBox(height: 24),
                  _buildBottomSummary(context, tasks),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const Text(
          'Dashboard',
          style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
        ),
        Consumer<NotificationProvider>(
          builder: (context, notificationProvider, child) {
            final unreadCount = notificationProvider.unreadCount;
            return Stack(
              children: [
                IconButton(
                  icon: const Icon(Icons.notifications_none_outlined, size: 28),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const NotificationsScreen(),
                      ),
                    );
                  },
                ),
                if (unreadCount > 0)
                  Positioned(
                    right: 12,
                    top: 12,
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: const BoxDecoration(
                        color: Colors.red,
                        shape: BoxShape.circle,
                      ),
                      constraints: const BoxConstraints(
                        minWidth: 8,
                        minHeight: 8,
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ],
    );
  }

  Widget _buildStatisticsSection(BuildContext context, List<Task> tasks) {
    // Calculate completion stats for the last 7 days
    final now = DateTime.now();
    final weekDays = List.generate(7, (index) {
      final day = now.subtract(Duration(days: 6 - index));
      return day;
    });

    // Find max completed tasks in a day to normalize line height
    int maxCompleted = 1; // Avoid division by zero
    final dailyStats =
        weekDays.map((day) {
          final count =
              tasks.where((t) {
                return t.status == TaskStatus.done &&
                    t.createdAt.year == day.year &&
                    t.createdAt.month == day.month &&
                    t.createdAt.day == day.day;
              }).length;
          if (count > maxCompleted) maxCompleted = count;
          return count;
        }).toList();

    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Project Statistics',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            ),
            IconButton(icon: const Icon(Icons.more_horiz), onPressed: () {}),
          ],
        ),
        const SizedBox(height: 16),
        Container(
          height: 200,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
          ),
          child: Column(
            children: [
              Expanded(
                child: AnimatedLineChart(
                  data: dailyStats.map((e) => e.toDouble()).toList(),
                  labels:
                      weekDays
                          .map((day) => DateFormat('E').format(day)[0])
                          .toList(),
                  maxValue: maxCompleted.toDouble(),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _buildLegendItem(AppTheme.statusInProgress, 'Progress'),
                  const SizedBox(width: 16),
                  _buildLegendItem(AppTheme.statusInReview, 'Reviewed'),
                  const SizedBox(width: 16),
                  _buildLegendItem(AppTheme.statusCompleted, 'Complete'),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildLegendItem(Color color, String label) {
    return Row(
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        const SizedBox(width: 4),
        Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
      ],
    );
  }

  Widget _buildBottomSummary(BuildContext context, List<Task> tasks) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Focus Time Section
        Consumer<FocusProvider>(
          builder: (context, focusProvider, child) {
            return Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Today\'s Focus',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: _buildFocusStat(
                          'Focus Time',
                          '${focusProvider.todayFocusMinutes} min',
                          Icons.timer,
                          AppTheme.statusInProgress,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: _buildFocusStat(
                          'Sessions',
                          '${focusProvider.todaySessionsCount}',
                          Icons.check_circle,
                          AppTheme.statusCompleted,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        ),
        const SizedBox(height: 16),

        // Goals Progress Section
        Consumer<GoalProvider>(
          builder: (context, goalProvider, child) {
            final dailyGoal = goalProvider.currentDailyGoal;
            final weeklyGoal = goalProvider.currentWeeklyGoal;

            return Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Goals Progress',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _buildMiniGoalProgress(
                        'Daily',
                        dailyGoal?.progressPercentage ?? 0,
                        AppTheme.statusInProgress,
                      ),
                      _buildMiniGoalProgress(
                        'Weekly',
                        weeklyGoal?.progressPercentage ?? 0,
                        AppTheme.statusInReview,
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildFocusStat(
    String label,
    String value,
    IconData icon,
    Color color,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: color, size: 24),
        const SizedBox(height: 8),
        Text(
          value,
          style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
        ),
        Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
      ],
    );
  }

  Widget _buildMiniGoalProgress(String label, double percentage, Color color) {
    return Column(
      children: [
        Stack(
          alignment: Alignment.center,
          children: [
            SizedBox(
              width: 60,
              height: 60,
              child: CircularProgressIndicator(
                value: percentage / 100,
                strokeWidth: 6,
                backgroundColor: Colors.grey.shade200,
                valueColor: AlwaysStoppedAnimation<Color>(color),
              ),
            ),
            Text(
              '${percentage.toInt()}%',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
      ],
    );
  }
}
