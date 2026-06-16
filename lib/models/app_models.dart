
// ─── Product ──────────────────────────────────────────────────────────────────
class Product {
  String id;
  String name;
  String unit; // Liter, Kg, Piece
  double price;
  double stock;

  Product({
    required this.id,
    required this.name,
    required this.unit,
    required this.price,
    required this.stock,
  });

  Map<String, dynamic> toMap() =>
      {'id': id, 'name': name, 'unit': unit, 'price': price, 'stock': stock};

  factory Product.fromMap(Map<String, dynamic> m) => Product(
        id: m['id'],
        name: m['name'],
        unit: m['unit'],
        price: (m['price'] as num).toDouble(),
        stock: (m['stock'] as num).toDouble(),
      );
}

// ─── Borrower ─────────────────────────────────────────────────────────────────
class Borrower {
  int id;
  String name;
  String phone;
  String address;
  String dateAdded;
  String status; // Active / Inactive
  double balance;

  Borrower({
    required this.id,
    required this.name,
    required this.phone,
    required this.address,
    required this.dateAdded,
    required this.status,
    required this.balance,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'phone': phone,
        'address': address,
        'dateAdded': dateAdded,
        'status': status,
        'balance': balance,
      };

  factory Borrower.fromMap(Map<String, dynamic> m) => Borrower(
        id: m['id'],
        name: m['name'],
        phone: m['phone'],
        address: m['address'],
        dateAdded: m['dateAdded'],
        status: m['status'],
        balance: (m['balance'] as num).toDouble(),
      );
}

// ─── Provider ─────────────────────────────────────────────────────────────────
class DairyProvider {
  int id;
  String name;
  String phone;
  String address;
  String dateAdded;

  DairyProvider({
    required this.id,
    required this.name,
    required this.phone,
    required this.address,
    required this.dateAdded,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'phone': phone,
        'address': address,
        'dateAdded': dateAdded,
      };

  factory DairyProvider.fromMap(Map<String, dynamic> m) => DairyProvider(
        id: m['id'],
        name: m['name'],
        phone: m['phone'],
        address: m['address'],
        dateAdded: m['dateAdded'],
      );
}

// ─── Transaction Line Item ────────────────────────────────────────────────────
class TxProduct {
  String id;
  String name;
  String unit;
  double qty;
  double price;
  double total;

  TxProduct({
    required this.id,
    required this.name,
    required this.unit,
    required this.qty,
    required this.price,
    required this.total,
  });

  Map<String, dynamic> toMap() =>
      {'id': id, 'name': name, 'unit': unit, 'qty': qty, 'price': price, 'total': total};

  factory TxProduct.fromMap(Map<String, dynamic> m) => TxProduct(
        id: m['id'],
        name: m['name'],
        unit: m['unit'],
        qty: (m['qty'] as num).toDouble(),
        price: (m['price'] as num).toDouble(),
        total: (m['total'] as num).toDouble(),
      );
}

// ─── Transaction ──────────────────────────────────────────────────────────────
class Transaction {
  String id;
  String type; // borrower / provider
  int personId;
  List<TxProduct> products;
  double totalAmount;
  String date;

  Transaction({
    required this.id,
    required this.type,
    required this.personId,
    required this.products,
    required this.totalAmount,
    required this.date,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'type': type,
        'personId': personId,
        'products': products.map((p) => p.toMap()).toList(),
        'totalAmount': totalAmount,
        'date': date,
      };

  factory Transaction.fromMap(Map<String, dynamic> m) => Transaction(
        id: m['id'],
        type: m['type'],
        personId: m['personId'],
        products: (m['products'] as List)
            .map((p) => TxProduct.fromMap(p as Map<String, dynamic>))
            .toList(),
        totalAmount: (m['totalAmount'] as num).toDouble(),
        date: m['date'],
      );
}

// ─── Payment ──────────────────────────────────────────────────────────────────
class Payment {
  String id;
  int borrowerId;
  double amount;
  String method; // Cash, UPI, Bank Transfer
  String date;

  Payment({
    required this.id,
    required this.borrowerId,
    required this.amount,
    required this.method,
    required this.date,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'borrowerId': borrowerId,
        'amount': amount,
        'method': method,
        'date': date,
      };

  factory Payment.fromMap(Map<String, dynamic> m) => Payment(
        id: m['id'],
        borrowerId: m['borrowerId'],
        amount: (m['amount'] as num).toDouble(),
        method: m['method'],
        date: m['date'],
      );
}
