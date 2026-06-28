import 'package:flutter/material.dart';
import '../../../../core/widgets/page_header.dart';
import '../../../../core/widgets/app_page.dart';
import '../../dashboard/widgets/dashboard_stats_grid.dart';
import '../../dashboard/widgets/monthly_chart_widget.dart';
import '../../dashboard/widgets/quick_actions_widget.dart';
import '../../dashboard/widgets/recent_customers_table.dart';
import '../../dashboard/widgets/recent_transactions_table.dart';

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    return AppPage(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const PageHeader(
              title: 'لوحة التحكم',
              subtitle: 'نظرة عامة على ملخص الأداء المالي والعملاء.',
            ),
            const SizedBox(height: 24),
            
            // 1. Statistics Grid
            const DashboardStatsGrid(),
            const SizedBox(height: 24),
            
            // 2. Middle Row: Monthly Chart + Quick Actions
            LayoutBuilder(
              builder: (context, constraints) {
                if (constraints.maxWidth > 800) {
                  return const Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        flex: 2,
                        child: SizedBox(
                          height: 350,
                          child: MonthlyChartWidget(),
                        ),
                      ),
                      SizedBox(width: 16),
                      Expanded(
                        flex: 1,
                        child: SizedBox(
                          height: 350,
                          child: QuickActionsWidget(),
                        ),
                      ),
                    ],
                  );
                } else {
                  return const Column(
                    children: [
                      SizedBox(
                        height: 350,
                        child: MonthlyChartWidget(),
                      ),
                      SizedBox(height: 16),
                      SizedBox(
                        height: 300,
                        child: QuickActionsWidget(),
                      ),
                    ],
                  );
                }
              },
            ),
            const SizedBox(height: 24),

            // 3. Bottom Row: Recent Customers + Recent Transactions
            LayoutBuilder(
              builder: (context, constraints) {
                if (constraints.maxWidth > 1000) {
                  return const Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        flex: 1,
                        child: SizedBox(
                          height: 400,
                          child: RecentCustomersTable(),
                        ),
                      ),
                      SizedBox(width: 16),
                      Expanded(
                        flex: 1,
                        child: SizedBox(
                          height: 400,
                          child: RecentTransactionsTable(),
                        ),
                      ),
                    ],
                  );
                } else {
                  return const Column(
                    children: [
                      SizedBox(
                        height: 400,
                        child: RecentCustomersTable(),
                      ),
                      SizedBox(height: 16),
                      SizedBox(
                        height: 400,
                        child: RecentTransactionsTable(),
                      ),
                    ],
                  );
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}
