class FinanceCategory {
  final String id;
  final String name;
  final String type;

  const FinanceCategory({
    required this.id,
    required this.name,
    required this.type,
  });

  factory FinanceCategory.fromJson(Map<String, dynamic> json) {
    return FinanceCategory(
      id: json['id'] as String,
      name: json['naziv'] as String,
      type: json['vrsta'] as String,
    );
  }
}
