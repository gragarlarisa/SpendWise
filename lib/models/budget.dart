class Budget {
  final String id;
  final String categoryId;
  final int month;
  final int year;
  final double limit;

  const Budget({
    required this.id,
    required this.categoryId,
    required this.month,
    required this.year,
    required this.limit,
  });

  factory Budget.fromJson(Map<String, dynamic> json) {
    return Budget(
      id: json['id'] as String,
      categoryId: json['kategorija_id'] as String,
      month: json['mesec'] as int,
      year: json['leto'] as int,
      limit: (json['omejitev'] as num).toDouble(),
    );
  }

  double remaining(double spent) {
    return limit - spent;
  }

  double progress(double spent) {
    if (limit <= 0) return 0;
    return (spent / limit).clamp(0.0, 1.0).toDouble();
  }

  bool isWarning(double spent) {
    return limit > 0 && spent >= limit * 0.8;
  }

  bool isExceeded(double spent) {
    return spent > limit;
  }
}
