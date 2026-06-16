import 'package:connectivity_plus/connectivity_plus.dart';
import '../models/app_models.dart';
import 'local_data_source.dart';
import 'remote_data_source.dart';

class Repository {
  final LocalDataSource local;
  final RemoteDataSource remote;
  final Connectivity _connectivity = Connectivity();

  bool _isOnline = true;
  final List<Future<void> Function()> _offlineQueue = [];

  Repository({required this.local, required this.remote}) {
    _monitorConnectivity();
  }

  void _monitorConnectivity() {
    _connectivity.onConnectivityChanged.listen((result) {
      final wasOffline = !_isOnline;
      _isOnline = result != ConnectivityResult.none;
      if (wasOffline && _isOnline) {
        // Transitioned to online; flush queue
        _flushOfflineQueue();
      }
    });
  }

  Future<void> _flushOfflineQueue() async {
    if (_offlineQueue.isEmpty) return;
    final queue = List<Future<void> Function()>.from(_offlineQueue);
    _offlineQueue.clear();
    for (final fn in queue) {
      try {
        await fn();
      } catch (e) {
        // re-queue on failure
        _offlineQueue.add(fn);
      }
    }
  }

  Future<void> _syncToRemoteIfOnline(Future<void> Function() syncFn) async {
    if (_isOnline && remote.isEnabled) {
      try {
        await syncFn();
      } catch (e) {
        // queue for later
        _offlineQueue.add(syncFn);
      }
    } else {
      _offlineQueue.add(syncFn);
    }
  }

  // ─── Products ─────────────────────────────────────────────
  Future<List<Product>> getProducts() => local.getProducts();

  Future<void> saveProducts(List<Product> products) async {
    await local.saveProducts(products);
    await _syncToRemoteIfOnline(() => remote.saveProducts(products));
  }

  // ─── Borrowers ────────────────────────────────────────────
  Future<List<Borrower>> getBorrowers() => local.getBorrowers();

  Future<void> saveBorrowers(List<Borrower> borrowers) async {
    await local.saveBorrowers(borrowers);
    await _syncToRemoteIfOnline(() => remote.saveBorrowers(borrowers));
  }

  // ─── Providers ────────────────────────────────────────────
  Future<List<DairyProvider>> getProviders() => local.getProviders();

  Future<void> saveProviders(List<DairyProvider> providers) async {
    await local.saveProviders(providers);
    await _syncToRemoteIfOnline(() => remote.saveProviders(providers));
  }

  // ─── Transactions ────────────────────────────────────────
  Future<List<Transaction>> getTransactions() => local.getTransactions();

  Future<void> saveTransactions(List<Transaction> transactions) async {
    await local.saveTransactions(transactions);
    await _syncToRemoteIfOnline(() => remote.saveTransactions(transactions));
  }

  // ─── Payments ────────────────────────────────────────────
  Future<List<Payment>> getPayments() => local.getPayments();

  Future<void> savePayments(List<Payment> payments) async {
    await local.savePayments(payments);
    await _syncToRemoteIfOnline(() => remote.savePayments(payments));
  }

  // ─── Language ────────────────────────────────────────────
  Future<String> getLanguage() => local.getLanguage();

  Future<void> saveLanguage(String language) async {
    await local.saveLanguage(language);
  }

  bool get isOnline => _isOnline;
  int get pendingSyncCount => _offlineQueue.length;
}
