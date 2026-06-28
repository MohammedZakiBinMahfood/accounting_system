import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/widgets/loading_view.dart';
import '../../../../core/widgets/empty_view.dart';
import '../provider/dashboard_provider.dart';

class MonthlyChartWidget extends ConsumerWidget {
  const MonthlyChartWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final chartAsync = ref.watch(monthlyChartDataProvider);

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: Theme.of(context).colorScheme.outlineVariant.withValues(alpha: 0.5)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('تحليل الحركات الشهري', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 16),
            Expanded(
              child: chartAsync.when(
                loading: () => const LoadingView(),
                error: (e, s) => Center(child: Text('خطأ: $e')),
                data: (data) {
                  if (data.isEmpty) {
                    return const EmptyView(
                      title: 'لا توجد بيانات',
                      description: 'لا توجد حركات مسجلة للرسم البياني',
                      icon: Icon(Icons.bar_chart, size: 48),
                    );
                  }

                  // Find max value for scaling
                  double maxValue = 0;
                  for (final item in data) {
                    if (item.totalCredit > maxValue) maxValue = item.totalCredit;
                    if (item.totalDebit > maxValue) maxValue = item.totalDebit;
                  }
                  
                  if (maxValue == 0) maxValue = 1; // Prevent division by zero

                  return Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: data.map((item) {
                      final creditHeightFactor = item.totalCredit / maxValue;
                      final debitHeightFactor = item.totalDebit / maxValue;
                      final monthName = '${item.month.year}-${item.month.month.toString().padLeft(2, '0')}';

                      return Expanded(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            Expanded(
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  // Credit Bar
                                  Flexible(
                                    child: FractionallySizedBox(
                                      heightFactor: creditHeightFactor,
                                      alignment: Alignment.bottomCenter,
                                      child: Container(
                                        margin: const EdgeInsets.symmetric(horizontal: 2),
                                        decoration: BoxDecoration(
                                          color: Colors.green.withValues(alpha: 0.8),
                                          borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
                                        ),
                                      ),
                                    ),
                                  ),
                                  // Debit Bar
                                  Flexible(
                                    child: FractionallySizedBox(
                                      heightFactor: debitHeightFactor,
                                      alignment: Alignment.bottomCenter,
                                      child: Container(
                                        margin: const EdgeInsets.symmetric(horizontal: 2),
                                        decoration: BoxDecoration(
                                          color: Colors.red.withValues(alpha: 0.8),
                                          borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              monthName,
                              style: Theme.of(context).textTheme.bodySmall?.copyWith(fontSize: 10),
                              textAlign: TextAlign.center,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  );
                },
              ),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _LegendItem(color: Colors.green.withValues(alpha: 0.8), label: 'دائن'),
                const SizedBox(width: 16),
                _LegendItem(color: Colors.red.withValues(alpha: 0.8), label: 'مدين'),
              ],
            )
          ],
        ),
      ),
    );
  }
}

class _LegendItem extends StatelessWidget {
  final Color color;
  final String label;

  const _LegendItem({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 4),
        Text(label, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }
}
