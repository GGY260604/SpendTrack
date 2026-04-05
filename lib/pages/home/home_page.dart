// lib/pages/home/home_page.dart
//
// HomePage (mature v1)
//
// Responsibilities:
// - Main daily spending screen
// - Search + category filter
// - Date browsing
// - List spendings with edit/delete
//
// Depends on:
// - SelectedDateProvider (current day)
// - SpendingProvider (data + filters)

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/default_categories.dart';
import '../../core/utils/date_utils.dart';
import '../../core/utils/money_utils.dart';
import '../../state/selected_date_provider.dart';
import '../../state/settings_provider.dart';
import '../../state/spending_provider.dart';

import '../add_spending/add_spending_page.dart';
import '../edit_spending/edit_spending_page.dart';

import 'widgets/filters_bar.dart';
import 'widgets/spending_tile.dart';
import 'widgets/today_summary_card.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  Future<void> _pickDate(BuildContext context) async {
    final dateProvider = context.read<SelectedDateProvider>();
    final current = dateProvider.selectedDate;

    final picked = await showDatePicker(
      context: context,
      initialDate: current,
      firstDate: DateTime(2020, 1, 1),
      lastDate: DateTime(2100, 12, 31),
    );

    if (picked != null) {
      dateProvider.setDate(picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    final dateProvider = context.watch<SelectedDateProvider>();
    final spendingProvider = context.watch<SpendingProvider>();
    final settings = context.watch<SettingsProvider>();

    final day = dateProvider.selectedDate;
    final dayItems = spendingProvider.forDay(day);
    final dayTotal = spendingProvider.totalForDay(day);

    final monthTotal = spendingProvider.totalForMonth(day);
    final budget = settings.monthlyBudget;

    return Scaffold(
      appBar: AppBar(
        title: const Text('SpendTrack', overflow: TextOverflow.ellipsis),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AddSpendingPage()),
          );
        },
        icon: const Icon(Icons.add),
        label: const Text('Add'),
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          return Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: Column(
                children: [
                  // --- Date bar ---
                  Padding(
                    padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
                    child: Row(
                      children: [
                        IconButton(
                          tooltip: 'Previous day',
                          onPressed: dateProvider.goToPreviousDay,
                          icon: const Icon(Icons.chevron_left),
                        ),
                        Expanded(
                          child: InkWell(
                            borderRadius: BorderRadius.circular(12),
                            onTap: () => _pickDate(context),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 10),
                              child: Column(
                                children: [
                                  Text(
                                    formatDate(day),
                                    style: Theme.of(
                                      context,
                                    ).textTheme.titleMedium,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  Text(
                                    weekdayShort(day),
                                    style: Theme.of(
                                      context,
                                    ).textTheme.labelMedium,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        IconButton(
                          tooltip: 'Next day',
                          onPressed: dateProvider.goToNextDay,
                          icon: const Icon(Icons.chevron_right),
                        ),
                        const SizedBox(width: 6),
                        OutlinedButton(
                          onPressed: dateProvider.goToToday,
                          child: const Text('Today'),
                        ),
                      ],
                    ),
                  ),

                  // --- Summary card (today + budget quick view) ---
                  Padding(
                    padding: const EdgeInsets.fromLTRB(12, 10, 12, 0),
                    child: TodaySummaryCard(
                      dayTotalText: formatMoney(dayTotal),
                      monthTotalText: formatMoney(monthTotal),
                      budgetText: budget <= 0 ? 'Not set' : formatMoney(budget),
                    ),
                  ),

                  // --- Search bar ---
                  Padding(
                    padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
                    child: TextField(
                      onChanged: spendingProvider.setSearchText,
                      decoration: InputDecoration(
                        prefixIcon: const Icon(Icons.search),
                        hintText: 'Search title...',
                        border: const OutlineInputBorder(),
                        isDense: true,
                        suffixIcon: spendingProvider.searchText.isEmpty
                            ? null
                            : IconButton(
                                tooltip: 'Clear search',
                                onPressed: () =>
                                    spendingProvider.setSearchText(''),
                                icon: const Icon(Icons.clear),
                              ),
                      ),
                    ),
                  ),

                  // --- Filters bar (category + clear) ---
                  Padding(
                    padding: const EdgeInsets.fromLTRB(12, 10, 12, 0),
                    child: FiltersBar(
                      selectedCategoryId: spendingProvider.categoryId,
                      categories: defaultCategories,
                      onCategorySelected: spendingProvider.setCategoryFilter,
                      onClearFilters: spendingProvider.clearFilters,
                    ),
                  ),

                  // --- Errors / loading ---
                  if (spendingProvider.isLoading)
                    const Padding(
                      padding: EdgeInsets.all(14),
                      child: LinearProgressIndicator(),
                    ),

                  if (spendingProvider.error != null)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(12, 10, 12, 0),
                      child: _ErrorBanner(message: spendingProvider.error!),
                    ),

                  const SizedBox(height: 8),

                  // --- List ---
                  Expanded(
                    child: dayItems.isEmpty
                        ? const _EmptyState()
                        : ListView.separated(
                            padding: const EdgeInsets.fromLTRB(12, 8, 12, 80),
                            itemCount: dayItems.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(height: 8),
                            itemBuilder: (context, i) {
                              final item = dayItems[i];
                              final cat = categoryById(item.category);

                              return Dismissible(
                                key: ValueKey(item.id),
                                direction: DismissDirection.endToStart,
                                background: Container(
                                  alignment: Alignment.centerRight,
                                  padding: const EdgeInsets.only(right: 16),
                                  color: Theme.of(
                                    context,
                                  ).colorScheme.errorContainer,
                                  child: Icon(
                                    Icons.delete_outline,
                                    color: Theme.of(
                                      context,
                                    ).colorScheme.onErrorContainer,
                                  ),
                                ),
                                confirmDismiss: (_) => _confirmDelete(context),
                                onDismissed: (_) async {
                                  await context.read<SpendingProvider>().delete(
                                    item.id,
                                  );
                                },
                                child: SpendingTile(
                                  title: item.title,
                                  subtitle: cat.name,
                                  amountText: formatMoney(item.amount),
                                  icon: iconFromKey(cat.iconKey),
                                  iconColor: Color(cat.colorValue),
                                  onTap: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) =>
                                            EditSpendingPage(spending: item),
                                      ),
                                    );
                                  },
                                ),
                              );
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

  Future<bool?> _confirmDelete(BuildContext context) {
    return showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete spending?'),
        content: const Text('This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(24),
        child: Text(
          'No spendings for this day.\nTap "Add" to create one.',
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}

class _ErrorBanner extends StatelessWidget {
  final String message;

  const _ErrorBanner({required this.message});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Theme.of(context).colorScheme.errorContainer,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Icon(
              Icons.error_outline,
              color: Theme.of(context).colorScheme.onErrorContainer,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                message,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onErrorContainer,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
