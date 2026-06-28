class DashboardStats {
  final int totalCustomers;
  final int activeCustomers;
  final double totalCredit;
  final double totalDebit;
  final double currentBalance;

  const DashboardStats({
    required this.totalCustomers,
    required this.activeCustomers,
    required this.totalCredit,
    required this.totalDebit,
    required this.currentBalance,
  });

  factory DashboardStats.empty() {
    return const DashboardStats(
      totalCustomers: 0,
      activeCustomers: 0,
      totalCredit: 0.0,
      totalDebit: 0.0,
      currentBalance: 0.0,
    );
  }
}
