// lib/pages/main_shell/main_shell_page.dart
//
// MainShellPage
//
// Responsibilities:
// - Provide bottom navigation tabs
// - Keep tab states alive using IndexedStack (important for UX)
//
// Tabs in SpendTrack:
// 1) Home       - list + search/filter + add/edit/delete
// 2) Categories - totals by category
// 3) Stats      - charts + budget progress
// 4) Settings   - account, budget, theme, export, debug tools

import 'package:flutter/material.dart';

import '../categories/categories_page.dart';
import '../home/home_page.dart';
import '../settings/settings_page.dart';
import '../stats/stats_page.dart';

class MainShellPage extends StatefulWidget {
  const MainShellPage({super.key});

  @override
  State<MainShellPage> createState() => _MainShellPageState();
}

class _MainShellPageState extends State<MainShellPage> {
  int _index = 0;

  final List<Widget> _pages = const [
    HomePage(),
    CategoriesPage(),
    StatsPage(),
    SettingsPage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: IndexedStack(index: _index, children: _pages),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _index,
        onTap: (newIndex) => setState(() => _index = newIndex),
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            activeIcon: Icon(Icons.home),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.category_outlined),
            activeIcon: Icon(Icons.category),
            label: 'Categories',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.bar_chart_outlined),
            activeIcon: Icon(Icons.bar_chart),
            label: 'Stats',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.settings_outlined),
            activeIcon: Icon(Icons.settings),
            label: 'Settings',
          ),
        ],
      ),
    );
  }
}
