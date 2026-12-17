class Formatters {
  static String currency(double amount) {
    return '${amount.toStringAsFixed(2).replaceAll('.', ',')} €';
  }

  static String date(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');

    return '$day.$month.${date.year}';
  }
}
