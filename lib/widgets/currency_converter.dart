import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/country.dart';
import '../providers/travel_info_provider.dart';
import '../services/api_exception.dart';
import '../utils/format.dart';
import 'currency_dropdown.dart';
import 'error_view.dart';

/// Convertisseur de devises (API chaînée Frankfurter, NV-02).
class CurrencyConverter extends StatefulWidget {
  final Country country;

  const CurrencyConverter({super.key, required this.country});

  @override
  State<CurrencyConverter> createState() => _CurrencyConverterState();
}

class _CurrencyConverterState extends State<CurrencyConverter> {
  final _amountController = TextEditingController(text: '100');
  late String _from;

  String? get _to => widget.country.currencyCode;

  @override
  void initState() {
    super.initState();
    _from = _to == 'EUR' ? 'USD' : 'EUR';
    // Les appels réseau sont déclenchés ici, jamais dans build() (PS-03).
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  void _load({bool force = false}) {
    final info = context.read<TravelInfoProvider>();
    info.loadSupportedCurrencies();
    if (_to != null) info.loadRate(_from, _to!, force: force);
  }

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final to = _to;

    Widget body;
    if (to == null) {
      body = const Text('Aucune monnaie connue pour ce pays.');
    } else {
      final info = context.watch<TravelInfoProvider>();
      final state = info.rate(_from, to);
      final amount =
          double.tryParse(_amountController.text.replaceAll(',', '.')) ?? 0;

      Widget result;
      if (state == null || state.isLoading) {
        result = const LinearProgressIndicator();
      } else if (state.error != null) {
        result = state.error!.type == ApiErrorType.unsupportedCurrency
            ? Text(
                'La monnaie $to (${widget.country.currencyName ?? ''}) '
                'n\'est pas prise en charge par Frankfurter : '
                'conversion indisponible.',
                style: TextStyle(color: theme.colorScheme.error),
              )
            : ErrorView(
                error: state.error!,
                compact: true,
                onRetry: () => _load(force: true),
              );
      } else {
        final rate = state.data!;
        result = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${Fmt.money(amount * rate)} $to',
              style: theme.textTheme.headlineSmall
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            Text('1 $_from = ${rate.toStringAsFixed(4)} $to',
                style: theme.textTheme.bodySmall),
          ],
        );
      }

      body = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                flex: 3,
                child: TextField(
                  controller: _amountController,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(labelText: 'Montant'),
                  onChanged: (_) => setState(() {}),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 2,
                child: CurrencyDropdown(
                  value: _from,
                  label: 'De',
                  onChanged: (v) {
                    setState(() => _from = v);
                    _load();
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text('Vers $to', style: theme.textTheme.labelMedium),
          const SizedBox(height: 4),
          result,
        ],
      );
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Convertisseur de devises', style: theme.textTheme.titleMedium),
            const SizedBox(height: 12),
            body,
          ],
        ),
      ),
    );
  }
}
