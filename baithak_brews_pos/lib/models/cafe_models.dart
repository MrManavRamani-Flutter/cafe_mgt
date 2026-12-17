class MenuItemModel {
  final String id;
  final String name;
  final String category;
  final double makingCost;
  final double sellingPrice;
  final bool isJainAvailable;
  final bool isAvailable;
  final String? imageAsset;

  const MenuItemModel({
    required this.id,
    required this.name,
    required this.category,
    required this.makingCost,
    required this.sellingPrice,
    this.isJainAvailable = false,
    this.isAvailable = true,
    this.imageAsset,
  });

  double get profit => sellingPrice - makingCost;

  MenuItemModel copyWith({
    String? name,
    String? category,
    double? makingCost,
    double? sellingPrice,
    bool? isJainAvailable,
    bool? isAvailable,
    String? imageAsset,
  }) =>
      MenuItemModel(
        id: id,
        name: name ?? this.name,
        category: category ?? this.category,
        makingCost: makingCost ?? this.makingCost,
        sellingPrice: sellingPrice ?? this.sellingPrice,
        isJainAvailable: isJainAvailable ?? this.isJainAvailable,
        isAvailable: isAvailable ?? this.isAvailable,
        imageAsset: imageAsset ?? this.imageAsset,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'category': category,
        'makingCost': makingCost,
        'sellingPrice': sellingPrice,
        'isJainAvailable': isJainAvailable,
        'isAvailable': isAvailable,
        'imageAsset': imageAsset,
      };

  factory MenuItemModel.fromJson(Map<String, dynamic> json) => MenuItemModel(
        id: json['id'] as String,
        name: json['name'] as String,
        category: json['category'] as String,
        makingCost: (json['makingCost'] as num).toDouble(),
        sellingPrice: (json['sellingPrice'] as num).toDouble(),
        isJainAvailable: (json['isJainAvailable'] as bool?) ?? false,
        isAvailable: (json['isAvailable'] as bool?) ?? true,
        imageAsset: json['imageAsset'] as String?,
      );
}

class OrderItem {
  final MenuItemModel menuItem;
  int quantity;
  String note;

  OrderItem({
    required this.menuItem,
    this.quantity = 1,
    this.note = '',
  });

  double get totalSelling => menuItem.sellingPrice * quantity;
  double get totalMakingCost => menuItem.makingCost * quantity;

  Map<String, dynamic> toJson() => {
        'menuItem': menuItem.toJson(),
        'quantity': quantity,
        'note': note,
      };

  factory OrderItem.fromJson(Map<String, dynamic> json) => OrderItem(
        menuItem:
            MenuItemModel.fromJson(json['menuItem'] as Map<String, dynamic>),
        quantity: json['quantity'] as int,
        note: (json['note'] as String?) ?? '',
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
  final double subtotal;
  final double discount;
  final double gstAmount;
  final double totalAmount;
  final double totalMakingCost;
  final String paymentMode;
  final double cashAmount;
  final double upiAmount;
  final DateTime timestamp;

  CompletedBill({
    required this.id,
    required this.tableName,
    required this.customerCount,
    required this.items,
    required this.subtotal,
    this.discount = 0,
    this.gstAmount = 0,
    required this.totalAmount,
    required this.totalMakingCost,
    required this.paymentMode,
    this.cashAmount = 0,
    this.upiAmount = 0,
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
        'subtotal': subtotal,
        'discount': discount,
        'gstAmount': gstAmount,
        'totalAmount': totalAmount,
        'totalMakingCost': totalMakingCost,
        'paymentMode': paymentMode,
        'cashAmount': cashAmount,
        'upiAmount': upiAmount,
        'timestamp': timestamp.toIso8601String(),
      };

  factory CompletedBill.fromJson(Map<String, dynamic> json) => CompletedBill(
        id: json['id'] as String,
        tableName: json['tableName'] as String,
        customerCount: (json['customerCount'] as int?) ?? 1,
        items: (json['items'] as List<dynamic>)
            .map((e) => OrderItem.fromJson(e as Map<String, dynamic>))
            .toList(),
        subtotal: (json['subtotal'] as num?)?.toDouble() ??
            (json['totalAmount'] as num).toDouble(),
        discount: (json['discount'] as num?)?.toDouble() ?? 0,
        gstAmount: (json['gstAmount'] as num?)?.toDouble() ?? 0,
        totalAmount: (json['totalAmount'] as num).toDouble(),
        totalMakingCost: (json['totalMakingCost'] as num).toDouble(),
        paymentMode: (json['paymentMode'] as String?) ?? 'Cash',
        cashAmount: (json['cashAmount'] as num?)?.toDouble() ?? 0,
        upiAmount: (json['upiAmount'] as num?)?.toDouble() ?? 0,
        timestamp: DateTime.parse(json['timestamp'] as String),
      );
}

class InventoryItem {
  final String id;
  final String name;
  final String unit;
  double currentStock;
  double minAlertLevel;

  InventoryItem({
    required this.id,
    required this.name,
    required this.unit,
    required this.currentStock,
    required this.minAlertLevel,
  });

  bool get isLowStock => currentStock <= minAlertLevel;

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'unit': unit,
        'currentStock': currentStock,
        'minAlertLevel': minAlertLevel,
      };

  factory InventoryItem.fromJson(Map<String, dynamic> json) => InventoryItem(
        id: json['id'] as String,
        name: json['name'] as String,
        unit: json['unit'] as String,
        currentStock: (json['currentStock'] as num).toDouble(),
        minAlertLevel: (json['minAlertLevel'] as num).toDouble(),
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

class CashCountSnapshot {
  final String id;
  final String label;
  final Map<int, int> counts;
  final int totalAmount;
  final DateTime timestamp;

  CashCountSnapshot({
    required this.id,
    required this.label,
    required this.counts,
    required this.totalAmount,
    required this.timestamp,
  });

  int get totalNotesAndCoins =>
      counts.values.fold(0, (sum, qty) => sum + qty);

  Map<String, dynamic> toJson() => {
        'id': id,
        'label': label,
        'counts': counts.map((k, v) => MapEntry(k.toString(), v)),
        'totalAmount': totalAmount,
        'timestamp': timestamp.toIso8601String(),
      };

  factory CashCountSnapshot.fromJson(Map<String, dynamic> json) {
    final rawCounts = json['counts'] as Map<String, dynamic>? ?? {};
    final parsedCounts = <int, int>{};
    for (final entry in rawCounts.entries) {
      final denom = int.tryParse(entry.key);
      if (denom != null) {
        parsedCounts[denom] = (entry.value as num).toInt();
      }
    }
    return CashCountSnapshot(
      id: json['id'] as String,
      label: (json['label'] as String?) ?? 'Cash Count',
      counts: parsedCounts,
      totalAmount: (json['totalAmount'] as num).toInt(),
      timestamp: DateTime.parse(json['timestamp'] as String),
    );
  }
}

