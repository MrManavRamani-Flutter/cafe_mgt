import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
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

  List<CompletedBill> completedBills = [];
  List<ExpenseItem> expenses = [];
  String selectedTableId = 't1';
  bool isLoaded = false;

  CafeTable get selectedTable =>
      tables.firstWhere((t) => t.id == selectedTableId, orElse: () => tables[0]);

  Future<void> loadData() async {
    final prefs = await SharedPreferences.getInstance();

    final tablesJson = prefs.getString(_tablesKey);
    if (tablesJson != null) {
      final list = jsonDecode(tablesJson) as List<dynamic>;
      tables = list
          .map((e) => CafeTable.fromJson(e as Map<String, dynamic>))
          .toList();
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
      _billsKey,
      jsonEncode(completedBills.map((b) => b.toJson()).toList()),
    );
    await prefs.setString(
      _expensesKey,
      jsonEncode(expenses.map((e) => e.toJson()).toList()),
    );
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

  void clearTable(String tableId) {
    final table = tables.firstWhere((t) => t.id == tableId);
    table.items.clear();
    table.customerCount = 2;
    _saveAll();
    notifyListeners();
  }

  CompletedBill? settleTableBill(String tableId, String paymentMode) {
    final table = tables.firstWhere((t) => t.id == tableId);
    if (table.items.isEmpty) return null;

    final billItems = table.items
        .map((e) => OrderItem(menuItem: e.menuItem, quantity: e.quantity))
        .toList();

    final totalSelling =
        billItems.fold<double>(0, (s, item) => s + item.totalSelling);
    final totalMaking =
        billItems.fold<double>(0, (s, item) => s + item.totalMakingCost);

    final bill = CompletedBill(
      id: 'BILL-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}',
      tableName: table.name,
      customerCount: table.customerCount,
      items: billItems,
      totalAmount: totalSelling,
      totalMakingCost: totalMaking,
      paymentMode: paymentMode,
      timestamp: DateTime.now(),
    );

    completedBills.insert(0, bill);
    table.items.clear();
    table.customerCount = 2;
    _saveAll();
    notifyListeners();
    return bill;
  }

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
      billsFor(todayOnly: todayOnly)
          .fold(0, (s, b) => s + b.totalAmount);

  double totalMakingCost({required bool todayOnly}) =>
      billsFor(todayOnly: todayOnly)
          .fold(0, (s, b) => s + b.totalMakingCost);

  double grossProfit({required bool todayOnly}) =>
      totalRevenue(todayOnly: todayOnly) - totalMakingCost(todayOnly: todayOnly);

  double totalExpenses({required bool todayOnly}) =>
      expensesFor(todayOnly: todayOnly).fold(0, (s, e) => s + e.amount);

  double netProfit({required bool todayOnly}) =>
      grossProfit(todayOnly: todayOnly) - totalExpenses(todayOnly: todayOnly);

  int totalCustomers({required bool todayOnly}) =>
      billsFor(todayOnly: todayOnly)
          .fold(0, (s, b) => s + b.customerCount);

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
}

