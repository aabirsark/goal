import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:task_strategy_app/models/task_model.dart';

class TaskCard extends StatelessWidget {
  final Task task;
  final VoidCallback? onTap;
  final VoidCallback? onMoreTap;

  const TaskCard({super.key, required this.task, this.onTap, this.onMoreTap});

  @override
  Widget build(BuildContext context) {
    Color cardColor = Colors.white;
    Color borderColor = Colors.grey.shade200;

    // Color based on priority
    if (task.priority == TaskPriority.high) {
      cardColor = Colors.red.shade50;
      borderColor = Colors.red.shade200;
    } else if (task.status == TaskStatus.inProgress) {
      cardColor = Colors.green.shade50;
      borderColor = Colors.green.shade200;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: borderColor, width: 2),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(24),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Title and menu
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        task.title,
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          decoration:
                              task.status == TaskStatus.done
                                  ? TextDecoration.lineThrough
                                  : null,
                          color:
                              task.status == TaskStatus.done
                                  ? Colors.grey
                                  : Colors.black,
                        ),
                      ),
                    ),
                    IconButton(
                      icon: Icon(Icons.more_horiz, color: Colors.grey.shade600),
                      onPressed: onMoreTap,
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // Priority and Status chips
                Wrap(
                  spacing: 8,
                  children: [
                    _buildChip(
                      _getPriorityLabel(task.priority),
                      _getPriorityColor(task.priority),
                    ),
                    _buildChip(
                      _getStatusLabel(task.status),
                      _getStatusColor(task.status),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Due date, attachments, comments
                Row(
                  children: [
                    if (task.dueDate != null) ...[
                      Icon(
                        Icons.calendar_today,
                        size: 16,
                        color: Colors.grey.shade600,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        DateFormat('dd MMM yyyy').format(task.dueDate!),
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey.shade600,
                        ),
                      ),
                      const SizedBox(width: 16),
                    ],
                    if (task.attachmentsCount > 0) ...[
                      Icon(Icons.link, size: 16, color: Colors.grey.shade600),
                      const SizedBox(width: 4),
                      Text(
                        '${task.attachmentsCount}',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey.shade600,
                        ),
                      ),
                      const SizedBox(width: 16),
                    ],
                    if (task.commentsCount > 0) ...[
                      Icon(
                        Icons.chat_bubble_outline,
                        size: 16,
                        color: Colors.grey.shade600,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '${task.commentsCount}',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildChip(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: Colors.black87,
        ),
      ),
    );
  }

  String _getPriorityLabel(TaskPriority priority) {
    switch (priority) {
      case TaskPriority.high:
        return 'High';
      case TaskPriority.medium:
        return 'Medium';
      case TaskPriority.low:
        return 'Low';
    }
  }

  Color _getPriorityColor(TaskPriority priority) {
    switch (priority) {
      case TaskPriority.high:
        return Colors.red.shade200;
      case TaskPriority.medium:
        return Colors.orange.shade200;
      case TaskPriority.low:
        return Colors.green.shade200;
    }
  }

  String _getStatusLabel(TaskStatus status) {
    switch (status) {
      case TaskStatus.todo:
        return 'To Do';
      case TaskStatus.inProgress:
        return 'On Track';
      case TaskStatus.inReview:
        return 'Meeting';
      case TaskStatus.done:
        return 'Done';
    }
  }

  Color _getStatusColor(TaskStatus status) {
    switch (status) {
      case TaskStatus.todo:
        return Colors.grey.shade200;
      case TaskStatus.inProgress:
        return Colors.green.shade200;
      case TaskStatus.inReview:
        return Colors.purple.shade200;
      case TaskStatus.done:
        return Colors.blue.shade200;
    }
  }
}
