import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../data/menu_catalog.dart';
import '../models/cafe_models.dart';

class ProductSalesStat {
  final String name;
  int quantity;
  double revenue;
  double makingCost;

  ProductSalesStat({
    required this.name,
    this.quantity = 0,
    this.revenue = 0,
    this.makingCost = 0,
  });

  double get profit => revenue - makingCost;
}

class CafeStore extends ChangeNotifier {
  static const _tablesKey = 'baithak_tables_v1';
  static const _billsKey = 'baithak_bills_v1';
  static const _expensesKey = 'baithak_expenses_v1';
  static const _menuKey = 'baithak_menu_v1';
  static const _inventoryKey = 'baithak_inventory_v1';
  static const _pinKey = 'baithak_owner_pin_v1';
  static const _cashSnapKey = 'baithak_cash_snapshots_v1';
  static const _billSeqKey = 'baithak_bill_seq_v1';
  static const _gujaratiKey = 'baithak_is_gujarati_v1';

  List<CafeTable> tables = [
    CafeTable(id: 't1', name: 'Table 1'),
    CafeTable(id: 't2', name: 'Table 2'),
    CafeTable(id: 't3', name: 'Table 3'),
    CafeTable(id: 't4', name: 'Table 4'),
    CafeTable(id: 't5', name: 'Table 5'),
    CafeTable(id: 't6', name: 'Table 6'),
    CafeTable(id: 't7', name: 'Table 7'),
    CafeTable(id: 't8', name: 'Outdoor Bench'),
    CafeTable(id: 't9', name: 'Takeaway'),
  ];

  List<MenuItemModel> menuItems = List.of(defaultMenuCatalog);
  List<CompletedBill> completedBills = [];
  List<ExpenseItem> expenses = [];
  List<CashCountSnapshot> cashSnapshots = [];
  int billSequence = 1;
  List<InventoryItem> inventoryItems = [
    InventoryItem(id: 'inv1', name: 'Amul Gold Milk', unit: 'L', currentStock: 12, minAlertLevel: 5),
    InventoryItem(id: 'inv2', name: 'Mozzarella Cheese', unit: 'kg', currentStock: 3, minAlertLevel: 1),
    InventoryItem(id: 'inv3', name: 'Earthen Kulhad', unit: 'pcs', currentStock: 150, minAlertLevel: 40),
    InventoryItem(id: 'inv4', name: 'Sweet Maska Buns', unit: 'pcs', currentStock: 30, minAlertLevel: 10),
    InventoryItem(id: 'inv5', name: 'Jeera/Methi Khakhra', unit: 'packs', currentStock: 20, minAlertLevel: 6),
    InventoryItem(id: 'inv6', name: 'Assam CTC Tea', unit: 'kg', currentStock: 2.5, minAlertLevel: 0.5),
    InventoryItem(id: 'inv7', name: 'Coffee Powder', unit: 'kg', currentStock: 1.5, minAlertLevel: 0.4),
    InventoryItem(id: 'inv8', name: 'Vanilla Ice Cream', unit: 'L', currentStock: 4, minAlertLevel: 1),
  ];

  String ownerPin = '1234';
  bool isOwnerUnlocked = false;
  bool isGujarati = false;
  String selectedTableId = 't1';
  bool isLoaded = false;

  CafeTable get selectedTable =>
      tables.firstWhere((t) => t.id == selectedTableId, orElse: () => tables[0]);

  int get lowStockCount => inventoryItems.where((i) => i.isLowStock).length;

