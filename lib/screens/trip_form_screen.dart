import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/country.dart';
import '../models/trip.dart';
import '../providers/countries_provider.dart';
import '../providers/trips_provider.dart';
import '../utils/format.dart';

/// Création / modification d'un voyage : destination, dates, notes (PE-01).
class TripFormScreen extends StatefulWidget {
  final Country? country; // destination pré-remplie depuis l'écran Détail
  final Trip? trip; // voyage existant à modifier

  const TripFormScreen({super.key, this.country, this.trip});

  @override
  State<TripFormScreen> createState() => _TripFormScreenState();
}

class _TripFormScreenState extends State<TripFormScreen> {
  late final TextEditingController _notesController;
  Country? _destination;
  DateTimeRange? _dates;

  bool get _isEditing => widget.trip != null;

  @override
  void initState() {
    super.initState();
    final trip = widget.trip;
    _notesController = TextEditingController(text: trip?.notes ?? '');
    _destination = widget.country;
    if (trip != null) {
      _dates = DateTimeRange(start: trip.startDate, end: trip.endDate);
    }
  }

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _pickDates() async {
    final now = DateTime.now();
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 5),
      initialDateRange: _dates,
      helpText: 'Dates du voyage',
    );
    if (picked != null) setState(() => _dates = picked);
  }

  void _save() {
    final trips = context.read<TripsProvider>();
    final existing = widget.trip;

    if (existing == null && _destination == null) {
      _showError('Choisissez une destination.');
      return;
    }
    if (_dates == null) {
      _showError('Choisissez les dates du voyage.');
      return;
    }

    if (existing != null) {
      trips.updateTrip(existing.copyWith(
        startDate: _dates!.start,
        endDate: _dates!.end,
        notes: _notesController.text.trim(),
      ));
    } else {
      final c = _destination!;
      trips.addTrip(Trip(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        countryCode: c.code,
        countryName: c.name,
        flagUrl: c.flagUrl,
        currencyCode: c.currencyCode,
        startDate: _dates!.start,
        endDate: _dates!.end,
        notes: _notesController.text.trim(),
      ));
    }

    Navigator.of(context).pop();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
          content: Text(existing != null
              ? 'Voyage mis à jour'
              : 'Voyage ajouté à « Mes voyages »')),
    );
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  Widget build(BuildContext context) {
    final countries = context.watch<CountriesProvider>().allCountries;
    final destinationName = widget.trip?.countryName ?? _destination?.name;

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Modifier le voyage' : 'Planifier un voyage'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('Destination', style: Theme.of(context).textTheme.titleSmall),
          const SizedBox(height: 8),
          if (widget.trip != null || widget.country != null)
            Card(
              child: ListTile(
                leading: const Icon(Icons.place),
                title: Text(destinationName ?? ''),
              ),
            )
          else
            Autocomplete<Country>(
              displayStringForOption: (c) => c.name,
              optionsBuilder: (value) {
                final q = value.text.toLowerCase();
                if (q.isEmpty) return const Iterable<Country>.empty();
                return countries
                    .where((c) => c.name.toLowerCase().contains(q))
                    .take(20);
              },
              onSelected: (c) => setState(() => _destination = c),
              fieldViewBuilder: (context, controller, focusNode, onSubmit) =>
                  TextField(
                controller: controller,
                focusNode: focusNode,
                decoration: const InputDecoration(
                  hintText: 'Rechercher un pays',
                  prefixIcon: Icon(Icons.place),
                ),
              ),
            ),
          const SizedBox(height: 20),
          Text('Dates', style: Theme.of(context).textTheme.titleSmall),
          const SizedBox(height: 8),
          Card(
            child: ListTile(
              leading: const Icon(Icons.date_range),
              title: Text(_dates == null
                  ? 'Choisir les dates'
                  : '${Fmt.date(_dates!.start)} → ${Fmt.date(_dates!.end)}'),
              subtitle: _dates == null
                  ? null
                  : Text('${_dates!.duration.inDays + 1} jour(s)'),
              trailing: const Icon(Icons.edit_calendar),
              onTap: _pickDates,
            ),
          ),
          const SizedBox(height: 20),
          Text('Notes', style: Theme.of(context).textTheme.titleSmall),
          const SizedBox(height: 8),
          TextField(
            controller: _notesController,
            maxLines: 5,
            decoration: const InputDecoration(
              hintText: 'Lieux à visiter, hôtel, choses à emporter…',
            ),
          ),
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: _save,
            icon: const Icon(Icons.check),
            label: Text(_isEditing ? 'Enregistrer' : 'Ajouter le voyage'),
          ),
        ],
      ),
    );
  }
}
