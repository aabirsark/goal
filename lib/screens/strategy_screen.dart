import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:task_strategy_app/providers/strategy_provider.dart';
import 'package:task_strategy_app/screens/add_strategy_screen.dart';
import 'package:task_strategy_app/models/strategy_model.dart';

class StrategyScreen extends StatelessWidget {
  const StrategyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Consumer<StrategyProvider>(
        builder: (context, provider, child) {
          final strategies = provider.strategies;
          if (strategies.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.lightbulb_outline,
                      size: 64, color: Colors.grey),
                  const SizedBox(height: 16),
                  Text(
                    'No strategies yet!',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          color: Colors.grey,
                        ),
                  ),
                  const SizedBox(height: 8),
                  const Text('Create a plan to achieve your goals.'),
                ],
              ).animate().fadeIn().scale(),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: strategies.length,
            itemBuilder: (context, index) {
              return _StrategyCard(strategy: strategies[index])
                  .animate()
                  .fadeIn(delay: (50 * index).ms)
                  .slideY();
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const AddStrategyScreen()),
          );
        },
        label: const Text('New Strategy'),
        icon: const Icon(Icons.add),
        backgroundColor: Theme.of(context).colorScheme.secondary,
        foregroundColor: Theme.of(context).colorScheme.onSecondary,
      ),
    );
  }
}

class _StrategyCard extends StatelessWidget {
  final Strategy strategy;

  const _StrategyCard({required this.strategy});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final progress = strategy.steps.where((s) => s.isCompleted).length /
        (strategy.steps.isEmpty ? 1 : strategy.steps.length);

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: ExpansionTile(
        title: Text(
          strategy.title,
          style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(strategy.goal),
            const SizedBox(height: 8),
            LinearProgressIndicator(
              value: progress,
              backgroundColor: theme.colorScheme.surfaceContainerHighest,
              color: theme.colorScheme.secondary,
              borderRadius: BorderRadius.circular(4),
            ),
          ],
        ),
        children: [
          ...strategy.steps.map((step) => ListTile(
                leading: Checkbox(
                  value: step.isCompleted,
                  onChanged: (val) {
                    Provider.of<StrategyProvider>(context, listen: false)
                        .toggleStep(strategy.id, step.id);
                  },
                ),
                title: Text(
                  step.title,
                  style: TextStyle(
                    decoration:
                        step.isCompleted ? TextDecoration.lineThrough : null,
                    color: step.isCompleted ? theme.disabledColor : null,
                  ),
                ),
              )),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                onPressed: () {
                   Provider.of<StrategyProvider>(context, listen: false)
                        .deleteStrategy(strategy.id);
                },
                icon: const Icon(Icons.delete_outline, size: 20),
                label: const Text('Delete Strategy'),
                style: TextButton.styleFrom(foregroundColor: theme.colorScheme.error),
              ),
            ),
          )
        ],
      ),
    );
  }
}
