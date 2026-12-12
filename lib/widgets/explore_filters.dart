import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/countries_provider.dart';

/// Barre de recherche, filtre par région et tri (MS-02, MS-03).
class ExploreFilters extends StatelessWidget {
  final TextEditingController searchController;

  const ExploreFilters({super.key, required this.searchController});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<CountriesProvider>();
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: searchController,
                  onChanged: provider.setSearchQuery,
                  decoration: InputDecoration(
                    hintText: 'Rechercher un pays ou une capitale',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: provider.searchQuery.isEmpty
                        ? null
                        : IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: () {
                              searchController.clear();
                              provider.setSearchQuery('');
                            },
                          ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              PopupMenuButton<SortOption>(
                tooltip: 'Trier',
                icon: const Icon(Icons.sort),
                initialValue: provider.sortOption,
                onSelected: provider.setSortOption,
                itemBuilder: (_) => SortOption.values
                    .map((o) => PopupMenuItem(value: o, child: Text(o.label)))
                    .toList(),
              ),
            ],
          ),
        ),
        SizedBox(
          height: 44,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            children: [
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  label: const Text('Toutes'),
                  selected: provider.selectedRegion == null,
                  onSelected: (_) => provider.setRegion(null),
                ),
              ),
              for (final region in provider.regions)
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(region),
                    selected: provider.selectedRegion == region,
                    onSelected: (_) => provider.setRegion(
                        provider.selectedRegion == region ? null : region),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