  Future<void> loadData() async {
    final prefs = await SharedPreferences.getInstance();

    final tablesJson = prefs.getString(_tablesKey);
    if (tablesJson != null) {
      final list = jsonDecode(tablesJson) as List<dynamic>;
      tables = list
          .map((e) => CafeTable.fromJson(e as Map<String, dynamic>))
          .toList();
    }

    final menuJson = prefs.getString(_menuKey);
    if (menuJson != null) {
      final list = jsonDecode(menuJson) as List<dynamic>;
      menuItems = list
          .map((e) => MenuItemModel.fromJson(e as Map<String, dynamic>))
          .toList();
      // Ensure newly added default items & imageAsset paths appear for existing installs
      final defMap = {for (final d in defaultMenuCatalog) d.id: d};
      for (int i = 0; i < menuItems.length; i++) {
        final def = defMap[menuItems[i].id];
        if (menuItems[i].imageAsset == null && def?.imageAsset != null) {
          menuItems[i] = menuItems[i].copyWith(imageAsset: def!.imageAsset);
        }
      }
      final existingIds = menuItems.map((m) => m.id).toSet();
      for (final def in defaultMenuCatalog) {
        if (!existingIds.contains(def.id)) {
          menuItems.add(def);
        }
      }
    }

    final billsJson = prefs.getString(_billsKey);
    if (billsJson != null) {
      final list = jsonDecode(billsJson) as List<dynamic>;
      completedBills = list
          .map((e) => CompletedBill.fromJson(e as Map<String, dynamic>))
          .toList();
    }

    final expensesJson = prefs.getString(_expensesKey);
    if (expensesJson != null) {
      final list = jsonDecode(expensesJson) as List<dynamic>;
      expenses = list
          .map((e) => ExpenseItem.fromJson(e as Map<String, dynamic>))
          .toList();
    }

    final invJson = prefs.getString(_inventoryKey);
    if (invJson != null) {
      final list = jsonDecode(invJson) as List<dynamic>;
      inventoryItems = list
          .map((e) => InventoryItem.fromJson(e as Map<String, dynamic>))
          .toList();
    }

    final cashJson = prefs.getString(_cashSnapKey);
    if (cashJson != null) {
      final list = jsonDecode(cashJson) as List<dynamic>;
      cashSnapshots = list
          .map((e) => CashCountSnapshot.fromJson(e as Map<String, dynamic>))
          .toList();
    }

    billSequence = prefs.getInt(_billSeqKey) ?? (completedBills.length + 1);
    ownerPin = prefs.getString(_pinKey) ?? '1234';
    isGujarati = prefs.getBool(_gujaratiKey) ?? false;
    isLoaded = true;
    notifyListeners();
  }

