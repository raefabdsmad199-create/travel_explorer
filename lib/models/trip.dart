/// Un voyage planifié par l'utilisateur.
class Trip {
  final String id;
  final String countryCode;
  final String countryName;
  final String flagUrl;
  final String? currencyCode; // monnaie de la destination
  final DateTime startDate;
  final DateTime endDate;
  final String notes;

  /// Twist « Trip budget » : budget quotidien dans la monnaie de l'utilisateur.
  final double? dailyBudget;
  final String budgetCurrency;

  const Trip({
    required this.id,
    required this.countryCode,
    required this.countryName,
    required this.flagUrl,
    required this.startDate,
    required this.endDate,
    this.currencyCode,
    this.notes = '',
    this.dailyBudget,
    this.budgetCurrency = 'EUR',
  });

  /// Nombre de jours, bornes incluses (du 1er au 3 = 3 jours).
  int get days => endDate.difference(startDate).inDays + 1;

  double? get totalBudget => dailyBudget == null ? null : dailyBudget! * days;

  Trip copyWith({
    DateTime? startDate,
    DateTime? endDate,
    String? notes,
    double? dailyBudget,
    String? budgetCurrency,
  }) {
    return Trip(
      id: id,
      countryCode: countryCode,
      countryName: countryName,
      flagUrl: flagUrl,
      currencyCode: currencyCode,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      notes: notes ?? this.notes,
      dailyBudget: dailyBudget ?? this.dailyBudget,
      budgetCurrency: budgetCurrency ?? this.budgetCurrency,
    );
  }

  factory Trip.fromJson(Map<String, dynamic> json) => Trip(
        id: json['id'] as String,
        countryCode: json['countryCode'] as String,
        countryName: json['countryName'] as String,
        flagUrl: json['flagUrl'] as String? ?? '',
        currencyCode: json['currencyCode'] as String?,
        startDate: DateTime.parse(json['startDate'] as String),
        endDate: DateTime.parse(json['endDate'] as String),
        notes: json['notes'] as String? ?? '',
        dailyBudget: (json['dailyBudget'] as num?)?.toDouble(),
        budgetCurrency: json['budgetCurrency'] as String? ?? 'EUR',
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'countryCode': countryCode,
        'countryName': countryName,
        'flagUrl': flagUrl,
        'currencyCode': currencyCode,
        'startDate': startDate.toIso8601String(),
        'endDate': endDate.toIso8601String(),
        'notes': notes,
        'dailyBudget': dailyBudget,
        'budgetCurrency': budgetCurrency,
      };
}
