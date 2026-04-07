import 'package:flutter/material.dart';

import 'pizza_menu_page.dart';
import 'profile_page.dart';

class AppShellPage extends StatefulWidget {
  const AppShellPage({super.key});

  @override
  State<AppShellPage> createState() => _AppShellPageState();
}

class _AppShellPageState extends State<AppShellPage> {
  int _index = 0;

  static const _tabs = [
    NavigationDestination(
      icon: Icon(Icons.local_pizza_outlined),
      selectedIcon: Icon(Icons.local_pizza),
      label: 'Меню',
    ),
    NavigationDestination(
      icon: Icon(Icons.person_outline),
      selectedIcon: Icon(Icons.person),
      label: 'Профиль',
    ),
  ];

  static const _pages = [
    PizzaMenuPage(),
    ProfilePage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _index,
        children: _pages,
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        destinations: _tabs,
        onDestinationSelected: (v) {
          if (v == _index) return;
          setState(() => _index = v);
        },
      ),
    );
  }
}

