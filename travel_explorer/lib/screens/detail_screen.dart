import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/country.dart';
import '../providers/countries_provider.dart';
import '../providers/favorites_provider.dart';
import '../providers/travel_info_provider.dart';
import '../utils/format.dart';
import '../widgets/currency_converter.dart';
import '../widgets/flag_image.dart';
import '../widgets/info_tile.dart';
import '../widgets/weather_card.dart';
import 'trip_form_screen.dart';

/// Écran Détail : infos du pays + météo + convertisseur (NV-01, NV-02).
class DetailScreen extends StatefulWidget {
  final String countryCode;

  const DetailScreen({super.key, required this.countryCode});

  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  @override
  void initState() {
    super.initState();
    // API chaînée : la météo dépend des coordonnées du pays.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final country =
          context.read<CountriesProvider>().findByCode(widget.countryCode);
      if (country != null) {
        context.read<TravelInfoProvider>().loadWeather(country);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final country =
        context.watch<CountriesProvider>().findByCode(widget.countryCode);
    if (country == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: Text('Pays introuvable.')),
      );
    }

    final favorites = context.watch<FavoritesProvider>();
    final isFav = favorites.isFavorite(country.code);

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            pinned: true,
            expandedHeight: 220,
            actions: [
              IconButton(
                tooltip: isFav ? 'Retirer des favoris' : 'Ajouter aux favoris',
                icon: Icon(isFav ? Icons.favorite : Icons.favorite_border,
                    color: isFav ? Colors.redAccent : null),
                onPressed: () => favorites.toggle(country.code),
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              title: Text(
                country.name,
                style: const TextStyle(
                  shadows: [Shadow(blurRadius: 6, color: Colors.black54)],
                  color: Colors.white,
                ),
              ),
              background: Hero(
                tag: 'flag-${country.code}',
                child: FlagImage(url: country.flagUrl),
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.all(16),
            sliver: SliverList.list(
              children: [
                _InfoGrid(country: country),
                const SizedBox(height: 12),
                WeatherCard(country: country),
                const SizedBox(height: 12),
                CurrencyConverter(country: country),
                const SizedBox(height: 80),
              ],
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        icon: const Icon(Icons.flight_takeoff),
        label: const Text('Planifier un voyage'),
        onPressed: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => TripFormScreen(country: country)),
        ),
      ),
    );
  }
}

class _InfoGrid extends StatelessWidget {
  final Country country;
  const _InfoGrid({required this.country});

  @override
  Widget build(BuildContext context) {
    final tiles = [
      InfoTile(icon: Icons.location_city, label: 'Capitale', value: country.capital),
      InfoTile(icon: Icons.public, label: 'Région', value: country.region),
      InfoTile(
          icon: Icons.people,
          label: 'Population',
          value: Fmt.number(country.population)),
      InfoTile(
          icon: Icons.square_foot,
          label: 'Superficie',
          value: country.area == null
              ? '—'
              : '${Fmt.number(country.area!.round())} km²'),
      InfoTile(
          icon: Icons.payments,
          label: 'Monnaie',
          value: country.currencyCode == null
              ? '—'
              : '${country.currencyCode} · ${country.currencyName ?? ''}'),
      InfoTile(
          icon: Icons.my_location,
          label: 'Coordonnées',
          value: country.hasCoordinates
              ? '${country.lat!.toStringAsFixed(2)}, ${country.lng!.toStringAsFixed(2)}'
              : '—'),
    ];
    return LayoutBuilder(builder: (context, constraints) {
      final columns = constraints.maxWidth > 600 ? 3 : 2;
      final width = (constraints.maxWidth - (columns - 1) * 8) / columns;
      return Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [for (final t in tiles) SizedBox(width: width, child: t)],
      );
    });
  }
}
