import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:my_personal_app/viewmodels/search_viewmodel.dart';
import 'package:my_personal_app/views/screens/goals/goals_screen.dart';
import 'package:my_personal_app/views/screens/home/home_screen.dart';
import 'package:my_personal_app/views/screens/library/library_screen.dart';
import 'package:my_personal_app/views/screens/profile/profile_screen.dart';
import 'package:my_personal_app/views/screens/search/search_screen.dart';

/// Bottom tab bar: Home, Library, Search, Goals, Profile.
class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _tab = 0;

  void _openTab(int i) => setState(() => _tab = i);

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => SearchViewModel(),
      child: Scaffold(
        body: IndexedStack(
          index: _tab,
          children: [
            HomeScreen(onOpenTab: _openTab),
            const LibraryScreen(),
            const SearchScreen(),
            const GoalsScreen(),
            const ProfileScreen(),
          ],
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _tab,
          onDestinationSelected: _openTab,
          destinations: const [
            NavigationDestination(
                icon: Icon(Icons.home_outlined),
                selectedIcon: Icon(Icons.home_rounded),
                label: 'Home'),
            NavigationDestination(
                icon: Icon(Icons.library_books_outlined),
                selectedIcon: Icon(Icons.library_books_rounded),
                label: 'Library'),
            NavigationDestination(
                icon: Icon(Icons.search_rounded), label: 'Search'),
            NavigationDestination(
                icon: Icon(Icons.flag_outlined),
                selectedIcon: Icon(Icons.flag_rounded),
                label: 'Goals'),
            NavigationDestination(
                icon: Icon(Icons.person_outline_rounded),
                selectedIcon: Icon(Icons.person_rounded),
                label: 'Profile'),
          ],
        ),
      ),
    );
  }
}
