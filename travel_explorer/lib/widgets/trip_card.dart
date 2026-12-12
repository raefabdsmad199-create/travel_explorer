import 'package:flutter/material.dart';

import '../models/trip.dart';
import '../utils/format.dart';
import 'flag_image.dart';

/// Carte d'un voyage planifié.
class TripCard extends StatelessWidget {
  final Trip trip;
  final VoidCallback onTap;
  final VoidCallback onBudget;
  final VoidCallback onDelete;

  const TripCard({
    super.key,
    required this.trip,
    required this.onTap,
    required this.onBudget,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final now = DateTime.now();
    final isPast = trip.endDate.isBefore(DateTime(now.year, now.month, now.day));

    return Card(
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: FlagImage(url: trip.flagUrl, width: 72, height: 48),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(trip.countryName,
                              style: theme.textTheme.titleMedium
                                  ?.copyWith(fontWeight: FontWeight.w600)),
                        ),
                        if (isPast)
                          const Chip(
                            label: Text('Passé'),
                            visualDensity: VisualDensity.compact,
                          ),
                      ],
                    ),
                    Text(
                      '${Fmt.date(trip.startDate)} → ${Fmt.date(trip.endDate)}'
                      '  ·  ${trip.days} jour${trip.days > 1 ? 's' : ''}',
                      style: theme.textTheme.bodySmall,
                    ),
                    if (trip.notes.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(trip.notes,
                          maxLines: 2, overflow: TextOverflow.ellipsis),
                    ],
                    if (trip.totalBudget != null) ...[
                      const SizedBox(height: 4),
                      Text(
                        'Budget : ${Fmt.money(trip.totalBudget!)} ${trip.budgetCurrency}',
                        style: TextStyle(color: theme.colorScheme.primary),
                      ),
                    ],
                    Align(
                      alignment: Alignment.centerRight,
                      child: Wrap(
                        children: [
                          TextButton.icon(
                            onPressed: onBudget,
                            icon: const Icon(Icons.savings_outlined),
                            label: const Text('Budget'),
                          ),
                          IconButton(
                            tooltip: 'Supprimer',
                            icon: const Icon(Icons.delete_outline),
                            onPressed: onDelete,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
