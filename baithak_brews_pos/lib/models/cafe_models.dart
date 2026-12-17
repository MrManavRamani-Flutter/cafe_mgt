class MenuItemModel {
  final String id;
  final String name;
  final String category;
  final double makingCost;
  final double sellingPrice;
  final bool isJainAvailable;

  const MenuItemModel({
    required this.id,
    required this.name,
    required this.category,
    required this.makingCost,
    required this.sellingPrice,
    this.isJainAvailable = false,
  });

  double get profit => sellingPrice - makingCost;

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'category': category,
        'makingCost': makingCost,
        'sellingPrice': sellingPrice,
        'isJainAvailable': isJainAvailable,
      };

  factory MenuItemModel.fromJson(Map<String, dynamic> json) => MenuItemModel(
        id: json['id'] as String,
        name: json['name'] as String,
        category: json['category'] as String,
        makingCost: (json['makingCost'] as num).toDouble(),
        sellingPrice: (json['sellingPrice'] as num).toDouble(),
        isJainAvailable: (json['isJainAvailable'] as bool?) ?? false,
      );
}

class OrderItem {
  final MenuItemModel menuItem;
  int quantity;

  OrderItem({required this.menuItem, this.quantity = 1});

  double get totalSelling => menuItem.sellingPrice * quantity;
  double get totalMakingCost => menuItem.makingCost * quantity;

  Map<String, dynamic> toJson() => {
        'menuItem': menuItem.toJson(),
        'quantity': quantity,
      };

  factory OrderItem.fromJson(Map<String, dynamic> json) => OrderItem(
        menuItem:
            MenuItemModel.fromJson(json['menuItem'] as Map<String, dynamic>),
        quantity: json['quantity'] as int,
      );
}

class CafeTable {
  final String id;
  final String name;
  int customerCount;
  List<OrderItem> items;

  CafeTable({
    required this.id,
    required this.name,
    this.customerCount = 2,
    List<OrderItem>? items,
  }) : items = items ?? [];

  bool get isOccupied => items.isNotEmpty;
  double get currentTotal =>
      items.fold(0, (sum, item) => sum + item.totalSelling);
  int get totalItemsCount =>
      items.fold(0, (sum, item) => sum + item.quantity);

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'customerCount': customerCount,
        'items': items.map((e) => e.toJson()).toList(),
      };

  factory CafeTable.fromJson(Map<String, dynamic> json) => CafeTable(
        id: json['id'] as String,
        name: json['name'] as String,
        customerCount: (json['customerCount'] as int?) ?? 2,
        items: (json['items'] as List<dynamic>? ?? [])
            .map((e) => OrderItem.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}

class CompletedBill {
  final String id;
  final String tableName;
  final int customerCount;
  final List<OrderItem> items;
  final double totalAmount;
  final double totalMakingCost;
  final String paymentMode;
  final DateTime timestamp;

  CompletedBill({
    required this.id,
    required this.tableName,
    required this.customerCount,
    required this.items,
    required this.totalAmount,
    required this.totalMakingCost,
    required this.paymentMode,
    required this.timestamp,
  });

  double get grossProfit => totalAmount - totalMakingCost;
  int get totalProductsCount =>
      items.fold(0, (sum, item) => sum + item.quantity);

  Map<String, dynamic> toJson() => {
        'id': id,
        'tableName': tableName,
        'customerCount': customerCount,
        'items': items.map((e) => e.toJson()).toList(),
        'totalAmount': totalAmount,
        'totalMakingCost': totalMakingCost,
        'paymentMode': paymentMode,
        'timestamp': timestamp.toIso8601String(),
      };

  factory CompletedBill.fromJson(Map<String, dynamic> json) => CompletedBill(
        id: json['id'] as String,
        tableName: json['tableName'] as String,
        customerCount: (json['customerCount'] as int?) ?? 1,
        items: (json['items'] as List<dynamic>)
            .map((e) => OrderItem.fromJson(e as Map<String, dynamic>))
            .toList(),
        totalAmount: (json['totalAmount'] as num).toDouble(),
        totalMakingCost: (json['totalMakingCost'] as num).toDouble(),
        paymentMode: (json['paymentMode'] as String?) ?? 'Cash',
        timestamp: DateTime.parse(json['timestamp'] as String),
      );
}

class ExpenseItem {
  final String id;
  final String title;
  final String category;
  final double amount;
  final DateTime timestamp;

  ExpenseItem({
    required this.id,
    required this.title,
    required this.category,
    required this.amount,
    required this.timestamp,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'category': category,
        'amount': amount,
        'timestamp': timestamp.toIso8601String(),
      };

  factory ExpenseItem.fromJson(Map<String, dynamic> json) => ExpenseItem(
        id: json['id'] as String,
        title: json['title'] as String,
        category: json['category'] as String,
        amount: (json['amount'] as num).toDouble(),
        timestamp: DateTime.parse(json['timestamp'] as String),
      );
}

