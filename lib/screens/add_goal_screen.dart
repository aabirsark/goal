import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:task_strategy_app/providers/goal_provider.dart';
import 'package:task_strategy_app/models/goal_model.dart';
import 'package:task_strategy_app/theme/theme.dart';

class AddGoalScreen extends StatefulWidget {
  final Goal? goalToEdit;

  const AddGoalScreen({super.key, this.goalToEdit});

  @override
  State<AddGoalScreen> createState() => _AddGoalScreenState();
}

class _AddGoalScreenState extends State<AddGoalScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _titleController;
  late TextEditingController _descriptionController;
  late TextEditingController _targetController;
  GoalType _selectedType = GoalType.daily;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(
      text: widget.goalToEdit?.title ?? '',
    );
    _descriptionController = TextEditingController(
      text: widget.goalToEdit?.description ?? '',
    );
    _targetController = TextEditingController(
      text: widget.goalToEdit?.targetValue.toInt().toString() ?? '',
    );
    _selectedType = widget.goalToEdit?.type ?? GoalType.daily;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _targetController.dispose();
    super.dispose();
  }

  void _saveGoal() {
    if (_formKey.currentState!.validate()) {
      final now = DateTime.now();
      DateTime endDate;

      switch (_selectedType) {
        case GoalType.daily:
          endDate = DateTime(now.year, now.month, now.day, 23, 59);
          break;
        case GoalType.weekly:
          endDate = now.add(Duration(days: 7 - now.weekday));
          break;
        case GoalType.monthly:
          endDate = DateTime(now.year, now.month + 1, 0, 23, 59);
          break;
      }

      final goal = Goal(
        id: widget.goalToEdit?.id ?? DateTime.now().toIso8601String(),
        title: _titleController.text,
        description: _descriptionController.text,
        targetValue: double.parse(_targetController.text),
        currentValue: widget.goalToEdit?.currentValue ?? 0,
        type: _selectedType,
        startDate: widget.goalToEdit?.startDate ?? now,
        endDate: endDate,
      );

      if (widget.goalToEdit == null) {
        context.read<GoalProvider>().addGoal(goal);
      } else {
        context.read<GoalProvider>().updateGoal(
          goal.id,
          title: goal.title,
          description: goal.description,
          targetValue: goal.targetValue,
        );
      }

      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new,
            color: Colors.black,
            size: 20,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          widget.goalToEdit == null ? 'New Goal' : 'Edit Goal',
          style: const TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.bold,
            fontSize: 24,
          ),
        ),
        centerTitle: true,
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(24.0),
          children: [
            _buildSectionLabel('Goal Title'),
            const SizedBox(height: 8),
            _buildTextField(
              controller: _titleController,
              hint: 'Enter goal title',
              validator:
                  (value) =>
                      value == null || value.isEmpty
                          ? 'Title is required'
                          : null,
            ),
            const SizedBox(height: 24),

            _buildSectionLabel('Description'),
            const SizedBox(height: 8),
            _buildTextField(
              controller: _descriptionController,
              hint: 'Enter description (optional)',
              maxLines: 3,
            ),
            const SizedBox(height: 24),

            _buildSectionLabel('Target Value'),
            const SizedBox(height: 8),
            _buildTextField(
              controller: _targetController,
              hint: 'Number of tasks to complete',
              keyboardType: TextInputType.number,
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Target value is required';
                }
                if (int.tryParse(value) == null) {
                  return 'Please enter a valid number';
                }
                return null;
              },
            ),
            const SizedBox(height: 24),

            _buildSectionLabel('Goal Type'),
            const SizedBox(height: 12),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children:
                  GoalType.values.where((type) => type != GoalType.monthly).map(
                    (type) {
                      final isSelected = _selectedType == type;
                      return ChoiceChip(
                        label: Text(
                          type.name.toUpperCase(),
                          style: TextStyle(
                            color: isSelected ? Colors.white : Colors.black87,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        selected: isSelected,
                        onSelected: (selected) {
                          if (selected) setState(() => _selectedType = type);
                        },
                        selectedColor: AppTheme.statusInProgress,
                        backgroundColor: Colors.grey.shade100,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 12,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                          side: BorderSide.none,
                        ),
                        showCheckmark: false,
                      );
                    },
                  ).toList(),
            ),
            const SizedBox(height: 40),

            FilledButton(
              onPressed: _saveGoal,
              style: FilledButton.styleFrom(
                backgroundColor: AppTheme.statusInProgress,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 20),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                elevation: 0,
              ),
              child: Text(
                widget.goalToEdit == null ? 'Create Goal' : 'Update Goal',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionLabel(String label) {
    return Text(
      label,
      style: const TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.bold,
        color: Colors.black87,
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hint,
    int maxLines = 1,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: TextFormField(
        controller: controller,
        maxLines: maxLines,
        keyboardType: keyboardType,
        validator: validator,
        style: const TextStyle(fontSize: 16),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: TextStyle(color: Colors.grey.shade400),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.all(20),
        ),
      ),
    );
  }
}
