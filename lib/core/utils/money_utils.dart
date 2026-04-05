// lib/core/utils/money_utils.dart
//
// Money utilities for SpendTrack.
//
// Purpose:
// - Centralize all money formatting and calculations
// - Keep UI simple and clean
//
// Note:
// We keep formatting simple (no intl package yet).
// Later, you can upgrade to intl for localization.

import '../../models/spending.dart';

/// Format money as RM 12.34
String formatMoney(double value) {
  return 'RM ${value.toStringAsFixed(2)}';
}

/// Sum a list of spendings.
double sumAmounts(List<Spending> items) {
  double total = 0.0;
  for (final s in items) {
    total += s.amount;
  }
  return total;
}

/// Calculate percentage (e.g. used for budget progress).
///
/// Example:
///   current = 300
///   budget = 1000
///   => 0.3
double calculatePercentage({required double current, required double budget}) {
  if (budget <= 0) return 0.0;
  return current / budget;
}

/// Clamp percentage between 0 and 1 (safe for progress bars).
double clampPercentage(double value) {
  if (value < 0) return 0;
  if (value > 1) return 1;
  return value;
}
