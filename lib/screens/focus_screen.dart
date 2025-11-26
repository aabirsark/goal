import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:task_strategy_app/providers/focus_provider.dart';
import 'package:task_strategy_app/providers/task_provider.dart';
import 'package:task_strategy_app/models/focus_session_model.dart';
import 'package:task_strategy_app/widgets/animated_timer_ring.dart';
import 'package:task_strategy_app/theme/theme.dart';

class FocusScreen extends StatelessWidget {
  const FocusScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F0FF),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'Focus Timer',
          style: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.bold,
            fontSize: 24,
          ),
        ),
        centerTitle: true,
      ),
      body: Consumer2<FocusProvider, TaskProvider>(
        builder: (context, focusProvider, taskProvider, child) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                // Task selector
                _buildTaskSelector(context, focusProvider, taskProvider),
                const SizedBox(height: 32),

                // Timer ring
                AnimatedTimerRing(
                  progress: focusProvider.progress,
                  isRunning: focusProvider.isRunning,
                  isBreakTime: focusProvider.isBreakTime,
                  timeDisplay: focusProvider.timeDisplay,
                ),
                const SizedBox(height: 32),

                // Time presets
                _buildPresetSelector(context, focusProvider),
                const SizedBox(height: 32),

                // Controls
                _buildControls(context, focusProvider),
                const SizedBox(height: 32),

                // Today's stats
                _buildTodayStats(focusProvider),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildTaskSelector(
    BuildContext context,
    FocusProvider focusProvider,
    TaskProvider taskProvider,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          isExpanded: true,
          value: focusProvider.selectedTaskId,
          hint: const Text('Select a task (optional)'),
          icon: const Icon(Icons.keyboard_arrow_down),
          items: [
            const DropdownMenuItem<String>(
              value: null,
              child: Text('No task selected'),
            ),
            ...taskProvider.pendingTasks.map((task) {
              return DropdownMenuItem<String>(
                value: task.id,
                child: Text(task.title),
              );
            }),
          ],
          onChanged:
              focusProvider.isRunning
                  ? null
                  : (taskId) {
                    final task = taskProvider.pendingTasks.firstWhere(
                      (t) => t.id == taskId,
                      orElse: () => taskProvider.pendingTasks.first,
                    );
                    focusProvider.setTask(taskId, task.title);
                  },
        ),
      ),
    );
  }

  Widget _buildPresetSelector(
    BuildContext context,
    FocusProvider focusProvider,
  ) {
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      alignment: WrapAlignment.center,
      children:
          TimerPreset.presets.map((preset) {
            final isSelected = focusProvider.selectedPreset.name == preset.name;
            return GestureDetector(
              onTap:
                  focusProvider.isRunning
                      ? null
                      : () => focusProvider.setPreset(preset),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 16,
                ),
                decoration: BoxDecoration(
                  color: isSelected ? AppTheme.statusInProgress : Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color:
                        isSelected
                            ? AppTheme.statusInProgress
                            : Colors.grey.shade200,
                    width: 2,
                  ),
                  boxShadow:
                      isSelected
                          ? [
                            BoxShadow(
                              color: AppTheme.statusInProgress.withOpacity(0.3),
                              blurRadius: 12,
                              offset: const Offset(0, 4),
                            ),
                          ]
                          : [],
                ),
                child: Column(
                  children: [
                    Text(
                      preset.name,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: isSelected ? Colors.white : Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'min',
                      style: TextStyle(
                        fontSize: 12,
                        color:
                            isSelected ? Colors.white70 : Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
    );
  }

  Widget _buildControls(BuildContext context, FocusProvider focusProvider) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // Skip back button
        _buildControlButton(
          icon: Icons.skip_previous,
          onPressed:
              focusProvider.isRunning ? () => focusProvider.reset() : null,
          size: 56,
        ),
        const SizedBox(width: 24),

        // Play/Pause button
        _buildControlButton(
          icon: focusProvider.isRunning ? Icons.pause : Icons.play_arrow,
          onPressed: () {
            if (focusProvider.isRunning) {
              focusProvider.pause();
            } else {
              focusProvider.start();
            }
          },
          size: 80,
          isPrimary: true,
        ),
        const SizedBox(width: 24),

        // Skip forward button
        _buildControlButton(
          icon: Icons.skip_next,
          onPressed:
              focusProvider.isRunning ? () => focusProvider.skip() : null,
          size: 56,
        ),
      ],
    );
  }

  Widget _buildControlButton({
    required IconData icon,
    required VoidCallback? onPressed,
    required double size,
    bool isPrimary = false,
  }) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: isPrimary ? AppTheme.statusInProgress : Colors.white,
        boxShadow: [
          BoxShadow(
            color: (isPrimary ? AppTheme.statusInProgress : Colors.grey)
                .withOpacity(0.3),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: IconButton(
        icon: Icon(
          icon,
          color: isPrimary ? Colors.white : AppTheme.statusInProgress,
          size: size * 0.5,
        ),
        onPressed: onPressed,
      ),
    );
  }

  Widget _buildTodayStats(FocusProvider focusProvider) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildStatItem(
            'Focus Time',
            '${focusProvider.todayFocusMinutes} min',
            Icons.timer,
            AppTheme.statusInProgress,
          ),
          Container(width: 1, height: 50, color: Colors.grey.shade200),
          _buildStatItem(
            'Sessions',
            '${focusProvider.todaySessionsCount}',
            Icons.check_circle,
            AppTheme.statusCompleted,
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(
    String label,
    String value,
    IconData icon,
    Color color,
  ) {
    return Column(
      children: [
        Icon(icon, color: color, size: 32),
        const SizedBox(height: 8),
        Text(
          value,
          style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
        ),
      ],
    );
  }
}
