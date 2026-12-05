import 'package:flutter/material.dart';

import 'package:fithubz/core/theme/app_colors.dart';
import 'package:fithubz/ui/screens/home_screen.dart';
import 'package:fithubz/ui/screens/profile_screen.dart';
import 'package:fithubz/ui/screens/progress_screen.dart';
import 'package:fithubz/ui/screens/workouts_screen.dart';
import 'package:fithubz/ui/widgets/fithubz_logo.dart';
import 'package:fithubz/ui/widgets/start_workout_sheet.dart';

/// One entry of the main navigation.
typedef _Destination = ({IconData icon, IconData selectedIcon, String label});

const List<_Destination> _destinations = [
  (icon: Icons.home_outlined, selectedIcon: Icons.home, label: 'Home'),
  (icon: Icons.fitness_center, selectedIcon: Icons.fitness_center, label: 'Workouts'),
  (icon: Icons.add, selectedIcon: Icons.add, label: 'Start'),
  (icon: Icons.bar_chart_outlined, selectedIcon: Icons.bar_chart, label: 'Progress'),
  (icon: Icons.person_outline, selectedIcon: Icons.person, label: 'Profile'),
];

/// Main frame of the app with the navigation.
///
/// Phones get a bottom navigation bar, wide screens (Windows)
/// get a side rail. Both use the same destinations and screens.
class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  /// The middle "+" entry opens a sheet instead of a tab.
  static const _startIndex = 2;

  /// Screens are shown with an IndexedStack, so each tab keeps
  /// its scroll position when switching.
  static const _screens = <Widget>[
    HomeScreen(),
    WorkoutsScreen(),
    SizedBox.shrink(), // placeholder for "Start", never shown
    ProgressScreen(),
    ProfileScreen(),
  ];

  int _selectedIndex = 0;

  void _onDestinationSelected(int index) {
    if (index == _startIndex) {
      showModalBottomSheet<void>(
        context: context,
        showDragHandle: true,
        builder: (_) => const StartWorkoutSheet(),
      );
      return;
    }
    setState(() => _selectedIndex = index);
  }

  Widget _iconFor(int index, {required bool selected}) {
    if (index == _startIndex) return const _StartIcon();
    final destination = _destinations[index];
    return Icon(selected ? destination.selectedIcon : destination.icon);
  }

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.sizeOf(context).width >= 800;
    final body = IndexedStack(index: _selectedIndex, children: _screens);

    if (isWide) {
      return Scaffold(
        body: SafeArea(
          child: Row(
            children: [
              NavigationRail(
                selectedIndex: _selectedIndex,
                onDestinationSelected: _onDestinationSelected,
                labelType: NavigationRailLabelType.all,
                leading: const Padding(
                  padding: EdgeInsets.symmetric(vertical: 16),
                  child: FitHubzLogo(showText: false),
                ),
                destinations: [
                  for (var i = 0; i < _destinations.length; i++)
                    NavigationRailDestination(
                      icon: _iconFor(i, selected: false),
                      selectedIcon: _iconFor(i, selected: true),
                      label: Text(_destinations[i].label),
                    ),
                ],
              ),
              const VerticalDivider(width: 1, color: AppColors.divider),
              Expanded(child: body),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      body: body,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: _onDestinationSelected,
        destinations: [
          for (var i = 0; i < _destinations.length; i++)
            NavigationDestination(
              icon: _iconFor(i, selected: false),
              selectedIcon: _iconFor(i, selected: true),
              label: _destinations[i].label,
            ),
        ],
      ),
    );
  }
}

/// The round gradient "+" button in the middle of the navigation.
class _StartIcon extends StatelessWidget {
  const _StartIcon();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 44,
      height: 44,
      decoration: const BoxDecoration(
        color: AppColors.accent,
        shape: BoxShape.circle,
      ),
      child: const Icon(Icons.add, color: AppColors.onAccent, size: 28),
    );
  }
}
