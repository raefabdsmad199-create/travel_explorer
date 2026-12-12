import 'package:flutter/material.dart';

import 'explore_screen.dart';
import 'my_trips_screen.dart';

/// Écran racine avec la barre de navigation du bas.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // IndexedStack garde la position de défilement de chaque onglet.
      body: IndexedStack(
        index: _index,
        children: const [ExploreScreen(), MyTripsScreen()],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.explore_outlined),
            selectedIcon: Icon(Icons.explore),
            label: 'Explorer',
          ),
          NavigationDestination(
            icon: Icon(Icons.luggage_outlined),
            selectedIcon: Icon(Icons.luggage),
            label: 'Mes voyages',
          ),
        ],
      ),
    );
  }
}
