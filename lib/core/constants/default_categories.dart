// lib/core/constants/default_categories.dart
//
// Default categories used by SpendTrack.
//
// Why store categories as constants?
// - Avoid needing a database for categories in v1
// - Easy to add/edit categories later
//
// IMPORTANT:
// - We store icon as a string key (iconKey)
// - UI uses iconFromKey(iconKey) to get IconData
//
// This keeps Category model clean (no Flutter import in model),
// but because IconData is Flutter, this file imports Flutter.

import 'package:flutter/material.dart';

import '../../models/category.dart';

const List<Category> defaultCategories = [
  Category(id: 'food', name: 'Food', iconKey: 'food', colorValue: 0xFFEF5350),
  Category(
    id: 'transport',
    name: 'Transport',
    iconKey: 'transport',
    colorValue: 0xFF42A5F5,
  ),
  Category(
    id: 'shopping',
    name: 'Shopping',
    iconKey: 'shopping',
    colorValue: 0xFFAB47BC,
  ),
  Category(
    id: 'bills',
    name: 'Bills',
    iconKey: 'bills',
    colorValue: 0xFFFFA726,
  ),
  Category(
    id: 'entertainment',
    name: 'Entertainment',
    iconKey: 'entertainment',
    colorValue: 0xFF26A69A,
  ),
  Category(
    id: 'health',
    name: 'Health',
    iconKey: 'health',
    colorValue: 0xFF66BB6A,
  ),
  Category(
    id: 'education',
    name: 'Education',
    iconKey: 'education',
    colorValue: 0xFF5C6BC0,
  ),
  Category(
    id: 'others',
    name: 'Others',
    iconKey: 'others',
    colorValue: 0xFF8D6E63,
  ),
];

/// Find category by id.
/// If not found, return "Others" to avoid crashes.
Category categoryById(String id) {
  for (final c in defaultCategories) {
    if (c.id == id) return c;
  }
  return defaultCategories.last;
}

/// Map our iconKey string to a real IconData.
/// This approach is scalable: you can add more keys later.
IconData iconFromKey(String key) {
  switch (key) {
    case 'food':
      return Icons.restaurant;
    case 'transport':
      return Icons.directions_car;
    case 'shopping':
      return Icons.shopping_bag;
    case 'bills':
      return Icons.receipt_long;
    case 'entertainment':
      return Icons.movie;
    case 'health':
      return Icons.favorite;
    case 'education':
      return Icons.school;
    case 'others':
    default:
      return Icons.category;
  }
}
