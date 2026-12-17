class SavingsGoal {
  final String id;
  final String name;
  final double targetAmount;
  final double savedAmount;

  const SavingsGoal({
    required this.id,
    required this.name,
    required this.targetAmount,
    required this.savedAmount,
  });

  double get progress {
    if (targetAmount <= 0) return 0;

    return (savedAmount / targetAmount).clamp(0.0, 1.0).toDouble();
  }

  double get percentage => progress * 100;

  double get remaining {
    return (targetAmount - savedAmount).clamp(0.0, double.infinity).toDouble();
  }

  bool get isCompleted {
    return targetAmount > 0 && savedAmount >= targetAmount;
  }

  factory SavingsGoal.fromJson(Map<String, dynamic> json) {
    return SavingsGoal(
      id: json['id'] as String,
      name: json['naziv'] as String,
      targetAmount: (json['ciljni_znesek'] as num).toDouble(),
      savedAmount: (json['privarcevani_znesek'] as num).toDouble(),
    );
  }
}
