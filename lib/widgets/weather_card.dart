import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/country.dart';
import '../providers/travel_info_provider.dart';
import 'error_view.dart';

/// Météo actuelle de la capitale / du pays (API chaînée Open-Meteo).
class WeatherCard extends StatelessWidget {
  final Country country;

  const WeatherCard({super.key, required this.country});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final info = context.watch<TravelInfoProvider>();
    final state = info.weatherFor(country.code);

    Widget content;
    if (!country.hasCoordinates) {
      content = const Text('Coordonnées indisponibles pour ce pays.');
    } else if (state == null || state.isLoading) {
      content = const Center(
        child: Padding(
          padding: EdgeInsets.all(8),
          child: CircularProgressIndicator(),
        ),
      );
    } else if (state.error != null) {
      content = ErrorView(
        error: state.error!,
        compact: true,
        onRetry: () => info.loadWeather(country, force: true),
      );
    } else {
      final w = state.data!;
      content = Row(
        children: [
          Text(w.emoji, style: const TextStyle(fontSize: 44)),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('${w.temperature.toStringAsFixed(1)} °C',
                    style: theme.textTheme.headlineSmall
                        ?.copyWith(fontWeight: FontWeight.bold)),
                Text(w.description),
                Text('Vent : ${w.windSpeed.toStringAsFixed(0)} km/h',
                    style: theme.textTheme.bodySmall),
              ],
            ),
          ),
        ],
      );
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Météo actuelle', style: theme.textTheme.titleMedium),
            const SizedBox(height: 12),
            content,
          ],
        ),
      ),
    );
  }
}
