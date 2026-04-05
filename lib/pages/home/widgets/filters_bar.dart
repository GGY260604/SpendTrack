// lib/pages/home/widgets/filters_bar.dart
//
// FiltersBar (icons + overflow-safe)

import 'package:flutter/material.dart';

import '../../../core/constants/default_categories.dart'; // iconFromKey()
import '../../../models/category.dart';

class FiltersBar extends StatelessWidget {
  final String? selectedCategoryId;
  final List<Category> categories;

  final void Function(String? categoryId) onCategorySelected;
  final VoidCallback onClearFilters;

  const FiltersBar({
    super.key,
    required this.selectedCategoryId,
    required this.categories,
    required this.onCategorySelected,
    required this.onClearFilters,
  });

  bool get _hasActiveFilter => selectedCategoryId != null;

  Widget _item({required IconData icon, Color? color, required String text}) {
    // Key: use Flexible (not Expanded) and keep Row compact
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 18, color: color),
        const SizedBox(width: 8),
        Flexible(
          child: Text(text, maxLines: 1, overflow: TextOverflow.ellipsis),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: DropdownButtonFormField<String?>(
            initialValue: selectedCategoryId,
            isExpanded:
                true, // ✅ IMPORTANT: prevents overflow in selected display
            decoration: const InputDecoration(
              labelText: 'Category',
              border: OutlineInputBorder(),
              isDense: true,
            ),
            items: [
              DropdownMenuItem<String?>(
                value: null,
                child: _item(
                  icon: Icons.category_outlined,
                  text: 'All categories',
                ),
              ),
              ...categories.map((c) {
                return DropdownMenuItem<String?>(
                  value: c.id,
                  child: _item(
                    icon: iconFromKey(c.iconKey),
                    color: Color(c.colorValue),
                    text: c.name,
                  ),
                );
              }),
            ],

            // ✅ Selected display also uses same safe widget
            selectedItemBuilder: (context) {
              return [
                Align(
                  alignment: Alignment.centerLeft,
                  child: _item(
                    icon: Icons.category_outlined,
                    text: 'All categories',
                  ),
                ),
                ...categories.map((c) {
                  return Align(
                    alignment: Alignment.centerLeft,
                    child: _item(
                      icon: iconFromKey(c.iconKey),
                      color: Color(c.colorValue),
                      text: c.name,
                    ),
                  );
                }),
              ];
            },

            onChanged: onCategorySelected,
          ),
        ),

        if (_hasActiveFilter)
          Padding(
            padding: const EdgeInsets.only(left: 10),
            child: OutlinedButton.icon(
              onPressed: onClearFilters,
              icon: const Icon(Icons.clear),
              label: const Text('Clear'),
            ),
          ),
      ],
    );
  }
}
