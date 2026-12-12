import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/trip.dart';
import '../providers/countries_provider.dart';
import '../providers/favorites_provider.dart';
import '../providers/trips_provider.dart';
import '../widgets/flag_image.dart';
import '../widgets/theme_toggle_button.dart';
import '../widgets/trip_card.dart';
import 'detail_screen.dart';
import 'trip_budget_screen.dart';
import 'trip_form_screen.dart';

/// Écran Mes voyages : voyages planifiés + pays favoris (PE-01).
class MyTripsScreen extends StatelessWidget {
  const MyTripsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Mes voyages'),
          actions: const [ThemeToggleButton()],
          bottom: const TabBar(
            tabs: [
              Tab(icon: Icon(Icons.flight), text: 'Voyages'),
              Tab(icon: Icon(Icons.favorite), text: 'Favoris'),
            ],
          ),
        ),
        body: const TabBarView(children: [_TripsTab(), _FavoritesTab()]),
        floatingActionButton: FloatingActionButton.extended(
          icon: const Icon(Icons.add),
          label: const Text('Nouveau voyage'),
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const TripFormScreen()),
          ),
        ),
      ),
    );
  }
}

class _TripsTab extends StatelessWidget {
  const _TripsTab();

  Future<void> _confirmDelete(BuildContext context, Trip trip) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Supprimer ce voyage ?'),
        content: Text('${trip.countryName} sera retiré de vos voyages.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Annuler')),
          FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Supprimer')),
        ],
      ),
    );
    if (ok == true && context.mounted) {
      context.read<TripsProvider>().removeTrip(trip.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final trips = context.watch<TripsProvider>().trips;
    if (trips.isEmpty) {
      return const _EmptyState(
        icon: Icons.map_outlined,
        text: 'Aucun voyage planifié.\nOuvrez un pays et touchez « Planifier un voyage ».',
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
      itemCount: trips.length,
      separatorBuilder: (context, index) => const SizedBox(height: 8),
      itemBuilder: (context, i) {
        final trip = trips[i];
        return TripCard(
          trip: trip,
          onTap: () => Navigator.of(context).push(MaterialPageRoute(
              builder: (_) => TripFormScreen(trip: trip))),
          onBudget: () => Navigator.of(context).push(MaterialPageRoute(
              builder: (_) => TripBudgetScreen(tripId: trip.id))),
          onDelete: () => _confirmDelete(context, trip),
        );
      },
    );
  }
}

class _FavoritesTab extends StatelessWidget {
  const _FavoritesTab();

  @override
  Widget build(BuildContext context) {
    final favorites = context.watch<FavoritesProvider>();
    final countries = context.watch<CountriesProvider>();
    final codes = favorites.codes.toList()..sort();

    if (codes.isEmpty) {
      return const _EmptyState(
        icon: Icons.favorite_border,
        text: 'Aucun favori.\nTouchez le cœur sur un pays pour l\'ajouter.',
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
      itemCount: codes.length,
      itemBuilder: (context, i) {
        final code = codes[i];
        final country = countries.findByCode(code);
        return Card(
          child: ListTile(
            leading: ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: FlagImage(
                url: country?.flagUrl ?? '',
                width: 56,
                height: 38,
              ),
            ),
            title: Text(country?.name ?? code),
            subtitle: Text(country == null
                ? 'Données indisponibles'
                : '${country.capital} · ${country.region}'),
            trailing: IconButton(
              tooltip: 'Retirer des favoris',
              icon: const Icon(Icons.favorite, color: Colors.redAccent),
              onPressed: () => favorites.toggle(code),
            ),
            onTap: country == null
                ? null
                : () => Navigator.of(context).push(MaterialPageRoute(
                    builder: (_) => DetailScreen(countryCode: code))),
          ),
        );
      },
    );
  }
}

class _EmptyState extends StatelessWidget {
  final IconData icon;
  final String text;
  const _EmptyState({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 64, color: Theme.of(context).colorScheme.outline),
            const SizedBox(height: 16),
            Text(text, textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}
