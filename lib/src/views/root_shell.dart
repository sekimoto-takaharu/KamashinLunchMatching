import 'package:flutter/material.dart';

import '../state/app_state.dart';
import 'home_view.dart';
import 'map_view.dart';
import 'profile_view.dart';

class RootShell extends StatefulWidget {
  const RootShell({super.key, required this.appState});

  final AppState appState;

  @override
  State<RootShell> createState() => _RootShellState();
}

class _RootShellState extends State<RootShell> {
  int currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    final pages = [
      HomeView(appState: widget.appState),
      MapView(appState: widget.appState),
      ProfileView(appState: widget.appState),
    ];

    return AnimatedBuilder(
      animation: widget.appState,
      builder: (context, _) {
        return Scaffold(
          body: SafeArea(child: pages[currentIndex]),
          bottomNavigationBar: NavigationBar(
            selectedIndex: currentIndex,
            onDestinationSelected: (index) {
              setState(() {
                currentIndex = index;
              });
            },
            destinations: const [
              NavigationDestination(icon: Icon(Icons.home_outlined), label: 'ホーム'),
              NavigationDestination(icon: Icon(Icons.map_outlined), label: 'マップ'),
              NavigationDestination(icon: Icon(Icons.person_outline), label: 'プロフィール'),
            ],
          ),
        );
      },
    );
  }
}
