// lib/pages/home/widgets/today_summary_card.dart
//
// TodaySummaryCard
//
// Purpose:
// - Show quick summary numbers at the top of Home
// - Helps user immediately see spending situation
//
// Inputs are already formatted as text to keep this widget "dumb":
// - dayTotalText: "RM 12.34"
// - monthTotalText: "RM 123.45"
// - budgetText: "RM 500.00" OR "Not set"

import 'package:flutter/material.dart';

class TodaySummaryCard extends StatelessWidget {
  final String dayTotalText;
  final String monthTotalText;
  final String budgetText;

  const TodaySummaryCard({
    super.key,
    required this.dayTotalText,
    required this.monthTotalText,
    required this.budgetText,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Expanded(
              child: _SummaryItem(
                label: 'Today',
                value: dayTotalText,
                icon: Icons.today,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _SummaryItem(
                label: 'This month',
                value: monthTotalText,
                icon: Icons.calendar_month,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _SummaryItem(
                label: 'Budget',
                value: budgetText,
                icon: Icons.savings_outlined,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SummaryItem extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;

  const _SummaryItem({
    required this.label,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 18),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.labelLarge,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}
