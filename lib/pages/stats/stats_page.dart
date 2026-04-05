// lib/pages/stats/stats_page.dart
//
// StatsPage (mature v1)
//
// Features:
// - Monthly budget progress (used / remaining)
// - Pie chart: category breakdown for selected month
// - Bar chart: last 7 days (ending at selected day)
//
// Uses:
// - SelectedDateProvider: controls which day/month is being analyzed
// - SpendingProvider: provides totals and breakdown
// - SettingsProvider: provides monthly budget
//
// Chart library: fl_chart

import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/default_categories.dart';
import '../../core/utils/date_utils.dart';
import '../../core/utils/money_utils.dart';
import '../../state/selected_date_provider.dart';
import '../../state/settings_provider.dart';
import '../../state/spending_provider.dart';

class StatsPage extends StatelessWidget {
  const StatsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final selectedDay = context.watch<SelectedDateProvider>().selectedDate;
    final spending = context.watch<SpendingProvider>();
    final settings = context.watch<SettingsProvider>();

    final monthTotal = spending.totalForMonth(selectedDay);
    final budget = settings.monthlyBudget;

    final usedPct = clampPercentage(
      calculatePercentage(current: monthTotal, budget: budget),
    );

    final last7Days = last7DaysEndingAt(selectedDay);
    final last7Totals = last7Days.map((d) => spending.totalForDay(d)).toList();

    final catTotals = spending.categoryTotalsForMonth(selectedDay);

