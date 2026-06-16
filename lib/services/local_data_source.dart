import 'dart:convert';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/app_models.dart';
import 'data_source.dart';

class LocalDataSource implements DataSource {
  static const String _boxName = 'dairy_app_box';
  static const String _productsKey = 'products';
  static const String _borrowersKey = 'borrowers';
  static const String _providersKey = 'providers';
  static const String _transactionsKey = 'transactions';
  static const String _paymentsKey = 'payments';
  static const String _languageKey = 'language';

  late Box<String> _box;

  Future<void> init() async {
    await Hive.initFlutter();
    _box = await Hive.openBox<String>(_boxName);
  }

  @override
  Future<List<Product>> getProducts() async {
    try {
      final json = _box.get(_productsKey);
      if (json == null) return [];
      return (jsonDecode(json) as List)
          .map((e) => Product.fromMap(e as Map<String, dynamic>))
          .toList();
    } catch (e) {
      return [];
    }
  }

  @override
  Future<List<Borrower>> getBorrowers() async {
    try {
      final json = _box.get(_borrowersKey);
      if (json == null) return [];
      return (jsonDecode(json) as List)
          .map((e) => Borrower.fromMap(e as Map<String, dynamic>))
          .toList();
    } catch (e) {
      return [];
    }
  }

  @override
  Future<List<DairyProvider>> getProviders() async {
    try {
      final json = _box.get(_providersKey);
      if (json == null) return [];
      return (jsonDecode(json) as List)
          .map((e) => DairyProvider.fromMap(e as Map<String, dynamic>))
          .toList();
    } catch (e) {
      return [];
    }
  }

  @override
  Future<List<Transaction>> getTransactions() async {
    try {
      final json = _box.get(_transactionsKey);
      if (json == null) return [];
      return (jsonDecode(json) as List)
          .map((e) => Transaction.fromMap(e as Map<String, dynamic>))
          .toList();
    } catch (e) {
      return [];
    }
  }

  @override
  Future<List<Payment>> getPayments() async {
    try {
      final json = _box.get(_paymentsKey);
      if (json == null) return [];
      return (jsonDecode(json) as List)
          .map((e) => Payment.fromMap(e as Map<String, dynamic>))
          .toList();
    } catch (e) {
      return [];
    }
  }

  @override
  Future<String> getLanguage() async {
    return _box.get(_languageKey) ?? 'en';
  }

  @override
  Future<void> saveProducts(List<Product> products) async {
    await _box.put(_productsKey, jsonEncode(products.map((p) => p.toMap()).toList()));
  }

  @override
  Future<void> saveBorrowers(List<Borrower> borrowers) async {
    await _box.put(_borrowersKey, jsonEncode(borrowers.map((b) => b.toMap()).toList()));
  }

  @override
  Future<void> saveProviders(List<DairyProvider> providers) async {
    await _box.put(_providersKey, jsonEncode(providers.map((p) => p.toMap()).toList()));
  }

  @override
  Future<void> saveTransactions(List<Transaction> transactions) async {
    await _box.put(_transactionsKey, jsonEncode(transactions.map((t) => t.toMap()).toList()));
  }

  @override
  Future<void> savePayments(List<Payment> payments) async {
    await _box.put(_paymentsKey, jsonEncode(payments.map((p) => p.toMap()).toList()));
  }

  @override
  Future<void> saveLanguage(String language) async {
    await _box.put(_languageKey, language);
  }
}
