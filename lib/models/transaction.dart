class FinanceTransaction {
  final String id;
  final String userId;
  final String categoryId;
  final double amount;
  final String type;
  final String description;
  final DateTime date;

  const FinanceTransaction({
    required this.id,
    required this.userId,
    required this.categoryId,
    required this.amount,
    required this.type,
    required this.description,
    required this.date,
  });

  bool get isIncome => type == 'prihodek';

  bool get isExpense => type == 'odhodek';

  factory FinanceTransaction.fromJson(Map<String, dynamic> json) {
    return FinanceTransaction(
      id: json['id'] as String,
      userId: json['uporabnik_id'] as String,
      categoryId: json['kategorija_id'] as String,
      amount: (json['znesek'] as num).toDouble(),
      type: json['vrsta'] as String,
      description: json['opis'] as String? ?? '',
      date: DateTime.parse(json['datum'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'uporabnik_id': userId,
      'kategorija_id': categoryId,
      'znesek': amount,
      'vrsta': type,
      'opis': description,
      'datum': date.toIso8601String().split('T').first,
    };
  }
}