    // Build pie sections from categories that have > 0
    final pieSections = <PieChartSectionData>[];
    for (final c in defaultCategories) {
      final value = catTotals[c.id] ?? 0.0;
      if (value <= 0) continue;

      pieSections.add(
        PieChartSectionData(
          value: value,
          title: '', // we show legend instead (cleaner on small screens)
          radius: 48,
          color: Color(c.colorValue),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Stats', overflow: TextOverflow.ellipsis),
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          return Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 900),
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(12, 12, 12, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _MonthHeader(selectedDay: selectedDay),

                    const SizedBox(height: 12),

                    _BudgetCard(
                      budget: budget,
                      monthTotal: monthTotal,
                      usedPct: usedPct,
                    ),

                    const SizedBox(height: 12),

                    _CardShell(
                      title: 'Category Breakdown (This Month)',
                      child: pieSections.isEmpty
                          ? const Padding(
                              padding: EdgeInsets.symmetric(vertical: 18),
                              child: Center(
                                child: Text('No data yet for this month.'),
                              ),
                            )
                          : Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                SizedBox(
                                  height: 220,
                                  child: PieChart(
                                    PieChartData(
                                      sections: pieSections,
                                      sectionsSpace: 2,
                                      centerSpaceRadius: 42,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 8),
                                _PieLegend(catTotals: catTotals),
                              ],
                            ),
                    ),

                    const SizedBox(height: 12),

                    _CardShell(
                      title: 'Last 7 Days',
                      child: _Last7DaysBarChart(
                        days: last7Days,
                        totals: last7Totals,
                      ),
                    ),

                    const SizedBox(height: 12),

                    _CardShell(
                      title: 'Quick Numbers',
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _KeyValueRow(
                            label: 'Selected day total',
                            value: formatMoney(
                              spending.totalForDay(selectedDay),
                            ),
                          ),
                          const SizedBox(height: 8),
                          _KeyValueRow(
                            label: 'Selected month total',
                            value: formatMoney(monthTotal),
                          ),
                          const SizedBox(height: 8),
                          _KeyValueRow(
                            label: 'Budget',
                            value: budget <= 0
                                ? 'Not set'
                                : formatMoney(budget),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _MonthHeader extends StatelessWidget {
  final DateTime selectedDay;

  const _MonthHeader({required this.selectedDay});

  @override
  Widget build(BuildContext context) {
    final text =
        '${selectedDay.year}-${selectedDay.month.toString().padLeft(2, '0')}';
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            const Icon(Icons.calendar_month),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                'Month: $text',
                style: Theme.of(context).textTheme.titleMedium,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            Text(
              'Day: ${formatDate(selectedDay)}',
              style: Theme.of(context).textTheme.labelMedium,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}

class _BudgetCard extends StatelessWidget {
  final double budget;
  final double monthTotal;
  final double usedPct;

  const _BudgetCard({
    required this.budget,
    required this.monthTotal,
    required this.usedPct,
  });

  @override
  Widget build(BuildContext context) {
    final remaining = (budget <= 0) ? 0.0 : (budget - monthTotal);
    final overBudget = budget > 0 && monthTotal > budget;

    return _CardShell(
      title: 'Monthly Budget',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _KeyValueRow(label: 'Spent', value: formatMoney(monthTotal)),
          const SizedBox(height: 8),
          _KeyValueRow(
            label: 'Budget',
            value: budget <= 0 ? 'Not set' : formatMoney(budget),
          ),
          const SizedBox(height: 8),
          _KeyValueRow(
            label: overBudget ? 'Over by' : 'Remaining',
            value: budget <= 0
                ? '—'
                : formatMoney(
                    overBudget
                        ? (monthTotal - budget)
                        : math.max(0.0, remaining),
                  ),
            valueStyle: TextStyle(
              fontWeight: FontWeight.bold,
              color: overBudget ? Theme.of(context).colorScheme.error : null,
            ),
          ),
          const SizedBox(height: 14),

          // Progress (safe even if budget is not set)
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: budget <= 0 ? 0 : usedPct,
              minHeight: 10,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            budget <= 0
                ? 'Set a budget in Settings to see progress.'
                : '${(usedPct * 100).toStringAsFixed(0)}% used',
            style: Theme.of(context).textTheme.labelMedium,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

class _PieLegend extends StatelessWidget {
  final Map<String, double> catTotals;

  const _PieLegend({required this.catTotals});

  @override
  Widget build(BuildContext context) {
    // Show only categories with > 0, sorted desc
    final entries =
        defaultCategories
            .map((c) => MapEntry(c, catTotals[c.id] ?? 0.0))
            .where((e) => e.value > 0)
            .toList()
          ..sort((a, b) => b.value.compareTo(a.value));

    return Column(
      children: entries.map((e) {
        final c = e.key;
        final value = e.value;
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Row(
            children: [
              Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  color: Color(c.colorValue),
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  c.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 10),
              Text(
                formatMoney(value),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}

class _Last7DaysBarChart extends StatelessWidget {
  final List<DateTime> days;
  final List<double> totals;

  const _Last7DaysBarChart({required this.days, required this.totals});

  @override
  Widget build(BuildContext context) {
    final maxValue = totals.isEmpty ? 0.0 : totals.reduce(math.max);
    final safeMax = maxValue <= 0 ? 10.0 : maxValue * 1.2;

    final groups = <BarChartGroupData>[];
    for (int i = 0; i < days.length; i++) {
      groups.add(
        BarChartGroupData(
          x: i,
          barRods: [
            BarChartRodData(
              toY: totals[i],
              width: 14,
              borderRadius: BorderRadius.circular(6),
            ),
          ],
        ),
      );
    }

    return SizedBox(
      height: 260,
      child: BarChart(
        BarChartData(
          maxY: safeMax,
          minY: 0,
          barGroups: groups,
          gridData: const FlGridData(show: true),
          borderData: FlBorderData(show: false),
          titlesData: FlTitlesData(
            topTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            rightTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 46,
                getTitlesWidget: (value, meta) {
                  // Keep labels not too dense
                  if (value == 0) return const SizedBox.shrink();
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: Text(
                      value.toStringAsFixed(0),
                      style: Theme.of(context).textTheme.labelSmall,
                      overflow: TextOverflow.ellipsis,
                    ),
                  );
                },
              ),
            ),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 32,
                getTitlesWidget: (value, meta) {
                  final i = value.toInt();
                  if (i < 0 || i >= days.length) return const SizedBox.shrink();

                  // Show only day number for compactness
                  final d = days[i];
                  final label = '${d.day}';

                  return Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(
                      label,
                      style: Theme.of(context).textTheme.labelSmall,
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CardShell extends StatelessWidget {
  final String title;
  final Widget child;

  const _CardShell({required this.title, required this.child});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              title,
              style: Theme.of(context).textTheme.titleMedium,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 12),
            child,
          ],
        ),
      ),
    );
  }
}

class _KeyValueRow extends StatelessWidget {
  final String label;
  final String value;
  final TextStyle? valueStyle;

  const _KeyValueRow({
    required this.label,
    required this.value,
    this.valueStyle,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(child: Text(label, overflow: TextOverflow.ellipsis)),
        const SizedBox(width: 12),
        Text(
          value,
          overflow: TextOverflow.ellipsis,
          style: valueStyle ?? const TextStyle(fontWeight: FontWeight.bold),
        ),
      ],
    );
  }
}
