import 'package:intl/intl.dart';

/// Fonctions de formatage partagées.
class Fmt {
  static final _int = NumberFormat.decimalPattern('fr');
  static final _money = NumberFormat('#,##0.00', 'fr');
  static final _date = DateFormat('dd/MM/yyyy');

  static String number(num n) => _int.format(n);
  static String money(double v) => _money.format(v);
  static String date(DateTime d) => _date.format(d);

  /// 1 234 567 -> "1,2 M"
  static String compact(num n) => NumberFormat.compact(locale: 'fr').format(n);
}
