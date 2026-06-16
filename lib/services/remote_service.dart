import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';

class RemoteService {
  static final RemoteService _instance = RemoteService._internal();
  factory RemoteService() => _instance;
  RemoteService._internal();

  bool _enabled = false;

  Future<void> init() async {
    try {
      await Firebase.initializeApp();
      _enabled = true;
    } catch (e) {
      // Firebase not configured; remote sync disabled
      _enabled = false;
    }
  }

  bool get enabled => _enabled;

  FirebaseFirestore get _db => FirebaseFirestore.instance;

  Future<void> upsertBorrower(Map<String, dynamic> data, String id) async {
    if (!_enabled) return;
    try {
      await _db.collection('borrowers').doc(id).set(data);
    } catch (e) {
      // ignore network errors for now
    }
  }

  Future<void> deleteBorrower(String id) async {
    if (!_enabled) return;
    try {
      await _db.collection('borrowers').doc(id).delete();
    } catch (e) {}
  }

  Future<void> upsertProvider(Map<String, dynamic> data, String id) async {
    if (!_enabled) return;
    try {
      await _db.collection('providers').doc(id).set(data);
    } catch (e) {}
  }

  Future<void> upsertProduct(Map<String, dynamic> data, String id) async {
    if (!_enabled) return;
    try {
      await _db.collection('products').doc(id).set(data);
    } catch (e) {}
  }

  Future<void> upsertTransaction(Map<String, dynamic> data, String id) async {
    if (!_enabled) return;
    try {
      await _db.collection('transactions').doc(id).set(data);
    } catch (e) {}
  }

  Future<void> upsertPayment(Map<String, dynamic> data, String id) async {
    if (!_enabled) return;
    try {
      await _db.collection('payments').doc(id).set(data);
    } catch (e) {}
  }

  Future<void> deleteTransaction(String id) async {
    if (!_enabled) return;
    try {
      await _db.collection('transactions').doc(id).delete();
    } catch (e) {}
  }

  Future<void> syncAll({
    required List<Map<String, dynamic>> products,
    required List<Map<String, dynamic>> borrowers,
    required List<Map<String, dynamic>> providers,
    required List<Map<String, dynamic>> transactions,
    required List<Map<String, dynamic>> payments,
  }) async {
    if (!_enabled) return;
    try {
      final batch = _db.batch();
      for (final p in products) {
        final id = p['id'].toString();
        final ref = _db.collection('products').doc(id);
        batch.set(ref, p);
      }
      for (final b in borrowers) {
        final id = b['id'].toString();
        final ref = _db.collection('borrowers').doc(id);
        batch.set(ref, b);
      }
      for (final pr in providers) {
        final id = pr['id'].toString();
        final ref = _db.collection('providers').doc(id);
        batch.set(ref, pr);
      }
      for (final t in transactions) {
        final id = t['id'].toString();
        final ref = _db.collection('transactions').doc(id);
        batch.set(ref, t);
      }
      for (final pay in payments) {
        final id = pay['id'].toString();
        final ref = _db.collection('payments').doc(id);
        batch.set(ref, pay);
      }
      await batch.commit();
    } catch (e) {
      // ignore sync errors
    }
  }
}
