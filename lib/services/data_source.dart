import '../models/app_models.dart';

abstract class DataSource {
  Future<List<Product>> getProducts();
  Future<List<Borrower>> getBorrowers();
  Future<List<DairyProvider>> getProviders();
  Future<List<Transaction>> getTransactions();
  Future<List<Payment>> getPayments();
  Future<String> getLanguage();

  Future<void> saveProducts(List<Product> products);
  Future<void> saveBorrowers(List<Borrower> borrowers);
  Future<void> saveProviders(List<DairyProvider> providers);
  Future<void> saveTransactions(List<Transaction> transactions);
  Future<void> savePayments(List<Payment> payments);
  Future<void> saveLanguage(String language);
}
