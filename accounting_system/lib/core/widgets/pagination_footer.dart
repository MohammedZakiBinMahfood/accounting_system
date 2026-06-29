import 'package:flutter/material.dart';

class PaginationFooter extends StatelessWidget {
  final int currentPage;
  final int totalItems;
  final int rowsPerPage;
  final ValueChanged<int>? onPageChanged;
  final ValueChanged<int>? onRowsPerPageChanged;
  final List<int> rowsPerPageOptions;

  const PaginationFooter({
    super.key,
    required this.currentPage,
    required this.totalItems,
    required this.rowsPerPage,
    this.onPageChanged,
    this.onRowsPerPageChanged,
    this.rowsPerPageOptions = const [10, 20, 50, 100],
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final totalPages = (totalItems / rowsPerPage).ceil();
    final startItem = totalItems == 0 ? 0 : ((currentPage - 1) * rowsPerPage) + 1;
    final endItem = (currentPage * rowsPerPage) > totalItems ? totalItems : (currentPage * rowsPerPage);

    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 16,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('عدد الصفوف:', style: theme.textTheme.bodyMedium),
              const SizedBox(width: 8),
              DropdownButton<int>(
                value: rowsPerPage,
                underline: const SizedBox(),
                items: rowsPerPageOptions
                    .map((val) => DropdownMenuItem(
                          value: val,
                          child: Text(val.toString()),
                        ))
                    .toList(),
                onChanged: onRowsPerPageChanged != null
                    ? (value) {
                        if (value != null) onRowsPerPageChanged!(value);
                      }
                    : null,
              ),
            ],
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'عرض $startItem - $endItem من إجمالي $totalItems',
                style: theme.textTheme.bodyMedium,
              ),
              const SizedBox(width: 16),
              IconButton(
                icon: const Icon(Icons.chevron_right), // RTL: right goes previous
                onPressed: (currentPage > 1 && onPageChanged != null)
                    ? () => onPageChanged!(currentPage - 1)
                    : null,
              ),
              IconButton(
                icon: const Icon(Icons.chevron_left), // RTL: left goes next
                onPressed: (currentPage < totalPages && onPageChanged != null)
                    ? () => onPageChanged!(currentPage + 1)
                    : null,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
