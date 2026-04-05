// lib/services/repositories/firestore_spending_repository.dart
//
// FirestoreSpendingRepository (Mature version)
//
// Firestore structure:
// users/{uid}/spendings/{spendingId}
//
// Features:
// ✅ watchAll() uses snapshots() for real-time sync
// ✅ add/update/delete per document (efficient)
// ✅ data conversion safety
//
// Note:
// AuthService ensures a user exists (guest or logged-in).

import 'package:cloud_firestore/cloud_firestore.dart';

import '../../models/spending.dart';
import '../firebase/auth_service.dart';
import 'spending_repository.dart';

class FirestoreSpendingRepository implements SpendingRepository {
  final FirebaseFirestore _firestore;
  final AuthService _authService;

  FirestoreSpendingRepository(this._firestore, this._authService);

  Future<CollectionReference<Map<String, dynamic>>> _col() async {
    final user = _authService.currentUser; // <-- add this getter if missing
    if (user == null) {
      throw Exception('Not signed in');
    }
    return _firestore.collection('users').doc(user.uid).collection('spendings');
  }

  Spending _fromDoc(QueryDocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data();

    final rawDate = data['date'];
    DateTime date;
    if (rawDate is Timestamp) {
      date = rawDate.toDate();
    } else {
      date = DateTime.tryParse(rawDate?.toString() ?? '') ?? DateTime.now();
    }

    final rawAmount = data['amount'];
    double amount;
    if (rawAmount is num) {
      amount = rawAmount.toDouble();
    } else {
      amount = double.tryParse(rawAmount?.toString() ?? '') ?? 0.0;
    }

    return Spending(
      id: doc.id,
      title: (data['title'] ?? '').toString(),
      amount: amount,
      category: (data['category'] ?? '').toString(),
      date: date,
    );
  }

  Map<String, dynamic> _toMap(Spending s, {required bool isCreate}) {
    return {
      'title': s.title,
      'amount': s.amount,
      'category': s.category,
      'date': Timestamp.fromDate(s.date),
      'updatedAt': FieldValue.serverTimestamp(),
      if (isCreate) 'createdAt': FieldValue.serverTimestamp(),
    };
  }

  @override
  Stream<List<Spending>> watchAll() async* {
    final col = await _col();

    // Order by date desc for nice UI
    final query = col.orderBy('date', descending: true);

    yield* query.snapshots().map((snapshot) {
      final list = snapshot.docs.map(_fromDoc).toList();
      return list;
    });
  }

  @override
  Future<List<Spending>> loadAll() async {
    final col = await _col();
    final snapshot = await col.orderBy('date', descending: true).get();
    return snapshot.docs.map(_fromDoc).toList();
  }

  @override
  Future<void> add(Spending spending) async {
    final col = await _col();
    await col.doc(spending.id).set(_toMap(spending, isCreate: true));
  }

  @override
  Future<void> update(Spending spending) async {
    final col = await _col();
    await col
        .doc(spending.id)
        .set(_toMap(spending, isCreate: false), SetOptions(merge: true));
  }

  @override
  Future<void> delete(String id) async {
    final col = await _col();
    await col.doc(id).delete();
  }

  @override
  Future<void> clearAll() async {
    final col = await _col();
    final snapshot = await col.get();

    final batch = _firestore.batch();
    for (final doc in snapshot.docs) {
      batch.delete(doc.reference);
    }
    await batch.commit();
  }
}