  Future<void> _saveAll() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _tablesKey,
      jsonEncode(tables.map((t) => t.toJson()).toList()),
    );
    await prefs.setString(
      _menuKey,
      jsonEncode(menuItems.map((m) => m.toJson()).toList()),
    );
    await prefs.setString(
      _billsKey,
      jsonEncode(completedBills.map((b) => b.toJson()).toList()),
    );
    await prefs.setString(
      _expensesKey,
      jsonEncode(expenses.map((e) => e.toJson()).toList()),
    );
    await prefs.setString(
      _inventoryKey,
      jsonEncode(inventoryItems.map((i) => i.toJson()).toList()),
    );
    await prefs.setString(
      _cashSnapKey,
      jsonEncode(cashSnapshots.map((c) => c.toJson()).toList()),
    );
    await prefs.setInt(_billSeqKey, billSequence);
    await prefs.setString(_pinKey, ownerPin);
    await prefs.setBool(_gujaratiKey, isGujarati);
  }

  void toggleGujarati() {
    isGujarati = !isGujarati;
    _saveAll();
    notifyListeners();
  }

  bool verifyOwnerPin(String pin) {
    if (pin == ownerPin) {
      isOwnerUnlocked = true;
      notifyListeners();
      return true;
    }
    return false;
  }

  void lockOwnerMode() {
    isOwnerUnlocked = false;
    notifyListeners();
  }

  void changeOwnerPin(String newPin) {
    if (newPin.length == 4) {
      ownerPin = newPin;
      _saveAll();
      notifyListeners();
    }
  }

  void selectTable(String tableId) {
    selectedTableId = tableId;
    notifyListeners();
  }

  void updateCustomerCount(String tableId, int delta) {
    final table = tables.firstWhere((t) => t.id == tableId);
    final next = table.customerCount + delta;
    if (next >= 1 && next <= 20) {
      table.customerCount = next;
      _saveAll();
      notifyListeners();
    }
  }

  void addItemToTable(String tableId, MenuItemModel item) {
    if (!item.isAvailable) return;
    final table = tables.firstWhere((t) => t.id == tableId);
    final existingIdx =
        table.items.indexWhere((i) => i.menuItem.id == item.id);
    if (existingIdx >= 0) {
      table.items[existingIdx].quantity += 1;
    } else {
      table.items.add(OrderItem(menuItem: item, quantity: 1));
    }
    _saveAll();
    notifyListeners();
  }

  void updateItemQuantity(String tableId, String menuItemId, int delta) {
    final table = tables.firstWhere((t) => t.id == tableId);
    final idx = table.items.indexWhere((i) => i.menuItem.id == menuItemId);
    if (idx < 0) return;

    table.items[idx].quantity += delta;
    if (table.items[idx].quantity <= 0) {
      table.items.removeAt(idx);
    }
    _saveAll();
    notifyListeners();
  }

  void updateItemNote(String tableId, String menuItemId, String note) {
    final table = tables.firstWhere((t) => t.id == tableId);
    final idx = table.items.indexWhere((i) => i.menuItem.id == menuItemId);
    if (idx < 0) return;
    table.items[idx].note = note.trim();
    _saveAll();
    notifyListeners();
  }

  void clearTable(String tableId) {
    final table = tables.firstWhere((t) => t.id == tableId);
    table.items.clear();
    table.customerCount = 2;
    _saveAll();
    notifyListeners();
  }

  void transferTable(String fromTableId, String toTableId) {
    if (fromTableId == toTableId) return;
    final fromTable = tables.firstWhere((t) => t.id == fromTableId);
    final toTable = tables.firstWhere((t) => t.id == toTableId);
    if (fromTable.items.isEmpty) return;

    for (final item in fromTable.items) {
      final idx =
          toTable.items.indexWhere((i) => i.menuItem.id == item.menuItem.id);
      if (idx >= 0) {
        toTable.items[idx].quantity += item.quantity;
      } else {
        toTable.items
            .add(OrderItem(menuItem: item.menuItem, quantity: item.quantity));
      }
    }
    toTable.customerCount = fromTable.customerCount;
    fromTable.items.clear();
    fromTable.customerCount = 2;
    selectedTableId = toTableId;
    _saveAll();
    notifyListeners();
  }

  void _adjustInventoryForBill(List<OrderItem> items, {required bool deductMode}) {
    final sign = deductMode ? -1.0 : 1.0;
    void changeStock(String invId, double qty) {
      final idx = inventoryItems.indexWhere((i) => i.id == invId);
      if (idx >= 0) {
        final next = inventoryItems[idx].currentStock + (sign * qty);
        inventoryItems[idx].currentStock = next < 0 ? 0 : next;
      }
    }

    for (final orderItem in items) {
      final id = orderItem.menuItem.id;
      final q = orderItem.quantity.toDouble();
      // Chai
      if (id == 'm1' || id == 'm2') {
        changeStock('inv1', 0.09 * q); // 90ml Milk
        changeStock('inv3', 1 * q); // 1 Kulhad
        changeStock('inv6', 0.008 * q); // 8g Tea
      } else if (id == 'm3' || id == 'm4') {
        // Bun Maska
        changeStock('inv4', 1 * q); // 1 Bun
        if (id == 'm4') changeStock('inv2', 0.02 * q); // 20g Cheese
      } else if (id == 'm5' || id == 'm6' || id == 'm8' || id == 'm9' || id == 'm10') {
        // Milk Coffees
        changeStock('inv1', 0.18 * q); // 180ml Milk
        changeStock('inv7', 0.01 * q); // 10g Coffee
        if (id == 'm8' || id == 'm9' || id == 'm10') {
          changeStock('inv8', 0.05 * q); // Ice cream scoop
        }
      } else if (id == 'm11' || id == 'm12' || id == 'm13') {
        // Thick Shakes
        changeStock('inv1', 0.15 * q);
        changeStock('inv8', 0.1 * q);
      } else if (id == 'm16') {
        // Kulhad Pizza
        changeStock('inv3', 1 * q);
        changeStock('inv2', 0.04 * q);
      } else if (id == 'm17') {
        // Khakhra Melt
        changeStock('inv5', 0.2 * q);
        changeStock('inv2', 0.03 * q);
      } else if (id == 'm19' || id == 'm20' || id == 'm21') {
        // Cheese Maggi / Fries / Sandwich
        changeStock('inv2', 0.025 * q);
      } else if (id == 'm22') {
        // Sizzling Brownie
        changeStock('inv8', 0.07 * q);
      } else if (id == 'c1') {
        // Chai + Bun Maska Combo
        changeStock('inv1', 0.09 * q);
        changeStock('inv3', 1 * q);
        changeStock('inv6', 0.008 * q);
        changeStock('inv4', 1 * q);
      } else if (id == 'c2') {
        // Cold Coffee + Khakhra Melt Combo
        changeStock('inv1', 0.18 * q);
        changeStock('inv7', 0.01 * q);
        changeStock('inv8', 0.05 * q);
        changeStock('inv5', 0.2 * q);
        changeStock('inv2', 0.03 * q);
      } else if (id == 'c3') {
        // Friends Baithak Combo (Kulhad Pizza + Fries + 2 Mojitos)
        changeStock('inv3', 1 * q);
        changeStock('inv2', 0.065 * q);
      }
    }
  }

  CompletedBill? settleTableBill(
    String tableId,
    String paymentMode, {
    double discount = 0,
    bool includeGst = false,
    double? splitCashAmount,
  }) {
    final table = tables.firstWhere((t) => t.id == tableId);
    if (table.items.isEmpty) return null;

    final billItems = table.items
        .map((e) => OrderItem(
              menuItem: e.menuItem,
              quantity: e.quantity,
              note: e.note,
            ))
        .toList();

    final subtotal =
        billItems.fold<double>(0, (s, item) => s + item.totalSelling);
    final safeDiscount = discount.clamp(0, subtotal).toDouble();
    final afterDiscount = subtotal - safeDiscount;
    final gst = includeGst ? (afterDiscount * 0.05) : 0.0;
    final finalTotal = afterDiscount + gst;
    final totalMaking =
        billItems.fold<double>(0, (s, item) => s + item.totalMakingCost);

    double cashAmt = 0;
    double upiAmt = 0;
    if (paymentMode == 'Cash') {
      cashAmt = finalTotal;
    } else if (paymentMode == 'UPI') {
      upiAmt = finalTotal;
    } else if (paymentMode == 'Split') {
      cashAmt = (splitCashAmount ?? 0).clamp(0, finalTotal).toDouble();
      upiAmt = finalTotal - cashAmt;
    }

    final seqStr = billSequence.toString().padLeft(3, '0');
    billSequence += 1;

    final bill = CompletedBill(
      id: 'BILL-$seqStr',
      tableName: table.name,
      customerCount: table.customerCount,
      items: billItems,
      subtotal: subtotal,
      discount: safeDiscount,
      gstAmount: gst,
      totalAmount: finalTotal,
      totalMakingCost: totalMaking,
      paymentMode: paymentMode,
      cashAmount: cashAmt,
      upiAmount: upiAmt,
      timestamp: DateTime.now(),
    );

    completedBills.insert(0, bill);
    _adjustInventoryForBill(billItems, deductMode: true);
    table.items.clear();
    table.customerCount = 2;
    _saveAll();
    notifyListeners();
    return bill;
  }

  void voidBill(String billId) {
    final idx = completedBills.indexWhere((b) => b.id == billId);
    if (idx < 0) return;
    final removed = completedBills.removeAt(idx);
    _adjustInventoryForBill(removed.items, deductMode: false);
    _saveAll();
    notifyListeners();
  }

  // Menu Management
  void toggleMenuAvailability(String id) {
    final idx = menuItems.indexWhere((m) => m.id == id);
    if (idx >= 0) {
      menuItems[idx] =
          menuItems[idx].copyWith(isAvailable: !menuItems[idx].isAvailable);
      _saveAll();
      notifyListeners();
    }
  }

  void addOrUpdateMenuItem(MenuItemModel item) {
    final idx = menuItems.indexWhere((m) => m.id == item.id);
    if (idx >= 0) {
      menuItems[idx] = item;
    } else {
      menuItems.add(item);
    }
    _saveAll();
    notifyListeners();
  }

  void deleteMenuItem(String id) {
    menuItems.removeWhere((m) => m.id == id);
    _saveAll();
    notifyListeners();
  }

  // Inventory Management
  void adjustInventory(String id, double delta) {
    final idx = inventoryItems.indexWhere((i) => i.id == id);
    if (idx >= 0) {
      final next = inventoryItems[idx].currentStock + delta;
      inventoryItems[idx].currentStock = next < 0 ? 0 : next;
      _saveAll();
      notifyListeners();
    }
  }

  void addInventoryItem(InventoryItem item) {
    inventoryItems.add(item);
    _saveAll();
    notifyListeners();
  }

  // Expenses
  void addExpense({
    required String title,
    required String category,
    required double amount,
  }) {
    expenses.insert(
      0,
      ExpenseItem(
        id: 'EXP-${DateTime.now().millisecondsSinceEpoch}',
        title: title,
        category: category,
        amount: amount,
        timestamp: DateTime.now(),
      ),
    );
    _saveAll();
    notifyListeners();
  }

  void deleteExpense(String id) {
    expenses.removeWhere((e) => e.id == id);
    _saveAll();
    notifyListeners();
  }

  bool _isToday(DateTime dt) {
    final now = DateTime.now();
    return dt.year == now.year && dt.month == now.month && dt.day == now.day;
  }

  List<CompletedBill> billsFor({required bool todayOnly}) => todayOnly
      ? completedBills.where((b) => _isToday(b.timestamp)).toList()
      : completedBills;

  List<ExpenseItem> expensesFor({required bool todayOnly}) => todayOnly
      ? expenses.where((e) => _isToday(e.timestamp)).toList()
      : expenses;

  double totalRevenue({required bool todayOnly}) =>
      billsFor(todayOnly: todayOnly).fold(0, (s, b) => s + b.totalAmount);

  double todayCashSales() => billsFor(todayOnly: true).fold(0, (s, b) {
        if (b.cashAmount > 0) return s + b.cashAmount;
        if (b.paymentMode == 'Cash') return s + b.totalAmount;
        return s;
      });

  double paymentTotal(String mode, {required bool todayOnly}) {
    return billsFor(todayOnly: todayOnly).fold(0, (s, b) {
      if (mode == 'Cash') {
        if (b.cashAmount > 0) return s + b.cashAmount;
        if (b.paymentMode == 'Cash') return s + b.totalAmount;
      } else if (mode == 'UPI') {
        if (b.upiAmount > 0) return s + b.upiAmount;
        if (b.paymentMode == 'UPI') return s + b.totalAmount;
      } else if (mode == 'Card' && b.paymentMode == 'Card') {
        return s + b.totalAmount;
      }
      return s;
    });
  }

  void saveCashSnapshot({
    required String label,
    required Map<int, int> counts,
    required int totalAmount,
  }) {
    cashSnapshots.insert(
      0,
      CashCountSnapshot(
        id: 'CASH-${DateTime.now().millisecondsSinceEpoch}',
        label: label.trim().isEmpty ? 'Cash Register Count' : label.trim(),
        counts: Map<int, int>.from(counts),
        totalAmount: totalAmount,
        timestamp: DateTime.now(),
      ),
    );
    _saveAll();
    notifyListeners();
  }

  void deleteCashSnapshot(String id) {
    cashSnapshots.removeWhere((c) => c.id == id);
    _saveAll();
    notifyListeners();
  }

  int? get latestCashCountAmount =>
      cashSnapshots.isEmpty ? null : cashSnapshots.first.totalAmount;

  String exportFullBackupJson() {
    return const JsonEncoder.withIndent('  ').convert({
      'version': 2,
      'exportedAt': DateTime.now().toIso8601String(),
      'billSequence': billSequence,
      'ownerPin': ownerPin,
      'tables': tables.map((t) => t.toJson()).toList(),
      'menuItems': menuItems.map((m) => m.toJson()).toList(),
      'completedBills': completedBills.map((b) => b.toJson()).toList(),
      'expenses': expenses.map((e) => e.toJson()).toList(),
      'inventoryItems': inventoryItems.map((i) => i.toJson()).toList(),
      'cashSnapshots': cashSnapshots.map((c) => c.toJson()).toList(),
    });
  }

  bool importFullBackupJson(String rawJson) {
    try {
      final decoded = jsonDecode(rawJson) as Map<String, dynamic>;
      if (!decoded.containsKey('menuItems') ||
          !decoded.containsKey('completedBills')) {
        return false;
      }
      if (decoded['tables'] is List) {
        tables = (decoded['tables'] as List<dynamic>)
            .map((e) => CafeTable.fromJson(e as Map<String, dynamic>))
            .toList();
      }
      menuItems = (decoded['menuItems'] as List<dynamic>)
          .map((e) => MenuItemModel.fromJson(e as Map<String, dynamic>))
          .toList();
      completedBills = (decoded['completedBills'] as List<dynamic>)
          .map((e) => CompletedBill.fromJson(e as Map<String, dynamic>))
          .toList();
      if (decoded['expenses'] is List) {
        expenses = (decoded['expenses'] as List<dynamic>)
            .map((e) => ExpenseItem.fromJson(e as Map<String, dynamic>))
            .toList();
      }
      if (decoded['inventoryItems'] is List) {
        inventoryItems = (decoded['inventoryItems'] as List<dynamic>)
            .map((e) => InventoryItem.fromJson(e as Map<String, dynamic>))
            .toList();
      }
      if (decoded['cashSnapshots'] is List) {
        cashSnapshots = (decoded['cashSnapshots'] as List<dynamic>)
            .map((e) => CashCountSnapshot.fromJson(e as Map<String, dynamic>))
            .toList();
      }
      billSequence = (decoded['billSequence'] as int?) ??
          (completedBills.length + 1);
      ownerPin = (decoded['ownerPin'] as String?) ?? ownerPin;
      _saveAll();
      notifyListeners();
      return true;
    } catch (_) {
      return false;
    }
  }

  double totalMakingCost({required bool todayOnly}) =>
      billsFor(todayOnly: todayOnly).fold(0, (s, b) => s + b.totalMakingCost);

  double grossProfit({required bool todayOnly}) =>
      totalRevenue(todayOnly: todayOnly) - totalMakingCost(todayOnly: todayOnly);

  double totalExpenses({required bool todayOnly}) =>
      expensesFor(todayOnly: todayOnly).fold(0, (s, e) => s + e.amount);

  double netProfit({required bool todayOnly}) =>
      grossProfit(todayOnly: todayOnly) - totalExpenses(todayOnly: todayOnly);

  int totalCustomers({required bool todayOnly}) =>
      billsFor(todayOnly: todayOnly).fold(0, (s, b) => s + b.customerCount);

  int totalProductsSold({required bool todayOnly}) =>
      billsFor(todayOnly: todayOnly)
          .fold(0, (s, b) => s + b.totalProductsCount);

  List<ProductSalesStat> productBreakdown({required bool todayOnly}) {
    final Map<String, ProductSalesStat> map = {};
    for (final bill in billsFor(todayOnly: todayOnly)) {
      for (final item in bill.items) {
        final stat = map.putIfAbsent(
          item.menuItem.id,
          () => ProductSalesStat(name: item.menuItem.name),
        );
        stat.quantity += item.quantity;
        stat.revenue += item.totalSelling;
        stat.makingCost += item.totalMakingCost;
      }
    }
    final list = map.values.toList();
    list.sort((a, b) => b.quantity.compareTo(a.quantity));
    return list;
  }

  String exportBillsCsv({required bool todayOnly}) {
    final sb = StringBuffer();
    sb.writeln(
        'Bill ID,Date,Table,Guests,Items Count,Subtotal,Discount,GST,Final Total,Making Cost,Gross Profit,Payment Mode');
    for (final b in billsFor(todayOnly: todayOnly)) {
      sb.writeln(
          '${b.id},${b.timestamp.toIso8601String()},${b.tableName},${b.customerCount},${b.totalProductsCount},${b.subtotal.toStringAsFixed(0)},${b.discount.toStringAsFixed(0)},${b.gstAmount.toStringAsFixed(0)},${b.totalAmount.toStringAsFixed(0)},${b.totalMakingCost.toStringAsFixed(0)},${b.grossProfit.toStringAsFixed(0)},${b.paymentMode}');
    }
    return sb.toString();
  }
}
