import 'package:flutter/material.dart';
import 'package:data_table_2/data_table_2.dart';
import 'skeleton_loader.dart';

class AppTable<T> extends StatelessWidget {
  final List<DataColumn> columns;
  final List<DataRow> rows;
  final bool isLoading;
  final Widget? emptyState;
  final double minWidth;

  const AppTable({
    super.key,
    required this.columns,
    required this.rows,
    this.isLoading = false,
    this.emptyState,
    this.minWidth = 600,
  });

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return TableSkeleton(columns: columns.length, rows: 5);
    }

    if (rows.isEmpty && emptyState != null) {
      return emptyState!;
    }

    return DataTable2(
      columnSpacing: 12,
      horizontalMargin: 12,
      minWidth: minWidth,
      columns: columns,
      rows: rows,
      empty: emptyState,
    );
  }
}
