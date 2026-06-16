import '../models/app_models.dart';
import 'data_source.dart';
import 'remote_service.dart';

class RemoteDataSource implements DataSource {
  final RemoteService _remote = RemoteService();

  bool get isEnabled => _remote.enabled;

  @override
  Future<List<Product>> getProducts() async {
    // Remote read not implemented; read from local cache
    return [];
  }

  @override
  Future<List<Borrower>> getBorrowers() async {
    return [];
  }

  @override
  Future<List<DairyProvider>> getProviders() async {
    return [];
  }

  @override
  Future<List<Transaction>> getTransactions() async {
    return [];
  }

  @override
  Future<List<Payment>> getPayments() async {
    return [];
  }

  @override
  Future<String> getLanguage() async {
    return 'en';
  }

  @override
  Future<void> saveProducts(List<Product> products) async {
    for (final p in products) {
      await _remote.upsertProduct(p.toMap(), p.id);
    }
  }

  @override
  Future<void> saveBorrowers(List<Borrower> borrowers) async {
    for (final b in borrowers) {
      await _remote.upsertBorrower(b.toMap(), b.id.toString());
    }
  }

  @override
  Future<void> saveProviders(List<DairyProvider> providers) async {
    for (final p in providers) {
      await _remote.upsertProvider(p.toMap(), p.id.toString());
    }
  }

  @override
  Future<void> saveTransactions(List<Transaction> transactions) async {
    for (final t in transactions) {
      await _remote.upsertTransaction(t.toMap(), t.id);
    }
  }

  @override
  Future<void> savePayments(List<Payment> payments) async {
    for (final p in payments) {
      await _remote.upsertPayment(p.toMap(), p.id);
    }
  }

  @override
  Future<void> saveLanguage(String language) async {
    // no-op for now
  }
}
