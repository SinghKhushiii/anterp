import 'package:data_table_2/data_table_2.dart';
import 'package:flutter/material.dart';
import '../common/empty_state.dart';
import '../common/status_badge.dart';

class TableAction {
  const TableAction({required this.id, required this.label, this.icon});
  final String id;
  final String label;
  final IconData? icon;
}

class SearchableDataTable extends StatefulWidget {
  const SearchableDataTable({
    super.key,
    required this.records,
    required this.columns,
    required this.emptyMessage,
    this.onEdit,
    this.onDelete,
    this.onView,
    this.extraActions = const [],
    this.onAction,
  });

  final List<Map<String, dynamic>> records;
  final List<String> columns;
  final String emptyMessage;
  final ValueChanged<Map<String, dynamic>>? onEdit;
  final ValueChanged<Map<String, dynamic>>? onDelete;
  final ValueChanged<Map<String, dynamic>>? onView;
  final List<TableAction> extraActions;
  final void Function(String actionId, Map<String, dynamic> record)? onAction;

  @override
  State<SearchableDataTable> createState() => _SearchableDataTableState();
}

class _SearchableDataTableState extends State<SearchableDataTable> {
  String query = '';

  @override
  Widget build(BuildContext context) {
    final filtered = widget.records
        .where((r) => r.values.any((v) => v.toString().toLowerCase().contains(query.toLowerCase())))
        .toList();
    final hasActions = widget.onView != null ||
        widget.onEdit != null ||
        widget.onDelete != null ||
        widget.extraActions.isNotEmpty;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(children: [
          TextField(
            decoration: const InputDecoration(prefixIcon: Icon(Icons.search), hintText: 'Search records'),
            onChanged: (v) => setState(() => query = v),
          ),
          const SizedBox(height: 14),
          if (filtered.isEmpty)
            SizedBox(height: 260, child: EmptyState(message: widget.emptyMessage))
          else
            SizedBox(
              height: 460,
              child: DataTable2(
                columnSpacing: 16,
                minWidth: hasActions ? 900 : 760,
                columns: [
                  ...widget.columns.map((c) => DataColumn2(
                        label: Text(c, style: const TextStyle(fontWeight: FontWeight.w800)),
                      )),
                  if (hasActions) const DataColumn2(label: Text('Actions')),
                ],
                rows: filtered.map((record) {
                  return DataRow(cells: [
                    ...widget.columns.map((c) {
                      final key = _keyFor(c);
                      final value = record[key] ?? record[c] ?? '';
                      final isStatus = key.toLowerCase().contains('status');
                      return DataCell(
                        isStatus ? StatusBadge(value.toString()) : Text(value.toString(), overflow: TextOverflow.ellipsis),
                      );
                    }),
                    if (hasActions)
                      DataCell(PopupMenuButton<String>(
                        onSelected: (value) {
                          if (value == 'view') widget.onView?.call(record);
                          if (value == 'edit') widget.onEdit?.call(record);
                          if (value == 'delete') widget.onDelete?.call(record);
                          if (value.startsWith('extra:')) {
                            widget.onAction?.call(value.substring(6), record);
                          }
                        },
                        itemBuilder: (_) => [
                          if (widget.onView != null) const PopupMenuItem(value: 'view', child: Text('View')),
                          if (widget.onEdit != null) const PopupMenuItem(value: 'edit', child: Text('Edit')),
                          if (widget.onDelete != null) const PopupMenuItem(value: 'delete', child: Text('Delete')),
                          for (final action in widget.extraActions)
                            PopupMenuItem(
                              value: 'extra:${action.id}',
                              child: Row(children: [
                                if (action.icon != null) ...[
                                  Icon(action.icon, size: 18),
                                  const SizedBox(width: 8),
                                ],
                                Text(action.label),
                              ]),
                            ),
                        ],
                      )),
                  ]);
                }).toList(),
              ),
            ),
        ]),
      ),
    );
  }

  String _keyFor(String label) {
    final words = label.split(' ');
    return words.first.toLowerCase() +
        words.skip(1).map((w) => w.isEmpty ? w : '${w[0].toUpperCase()}${w.substring(1)}').join();
  }
}
