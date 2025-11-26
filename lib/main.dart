import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:task_strategy_app/theme/theme.dart';
import 'package:task_strategy_app/screens/home_screen.dart';
import 'package:task_strategy_app/providers/task_provider.dart';
import 'package:task_strategy_app/providers/strategy_provider.dart';
import 'package:task_strategy_app/providers/goal_provider.dart';
import 'package:task_strategy_app/providers/notification_provider.dart';
import 'package:task_strategy_app/providers/focus_provider.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => TaskProvider()),
        ChangeNotifierProvider(create: (_) => StrategyProvider()),
        ChangeNotifierProvider(create: (_) => GoalProvider()),
        ChangeNotifierProvider(create: (_) => NotificationProvider()),
        ChangeNotifierProvider(create: (_) => FocusProvider()),
      ],
      child: MaterialApp(
        title: 'Task & Strategy',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: ThemeMode.light,
        home: const HomeScreen(),
      ),
    );
  }
}
