import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/countries_provider.dart';
import '../providers/favorites_provider.dart';
import '../utils/format.dart';
import '../widgets/country_card.dart';
import '../widgets/error_view.dart';
import '../widgets/explore_filters.dart';
import '../widgets/theme_toggle_button.dart';
import 'detail_screen.dart';

/// Écran Explorer : grille de pays, recherche, filtres, pull-to-refresh.
class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key});

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _openDetail(String code) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => DetailScreen(countryCode: code)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<CountriesProvider>();
    final favorites = context.watch<FavoritesProvider>();

    Widget body;
    if (provider.isLoading && provider.allCountries.isEmpty) {
      body = const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text('Chargement des pays…'),
          ],
        ),
      );
    } else if (provider.error != null && provider.allCountries.isEmpty) {
      body = ErrorView(error: provider.error!, onRetry: provider.refresh);
    } else {
      final countries = provider.filteredCountries;
      body = RefreshIndicator(
        onRefresh: provider.refresh,
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            if (provider.isFromCache && provider.error != null)
              SliverToBoxAdapter(
                child: MaterialBanner(
                  leading: const Icon(Icons.cloud_off),
                  content: Text(
                    'Mode hors-ligne : ${provider.error!.message}\n'
                    'Données du ${provider.cacheDate != null ? Fmt.date(provider.cacheDate!) : '—'}.',
                  ),
                  actions: [
                    TextButton(
                      onPressed: provider.refresh,
                      child: const Text('Réessayer'),
                    ),
                  ],
                ),
              ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
              sliver: SliverToBoxAdapter(
                child: Text(
                  '${countries.length} pays',
                  style: Theme.of(context).textTheme.labelLarge,
                ),
              ),
            ),
            if (countries.isEmpty)
              const SliverFillRemaining(
                hasScrollBody: false,
                child: Center(child: Text('Aucun pays ne correspond.')),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                sliver: SliverGrid(
                  gridDelegate:
                      const SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 220,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: 0.95,
                  ),
                  delegate: SliverChildBuilderDelegate(
                    (context, i) {
                      final c = countries[i];
                      return CountryCard(
                        country: c,
                        isFavorite: favorites.isFavorite(c.code),
                        onTap: () => _openDetail(c.code),
                        onFavoriteToggle: () => favorites.toggle(c.code),
                      );
                    },
                    childCount: countries.length,
                  ),
                ),
              ),
          ],
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Travel Explorer'),
        actions: const [ThemeToggleButton()],
        bottom: provider.allCountries.isEmpty
            ? null
            : PreferredSize(
                preferredSize: const Size.fromHeight(116),
                child: ExploreFilters(searchController: _searchController),
              ),
      ),
      body: body,
    );
  }
}
