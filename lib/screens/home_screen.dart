import 'package:flutter/material.dart';
import 'dart:ui';
import 'package:task_strategy_app/screens/dashboard_screen.dart';
import 'package:task_strategy_app/screens/task_list_screen.dart';
import 'package:task_strategy_app/screens/add_task_screen.dart';
import 'package:task_strategy_app/screens/statistics_screen.dart';
import 'package:task_strategy_app/screens/focus_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;

  final List<Widget> _pages = [
    DashboardScreen(),
    TaskListScreen(),
    StatisticsScreen(),
    FocusScreen(),
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  void _fabAction() {
    // FAB action depends on context, but for now let's say it adds a task
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const AddTaskScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _pages[_selectedIndex],
      bottomNavigationBar: Container(
        margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(30),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
            child: Container(
              height: 70,
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.8),
                borderRadius: BorderRadius.circular(30),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.2),
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _buildNavItem(0, Icons.grid_view_rounded),
                  _buildNavItem(1, Icons.check_circle_outline),
                  _buildNavItem(2, Icons.bar_chart_rounded),
                  _buildNavItem(3, Icons.timer_outlined),
                ],
              ),
            ),
          ),
        ),
      ),
      floatingActionButton:
          _selectedIndex == 1
              ? FloatingActionButton(
                onPressed: _fabAction,
                backgroundColor: const Color(0xFFEFB6F7),
                elevation: 6,
                child: const Icon(Icons.add, color: Colors.black, size: 28),
              )
              : null,
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
    );
  }

  Widget _buildNavItem(int index, IconData icon) {
    final isSelected = _selectedIndex == index;
    return Container(
      decoration: BoxDecoration(
        color: isSelected ? Colors.white : Colors.transparent,
        borderRadius: BorderRadius.circular(20),
      ),
      child: IconButton(
        icon: Icon(
          icon,
          color: isSelected ? Colors.black : Colors.white.withOpacity(0.6),
          size: 28,
        ),
        onPressed: () => _onItemTapped(index),
      ),
    );
  }
}
