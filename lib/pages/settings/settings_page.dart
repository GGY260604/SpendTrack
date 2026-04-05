// lib/pages/settings/settings_page.dart
//
// SettingsPage (mature v1)
//
// Features:
// - Account page link (upgrade/sign out)
// - Theme mode selection (system/light/dark)
// - Monthly budget input
// - Export CSV (saved into app documents directory)
// - Clear all data (spendings) for current user
//
// UI safety:
// - SafeArea
// - SingleChildScrollView
// - ConstrainedBox maxWidth

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';

import '../../core/utils/csv_utils.dart';
import '../../core/utils/date_utils.dart';
import '../../core/utils/money_utils.dart';
import '../../state/settings_provider.dart';
import '../../state/spending_provider.dart';

import '../auth/account_page.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  final _budgetController = TextEditingController();
  bool _exporting = false;

  @override
  void dispose() {
    _budgetController.dispose();
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    // Pre-fill budget field with current value
    final budget = context.read<SettingsProvider>().monthlyBudget;
    _budgetController.text = budget <= 0 ? '' : budget.toStringAsFixed(2);
  }

  Future<void> _saveBudget() async {
    FocusScope.of(context).unfocus();

    final raw = _budgetController.text.trim();
    final value = raw.isEmpty ? 0.0 : double.tryParse(raw);

    if (value == null || value < 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a valid budget amount.')),
      );
      return;
    }

    await context.read<SettingsProvider>().setMonthlyBudget(value);

    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Budget saved ✅')));
  }

  Future<void> _exportCsv() async {
    if (_exporting) return;

    setState(() => _exporting = true);

    try {
      final spendings = context.read<SpendingProvider>().all;

      // Build CSV rows
      final rows = <List<dynamic>>[
        ['id', 'title', 'amount', 'category', 'date'],
        ...spendings.map(
          (s) => [s.id, s.title, s.amount, s.category, formatDate(s.date)],
        ),
      ];

      final csv = toCsv(rows);

      // Save to app documents directory
      final dir = await getApplicationDocumentsDirectory();
      final fileName =
          'spendtrack_export_${DateTime.now().millisecondsSinceEpoch}.csv';
      final file = File('${dir.path}/$fileName');

      await file.writeAsString(csv);

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Exported ✅ Saved to: ${file.path}')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Export failed: $e')));
    } finally {
      if (mounted) setState(() => _exporting = false);
    }
  }

  Future<void> _clearAllSpendings() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear all spendings?'),
        content: const Text(
          'This deletes ALL spendings for this user. Cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Clear'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    try {
      await context.read<SpendingProvider>().clearAll();

      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('All spendings cleared ✅')));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Clear failed: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();
    final spending = context.watch<SpendingProvider>();

    final currentMonthTotal = spending.totalForMonth(
      DateTime.now(),
    ); // quick view for current month

    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings', overflow: TextOverflow.ellipsis),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 700),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // --- Account ---
                  Card(
                    child: ListTile(
                      leading: const Icon(Icons.person_outline),
                      title: const Text(
                        'Account',
                        overflow: TextOverflow.ellipsis,
                      ),
                      subtitle: const Text('Upgrade, sign out, view UID'),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const AccountPage(),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 12),

                  // --- Theme ---
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            'Theme',
                            style: Theme.of(context).textTheme.titleMedium,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 10),

                          DropdownButtonFormField<ThemeMode>(
                            initialValue: settings.themeMode,
                            decoration: const InputDecoration(
                              border: OutlineInputBorder(),
                              isDense: true,
                              labelText: 'Theme mode',
                            ),
                            items: const [
                              DropdownMenuItem(
                                value: ThemeMode.system,
                                child: Text('System'),
                              ),
                              DropdownMenuItem(
                                value: ThemeMode.light,
                                child: Text('Light'),
                              ),
                              DropdownMenuItem(
                                value: ThemeMode.dark,
                                child: Text('Dark'),
                              ),
                            ],
                            onChanged: (mode) {
                              if (mode != null) {
                                settings.setThemeMode(mode);
                              }
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // --- Budget ---
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            'Monthly Budget',
                            style: Theme.of(context).textTheme.titleMedium,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Current month spent: ${formatMoney(currentMonthTotal)}',
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 12),
                          TextField(
                            controller: _budgetController,
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            decoration: const InputDecoration(
                              labelText: 'Budget (RM)',
                              hintText: 'e.g. 800',
                              border: OutlineInputBorder(),
                              isDense: true,
                            ),
                          ),
                          const SizedBox(height: 10),
                          ElevatedButton.icon(
                            onPressed: settings.isLoading ? null : _saveBudget,
                            icon: const Icon(Icons.save),
                            label: const Text('Save Budget'),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // --- Export ---
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            'Export',
                            style: Theme.of(context).textTheme.titleMedium,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Export all spendings into a CSV file (for Excel/Google Sheets).',
                          ),
                          const SizedBox(height: 12),
                          OutlinedButton.icon(
                            onPressed: _exporting ? null : _exportCsv,
                            icon: _exporting
                                ? const SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  )
                                : const Icon(Icons.download),
                            label: Text(
                              _exporting ? 'Exporting...' : 'Export CSV',
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // --- Developer tools ---
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            'Developer Tools',
                            style: Theme.of(context).textTheme.titleMedium,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 10),
                          OutlinedButton.icon(
                            onPressed: _clearAllSpendings,
                            icon: const Icon(Icons.delete_outline),
                            label: const Text('Clear ALL Spendings'),
                          ),
                        ],
                      ),
                    ),
                  ),

                  if (settings.error != null) ...[
                    const SizedBox(height: 12),
                    _ErrorBanner(message: settings.error!),
                  ],
                ],
              ),
            ),
          ),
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
