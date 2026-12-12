import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/trip.dart';
import '../providers/travel_info_provider.dart';
import '../providers/trips_provider.dart';
import '../services/api_exception.dart';
import '../utils/format.dart';
import '../widgets/currency_dropdown.dart';
import '../widgets/error_view.dart';

/// TWIST PERSONNEL « Trip budget » : convertit un budget quotidien dans la
/// monnaie de la destination avec Frankfurter, et calcule le total du séjour.
class TripBudgetScreen extends StatefulWidget {
  final String tripId;

  const TripBudgetScreen({super.key, required this.tripId});

  @override
  State<TripBudgetScreen> createState() => _TripBudgetScreenState();
}

class _TripBudgetScreenState extends State<TripBudgetScreen> {
  final _budgetController = TextEditingController();
  String _homeCurrency = 'EUR';

  @override
  void initState() {
    super.initState();
    final trip = context.read<TripsProvider>().findById(widget.tripId);
    if (trip != null) {
      _homeCurrency = trip.budgetCurrency;
      if (trip.dailyBudget != null) {
        _budgetController.text = trip.dailyBudget!.toStringAsFixed(0);
      }
    }
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadRate());
  }

  void _loadRate({bool force = false}) {
    final trip = context.read<TripsProvider>().findById(widget.tripId);
    final info = context.read<TravelInfoProvider>();
    info.loadSupportedCurrencies();
    if (trip?.currencyCode != null) {
      info.loadRate(_homeCurrency, trip!.currencyCode!, force: force);
    }
  }

  double? get _dailyBudget =>
      double.tryParse(_budgetController.text.replaceAll(',', '.'));

  void _save(Trip trip) {
    final daily = _dailyBudget;
    if (daily == null || daily <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Entrez un budget quotidien valide.')));
      return;
    }
    context.read<TripsProvider>().updateTrip(
        trip.copyWith(dailyBudget: daily, budgetCurrency: _homeCurrency));
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Budget enregistré')));
  }

  @override
  void dispose() {
    _budgetController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final trip = context.watch<TripsProvider>().findById(widget.tripId);
    if (trip == null) {
      return Scaffold(
          appBar: AppBar(),
          body: const Center(child: Text('Voyage introuvable.')));
    }

    final info = context.watch<TravelInfoProvider>();
    final dest = trip.currencyCode;
    final daily = _dailyBudget ?? 0;
    final total = daily * trip.days;

    Widget result;
    if (dest == null) {
      result = const Text('Monnaie de la destination inconnue.');
    } else {
      final state = info.rate(_homeCurrency, dest);
      if (state == null || state.isLoading) {
        result = const LinearProgressIndicator();
      } else if (state.error != null) {
        result = state.error!.type == ApiErrorType.unsupportedCurrency
            ? Text(
                'La monnaie $dest n\'est pas prise en charge par Frankfurter. '
                'Le budget reste affiché en $_homeCurrency : '
                '${Fmt.money(total)} $_homeCurrency pour ${trip.days} jour(s).',
                style: TextStyle(color: theme.colorScheme.error),
              )
            : ErrorView(
                error: state.error!,
                compact: true,
                onRetry: () => _loadRate(force: true),
              );
      } else {
        final rate = state.data!;
        result = Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _ResultRow(
              label: 'Par jour',
              home: '${Fmt.money(daily)} $_homeCurrency',
              local: '${Fmt.money(daily * rate)} $dest',
            ),
            const Divider(height: 24),
            _ResultRow(
              label: 'Total (${trip.days} jour${trip.days > 1 ? 's' : ''})',
              home: '${Fmt.money(total)} $_homeCurrency',
              local: '${Fmt.money(total * rate)} $dest',
              highlight: true,
            ),
            const SizedBox(height: 12),
            Text('Taux du jour : 1 $_homeCurrency = ${rate.toStringAsFixed(4)} $dest',
                style: theme.textTheme.bodySmall),
          ],
        );
      }
    }

    return Scaffold(
      appBar: AppBar(title: Text('Budget · ${trip.countryName}')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            '${Fmt.date(trip.startDate)} → ${Fmt.date(trip.endDate)} · '
            '${trip.days} jour(s)',
            style: theme.textTheme.bodyMedium,
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                flex: 3,
                child: TextField(
                  controller: _budgetController,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  decoration:
                      const InputDecoration(labelText: 'Budget par jour'),
                  onChanged: (_) => setState(() {}),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 2,
                child: CurrencyDropdown(
                  value: _homeCurrency,
                  label: 'Ma monnaie',
                  onChanged: (v) {
                    setState(() => _homeCurrency = v);
                    _loadRate();
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: result,
            ),
          ),
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: () => _save(trip),
            icon: const Icon(Icons.save),
            label: const Text('Enregistrer le budget'),
          ),
        ],
      ),
    );
  }
}

class _ResultRow extends StatelessWidget {
  final String label;
  final String home;
  final String local;
  final bool highlight;

  const _ResultRow({
    required this.label,
    required this.home,
    required this.local,
    this.highlight = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: Text(label, style: theme.textTheme.titleSmall)),
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(local,
                style: (highlight
                        ? theme.textTheme.headlineSmall
                        : theme.textTheme.titleMedium)
                    ?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: theme.colorScheme.primary)),
            Text(home, style: theme.textTheme.bodySmall),
          ],
        ),
      ],
    );
  }
}
