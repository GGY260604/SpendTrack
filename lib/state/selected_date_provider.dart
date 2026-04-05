// lib/state/selected_date_provider.dart
//
// SelectedDateProvider
//
// Purpose:
// - Hold the currently selected date that user is browsing
// - Allow pages (Home/Stats/Categories) to stay consistent
//
// We always store "dateOnly" to avoid time bugs.

import 'package:flutter/foundation.dart';

import '../core/utils/date_utils.dart';

class SelectedDateProvider extends ChangeNotifier {
  DateTime _selectedDate = dateOnly(DateTime.now());

  DateTime get selectedDate => _selectedDate;

  void setDate(DateTime date) {
    _selectedDate = dateOnly(date);
    notifyListeners();
  }

  void goToPreviousDay() {
    _selectedDate = _selectedDate.subtract(const Duration(days: 1));
    notifyListeners();
  }

  void goToNextDay() {
    _selectedDate = _selectedDate.add(const Duration(days: 1));
    notifyListeners();
  }

  void goToToday() {
    _selectedDate = dateOnly(DateTime.now());
    notifyListeners();
  }
}
