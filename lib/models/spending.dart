// lib/models/spending.dart
//
// Spending model
//
// Represents one spending record.
// This model is kept framework-independent (no Firebase types here).
//
// Later, repository layer converts between:
// - Firestore Timestamp <-> DateTime
// - Map<String, dynamic> <-> Spending

class Spending {
  final String id;
  final String title;
  final double amount;
  final String category; // store category id
  final DateTime date;

  const Spending({
    required this.id,
    required this.title,
    required this.amount,
    required this.category,
    required this.date,
  });

  Spending copyWith({
    String? id,
    String? title,
    double? amount,
    String? category,
    DateTime? date,
  }) {
    return Spending(
      id: id ?? this.id,
      title: title ?? this.title,
      amount: amount ?? this.amount,
      category: category ?? this.category,
      date: date ?? this.date,
    );
  }

  // Local storage (SharedPreferences) uses JSON.
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'amount': amount,
      'category': category,
      // ISO string is easiest for local storage
      'date': date.toIso8601String(),
    };
  }

  static Spending fromJson(Map<String, dynamic> json) {
    return Spending(
      id: (json['id'] ?? '').toString(),
      title: (json['title'] ?? '').toString(),
      amount: (json['amount'] is num)
          ? (json['amount'] as num).toDouble()
          : double.tryParse(json['amount']?.toString() ?? '') ?? 0.0,
      category: (json['category'] ?? '').toString(),
      date: DateTime.tryParse(json['date']?.toString() ?? '') ?? DateTime.now(),
    );
  }
}
