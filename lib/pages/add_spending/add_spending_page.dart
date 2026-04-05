// lib/pages/add_spending/add_spending_page.dart
//
// AddSpendingPage
//
// Purpose:
// - Collect user input to create a new spending record
// - Validate inputs
// - Call SpendingProvider.add() to persist (Firestore/local)
//
// UI safety:
// - SafeArea
// - SingleChildScrollView (no overflow)
// - viewInsets padding (keyboard safe)

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/default_categories.dart';
import '../../core/utils/date_utils.dart';
import '../../state/selected_date_provider.dart';
import '../../state/spending_provider.dart';
import '../../models/spending.dart';

class AddSpendingPage extends StatefulWidget {
  const AddSpendingPage({super.key});

  @override
  State<AddSpendingPage> createState() => _AddSpendingPageState();
}

class _AddSpendingPageState extends State<AddSpendingPage> {
  final _formKey = GlobalKey<FormState>();

  final _titleController = TextEditingController();
  final _amountController = TextEditingController();

  String _categoryId = defaultCategories.first.id;
  DateTime _date = dateOnly(DateTime.now());

  bool _isSaving = false;

  @override
  void initState() {
    super.initState();

    // Default date = currently selected day from Home
    final selected = context.read<SelectedDateProvider>().selectedDate;
    _date = dateOnly(selected);
  }

  @override
  void dispose() {
    _titleController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2020, 1, 1),
      lastDate: DateTime(2100, 12, 31),
    );

    if (picked != null) {
      setState(() => _date = dateOnly(picked));
    }
  }

  Future<void> _save() async {
    FocusScope.of(context).unfocus();

    final ok = _formKey.currentState?.validate() ?? false;
    if (!ok) return;

    setState(() => _isSaving = true);

    try {
      final provider = context.read<SpendingProvider>();

      final id = provider.generateId();
      final title = _titleController.text.trim();
      final amount = double.parse(_amountController.text.trim());

      final spending = Spending(
        id: id,
        title: title,
        amount: amount,
        category: _categoryId,
        date: _date,
      );

      await provider.add(spending);

      if (!mounted) return;
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Save failed: $e')));
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Add Spending', overflow: TextOverflow.ellipsis),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(16, 16, 16, 16 + bottomInset),
          child: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 600),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextFormField(
                      controller: _titleController,
                      enabled: !_isSaving,
                      textInputAction: TextInputAction.next,
                      decoration: const InputDecoration(
                        labelText: 'Title',
                        hintText: 'e.g. Lunch, Grab, Book',
                        border: OutlineInputBorder(),
                      ),
                      validator: (value) {
                        final v = (value ?? '').trim();
                        if (v.isEmpty) return 'Title is required';
                        if (v.length > 60) return 'Max 60 characters';
                        return null;
                      },
                    ),
                    const SizedBox(height: 12),

                    TextFormField(
                      controller: _amountController,
                      enabled: !_isSaving,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      textInputAction: TextInputAction.next,
                      decoration: const InputDecoration(
                        labelText: 'Amount (RM)',
                        hintText: 'e.g. 12.50',
                        border: OutlineInputBorder(),
                      ),
                      validator: (value) {
                        final v = (value ?? '').trim();
                        if (v.isEmpty) return 'Amount is required';

                        final parsed = double.tryParse(v);
                        if (parsed == null) return 'Enter a valid number';
                        if (parsed <= 0) return 'Must be greater than 0';
                        if (parsed >= 1000000) return 'Too large';
                        return null;
                      },
                    ),
                    const SizedBox(height: 12),

                    DropdownButtonFormField<String>(
                      initialValue: _categoryId,
                      isExpanded: true,
                      decoration: const InputDecoration(
                        labelText: 'Category',
                        border: OutlineInputBorder(),
                      ),
                      items: defaultCategories.map((c) {
                        return DropdownMenuItem<String>(
                          value: c.id,
                          child: Row(
                            children: [
                              Icon(
                                iconFromKey(c.iconKey),
                                size: 18,
                                color: Color(c.colorValue),
                              ),
                              const SizedBox(width: 10),
                              Text(c.name),
                            ],
                          ),
                        );
                      }).toList(),
                      onChanged: _isSaving
                          ? null
                          : (v) {
                              if (v != null) setState(() => _categoryId = v);
                            },
                    ),
                    const SizedBox(height: 12),

                    OutlinedButton.icon(
                      onPressed: _isSaving ? null : _pickDate,
                      icon: const Icon(Icons.calendar_month),
                      label: Text('Date: ${formatDate(_date)}'),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                    ),

                    const SizedBox(height: 20),

                    ElevatedButton.icon(
                      onPressed: _isSaving ? null : _save,
                      icon: _isSaving
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.save),
                      label: Text(_isSaving ? 'Saving...' : 'Save'),
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
