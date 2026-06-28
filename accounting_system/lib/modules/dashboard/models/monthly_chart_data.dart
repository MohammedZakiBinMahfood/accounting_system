class MonthlyChartData {
  final DateTime month;
  final double totalCredit;
  final double totalDebit;

  const MonthlyChartData({
    required this.month,
    required this.totalCredit,
    required this.totalDebit,
  });

  factory MonthlyChartData.fromMap(Map<String, dynamic> map) {
    return MonthlyChartData(
      month: DateTime.parse(map['month'] as String),
      totalCredit: double.tryParse(map['total_credit'].toString()) ?? 0.0,
      totalDebit: double.tryParse(map['total_debit'].toString()) ?? 0.0,
    );
  }
}
