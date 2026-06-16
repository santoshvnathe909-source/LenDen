import 'package:flutter/foundation.dart';
import 'app_models.dart';
import '../services/repository.dart';

class AppState extends ChangeNotifier {
  final Repository repository;
  
  String language = 'en'; // en, hi, mr

  List<Product> products = [];
  List<Borrower> borrowers = [];
  List<DairyProvider> providers = [];
  List<Transaction> transactions = [];
  List<Payment> payments = [];

  AppState({required this.repository}) {
    _loadData();
  }

  // ── Derived ──────────────────────────────────────────────────────────────────
  double get totalOutstanding =>
      borrowers.fold(0, (s, b) => s + b.balance);

  double get todaySales {
    final today = DateTime.now().toIso8601String().substring(0, 10);
    return transactions
        .where((t) => t.type == 'borrower' && t.date == today)
        .fold(0.0, (s, t) => s + t.totalAmount);
  }

  // ── Language ─────────────────────────────────────────────────────────────────
  void setLanguage(String lang) {
    language = lang;
    notifyListeners();
    _save();
  }

  // ── Products ─────────────────────────────────────────────────────────────────
  void addProduct(Product p) {
    products.add(p);
    notifyListeners();
    _save();
  }

  void updateProduct(Product p) {
    final i = products.indexWhere((x) => x.id == p.id);
    if (i >= 0) products[i] = p;
    notifyListeners();
    _save();
  }

  void deleteProduct(String id) {
    products.removeWhere((p) => p.id == id);
    notifyListeners();
    _save();
  }

  // ── Borrowers ─────────────────────────────────────────────────────────────────
  Future<void> addBorrower(Borrower b) async {
    borrowers.add(b);
    notifyListeners();
    await _save();
  }

  Future<void> deleteBorrower(int id) async {
    borrowers.removeWhere((b) => b.id == id);
    transactions.removeWhere((t) => t.type == 'borrower' && t.personId == id);
    payments.removeWhere((p) => p.borrowerId == id);
    notifyListeners();
    await _save();
  }

  Future<void> deleteTransaction(String id) async {
    final txIndex = transactions.indexWhere((t) => t.id == id);
    if (txIndex < 0) return;
    final tx = transactions[txIndex];
    if (tx.type == 'borrower') {
      final borrowerIndex = borrowers.indexWhere((b) => b.id == tx.personId);
      if (borrowerIndex >= 0) {
        borrowers[borrowerIndex].balance =
            (borrowers[borrowerIndex].balance - tx.totalAmount)
                .clamp(0, double.infinity);
      }
    } else if (tx.type == 'provider') {
      for (final item in tx.products) {
        final productIndex = products.indexWhere((p) => p.id == item.id);
        if (productIndex >= 0) {
          products[productIndex].stock =
              (products[productIndex].stock - item.qty)
                  .clamp(0, double.infinity);
        }
      }
    }
    transactions.removeAt(txIndex);
    notifyListeners();
    await _save();
  }

  int get nextBorrowerId =>
      borrowers.isEmpty ? 1 : borrowers.map((b) => b.id).reduce((a, b) => a > b ? a : b) + 1;

  // ── Providers ─────────────────────────────────────────────────────────────────
  Future<void> addProvider(DairyProvider p) async {
    providers.add(p);
    notifyListeners();
    await _save();
  }

  int get nextProviderId =>
      providers.isEmpty ? 1 : providers.map((p) => p.id).reduce((a, b) => a > b ? a : b) + 1;

  // ── Transactions ─────────────────────────────────────────────────────────────
  Future<void> addTransaction(Transaction tx) async {
    transactions.add(tx);
    // update balance
    if (tx.type == 'borrower') {
      final i = borrowers.indexWhere((b) => b.id == tx.personId);
      if (i >= 0) borrowers[i].balance += tx.totalAmount;
    }
    // update stock
    for (final item in tx.products) {
      final pi = products.indexWhere((p) => p.id == item.id);
      if (pi >= 0) {
        if (tx.type == 'provider') {
          products[pi].stock += item.qty;
        } else {
          products[pi].stock =
              (products[pi].stock - item.qty).clamp(0, double.infinity);
        }
      }
    }
    notifyListeners();
    await _save();
  }

  // ── Payments ─────────────────────────────────────────────────────────────────
  Future<void> addPayment(Payment p) async {
    payments.add(p);
    final i = borrowers.indexWhere((b) => b.id == p.borrowerId);
    if (i >= 0) {
      borrowers[i].balance =
          (borrowers[i].balance - p.amount).clamp(0, double.infinity);
    }
    notifyListeners();
    await _save();
  }

  // ── Persistence ──────────────────────────────────────────────────────────────
  Future<void> _loadData() async {
    language = await repository.getLanguage();

    products = await repository.getProducts();
    borrowers = await repository.getBorrowers();
    providers = await repository.getProviders();
    transactions = await repository.getTransactions();
    payments = await repository.getPayments();

    if (products.isEmpty) {
      _initDefaultData();
      await _save();
    }
    
    notifyListeners();
  }

  void _initDefaultData() {
    products = [
      Product(id: 'p1', name: 'Buffalo Milk', unit: 'Liter', price: 75, stock: 120),
      Product(id: 'p2', name: 'Cow Milk', unit: 'Liter', price: 60, stock: 80),
      Product(id: 'p3', name: 'Paneer', unit: 'Kg', price: 350, stock: 15),
      Product(id: 'p4', name: 'Curd', unit: 'Kg', price: 80, stock: 30),
      Product(id: 'p5', name: 'Buttermilk', unit: 'Liter', price: 30, stock: 25),
      Product(id: 'p6', name: 'Cheese', unit: 'Kg', price: 420, stock: 8),
    ];
    borrowers = [
      Borrower(id: 1, name: 'Ramesh Patil', phone: '9876543210', address: '12, Laxmi Nagar', dateAdded: '2026-01-15', status: 'Active', balance: 5500),
      Borrower(id: 2, name: 'Sunita Sharma', phone: '9123456789', address: '45, Gandhi Road', dateAdded: '2026-02-01', status: 'Active', balance: 2200),
      Borrower(id: 3, name: 'Ajay Kumar', phone: '9988776655', address: '7, Shivaji Peth', dateAdded: '2026-03-10', status: 'Active', balance: 0),
    ];
    providers = [
      DairyProvider(id: 1, name: 'Manoj Dairy Farm', phone: '9000011111', address: 'Village Kharwadi', dateAdded: '2025-11-01'),
      DairyProvider(id: 2, name: 'Sahyadri Milk Co.', phone: '9000022222', address: 'Pune Highway', dateAdded: '2025-12-15'),
    ];
  }

  Future<void> _save() async {
    await repository.saveProducts(products);
    await repository.saveBorrowers(borrowers);
    await repository.saveProviders(providers);
    await repository.saveTransactions(transactions);
    await repository.savePayments(payments);
    await repository.saveLanguage(language);
  }
}
