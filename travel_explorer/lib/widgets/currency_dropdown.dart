import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/travel_info_provider.dart';

/// Menu déroulant des monnaies supportées par Frankfurter.
class CurrencyDropdown extends StatelessWidget {
  final String value;
  final ValueChanged<String> onChanged;
  final String label;

  const CurrencyDropdown({
    super.key,
    required this.value,
    required this.onChanged,
    this.label = 'Monnaie',
  });

  @override
  Widget build(BuildContext context) {
    final codes = context.watch<TravelInfoProvider>().supportedCurrencies?.data ??
        const ['EUR', 'USD', 'GBP', 'CHF', 'CAD', 'JPY'];
    final items = codes.contains(value) ? codes : [value, ...codes];
    return DropdownButtonFormField<String>(
      key: ValueKey('$label-$value-${items.length}'),
      initialValue: value,
      decoration: InputDecoration(labelText: label),
      items: items
          .map((c) => DropdownMenuItem(value: c, child: Text(c)))
          .toList(),
      onChanged: (v) {
        if (v != null) onChanged(v);
      },
    );
  }
}
