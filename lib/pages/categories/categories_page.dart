// lib/pages/categories/categories_page.dart
//
// CategoriesPage
//
// Purpose:
// - Show how much you spent per category in the selected month
//
// Uses:
// - SelectedDateProvider -> selected date -> month
// - SpendingProvider -> categoryTotalsForMonth()

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/default_categories.dart';
import '../../core/utils/money_utils.dart';
import '../../state/selected_date_provider.dart';
import '../../state/spending_provider.dart';

class CategoriesPage extends StatelessWidget {
  const CategoriesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final selectedDate = context.watch<SelectedDateProvider>().selectedDate;
    final spending = context.watch<SpendingProvider>();

    final totals = spending.categoryTotalsForMonth(selectedDate);

    // Convert to list for sorting (largest first)
    final rows = defaultCategories.map((c) {
      final total = totals[c.id] ?? 0.0;
      return _CategoryRow(
        id: c.id,
        name: c.name,
        icon: iconFromKey(c.iconKey),
        color: Color(c.colorValue),
        total: total,
      );
    }).toList()..sort((a, b) => b.total.compareTo(a.total));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Categories', overflow: TextOverflow.ellipsis),
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          return Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 900),
              child: Column(
                children: [
                  // Month header
                  Padding(
                    padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
                    child: Card(
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Row(
                          children: [
                            const Icon(Icons.calendar_month),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                'Month: ${selectedDate.year}-${selectedDate.month.toString().padLeft(2, '0')}',
                                style: Theme.of(context).textTheme.titleMedium,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 8),

                  // List
                  Expanded(
                    child: rows.every((r) => r.total == 0.0)
                        ? const Center(
                            child: Padding(
                              padding: EdgeInsets.all(24),
                              child: Text(
                                'No spendings in this month.\nAdd some records to see breakdown.',
                                textAlign: TextAlign.center,
                              ),
                            ),
                          )
                        : ListView.separated(
                            padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
                            itemCount: rows.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(height: 8),
                            itemBuilder: (context, i) {
                              final r = rows[i];
                              return _CategoryTile(row: r);
                            },
                          ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _CategoryRow {
  final String id;
  final String name;
  final IconData icon;
  final Color color;
  final double total;

  _CategoryRow({
    required this.id,
    required this.name,
    required this.icon,
    required this.color,
    required this.total,
  });
}

class _CategoryTile extends StatelessWidget {
  final _CategoryRow row;

  const _CategoryTile({required this.row});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: row.color.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(row.icon, color: row.color),
            ),
            const SizedBox(width: 12),

            Expanded(
              child: Text(
                row.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),

            const SizedBox(width: 12),

            Text(
              formatMoney(row.total),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }
}
