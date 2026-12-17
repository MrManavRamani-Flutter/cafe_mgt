import 'dart:convert';
import 'dart:io';
import 'cafe_knowledge.dart';

class CliOrderItem {
  final CliMenuItem menuItem;
  int quantity;
  String note;

  CliOrderItem({
    required this.menuItem,
    required this.quantity,
    this.note = '',
  });

  double get totalSelling => menuItem.sellingPrice * quantity;
  double get totalMakingCost => menuItem.makingCost * quantity;

  Map<String, dynamic> toJson() => {
        'menuItem': menuItem.toJson(),
        'quantity': quantity,
        'note': note,
      };
}

class CliTable {
  final String id;
  final String name;
  int customerCount;
  List<CliOrderItem> items;

  CliTable({
    required this.id,
    required this.name,
    this.customerCount = 2,
    List<CliOrderItem>? items,
  }) : items = items ?? [];

  bool get isOccupied => items.isNotEmpty;
  double get currentTotal =>
      items.fold(0, (sum, i) => sum + i.totalSelling);
  int get totalItemsCount =>
      items.fold(0, (sum, i) => sum + i.quantity);

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'customerCount': customerCount,
        'items': items.map((e) => e.toJson()).toList(),
      };
}

class CliBill {
  final String id;
  final String tableName;
  final int customerCount;
  final List<CliOrderItem> items;
  final double subtotal;
  final double discount;
  final double gstAmount;
  final double totalAmount;
  final double totalMakingCost;
  final String paymentMode;
  final double cashAmount;
  final double upiAmount;
  final DateTime timestamp;

  CliBill({
    required this.id,
    required this.tableName,
    required this.customerCount,
    required this.items,
    required this.subtotal,
    required this.discount,
    required this.gstAmount,
    required this.totalAmount,
    required this.totalMakingCost,
    required this.paymentMode,
    required this.cashAmount,
    required this.upiAmount,
    required this.timestamp,
  });

  double get grossProfit => totalAmount - totalMakingCost;
  int get totalProductsCount =>
      items.fold(0, (sum, i) => sum + i.quantity);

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
}

class CliInventoryItem {
  final String id;
  final String name;
  final String unit;
  double currentStock;
  double minAlertLevel;

  CliInventoryItem({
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
}

class CliExpense {
  final String id;
  final String title;
  final String category;
  final double amount;
  final DateTime timestamp;

  CliExpense({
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
}

class CliCashSnapshot {
  final String id;
  final String label;
  final Map<int, int> counts;
  final int totalAmount;
  final DateTime timestamp;

  CliCashSnapshot({
    required this.id,
    required this.label,
    required this.counts,
    required this.totalAmount,
    required this.timestamp,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'label': label,
        'counts': counts.map((k, v) => MapEntry(k.toString(), v)),
        'totalAmount': totalAmount,
        'timestamp': timestamp.toIso8601String(),
      };
}

class CliCafeStore {
  final String storagePath;

  List<CliTable> tables = [
    CliTable(id: 't1', name: 'Table 1'),
    CliTable(id: 't2', name: 'Table 2'),
    CliTable(id: 't3', name: 'Table 3'),
    CliTable(id: 't4', name: 'Table 4'),
    CliTable(id: 't5', name: 'Table 5'),
    CliTable(id: 't6', name: 'Table 6'),
    CliTable(id: 't7', name: 'Table 7'),
    CliTable(id: 't8', name: 'Outdoor Bench'),
    CliTable(id: 't9', name: 'Takeaway'),
  ];

  List<CliMenuItem> menuItems = buildDefaultCatalog();
  List<CliBill> completedBills = [];
  List<CliExpense> expenses = [];
  List<CliCashSnapshot> cashSnapshots = [];
  List<CliInventoryItem> inventoryItems = [
    CliInventoryItem(id: 'inv1', name: 'Amul Gold Milk', unit: 'L', currentStock: 12, minAlertLevel: 5),
    CliInventoryItem(id: 'inv2', name: 'Mozzarella Cheese', unit: 'kg', currentStock: 3, minAlertLevel: 1),
    CliInventoryItem(id: 'inv3', name: 'Earthen Kulhad', unit: 'pcs', currentStock: 150, minAlertLevel: 40),
    CliInventoryItem(id: 'inv4', name: 'Sweet Maska Buns', unit: 'pcs', currentStock: 30, minAlertLevel: 10),
    CliInventoryItem(id: 'inv5', name: 'Jeera/Methi Khakhra', unit: 'packs', currentStock: 20, minAlertLevel: 6),
    CliInventoryItem(id: 'inv6', name: 'Assam CTC Tea', unit: 'kg', currentStock: 2.5, minAlertLevel: 0.5),
    CliInventoryItem(id: 'inv7', name: 'Coffee Powder', unit: 'kg', currentStock: 1.5, minAlertLevel: 0.4),
    CliInventoryItem(id: 'inv8', name: 'Vanilla Ice Cream', unit: 'L', currentStock: 4, minAlertLevel: 1),
  ];

  String ownerPin = '1234';
  bool isOwnerUnlocked = false;
  int billSequence = 1;

  CliCafeStore({String? storagePath})
      : storagePath = storagePath ?? defaultStoragePath();

  static String defaultStoragePath() {
    final home = Platform.environment['HOME'] ??
        Platform.environment['USERPROFILE'] ??
        Directory.current.path;
    final sep = Platform.pathSeparator;
    return '$home${sep}.baithak_brews${sep}cafe_data.json';
  }

  void load() {
    try {
      final file = File(storagePath);
      if (!file.existsSync()) return;
      final raw = file.readAsStringSync();
      if (raw.trim().isEmpty) return;
      importFromJsonString(raw, saveAfter: false);
    } catch (_) {
      // Fall back gracefully to clean defaults if storage is unreadable.
    }
  }

  void save() {
    try {
      final file = File(storagePath);
      if (!file.parent.existsSync()) {
        file.parent.createSync(recursive: true);
      }
      file.writeAsStringSync(exportToJsonString());
    } catch (_) {}
  }

  String exportToJsonString() {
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

  bool importFromJsonString(String raw, {bool saveAfter = true}) {
    try {
      final data = jsonDecode(raw) as Map<String, dynamic>;
      final defaultById = {for (final d in buildDefaultCatalog()) d.id: d};

      if (data['menuItems'] is List) {
        final loadedMenu = <CliMenuItem>[];
        for (final m in (data['menuItems'] as List)) {
          if (m is! Map<String, dynamic>) continue;
          final id = (m['id'] ?? '').toString();
          final def = defaultById[id];
          loadedMenu.add(
            CliMenuItem(
              id: id,
              name: (m['name'] ?? def?.name ?? 'Item').toString(),
              gujaratiName: def?.gujaratiName ?? (m['name'] ?? '').toString(),
              category: (m['category'] ?? def?.category ?? 'Other').toString(),
              makingCost: ((m['makingCost'] as num?)?.toDouble() ?? 0).clamp(0, 100000),
              sellingPrice: ((m['sellingPrice'] as num?)?.toDouble() ?? 0).clamp(0, 100000),
              isJainAvailable: (m['isJainAvailable'] as bool?) ?? false,
              isAvailable: (m['isAvailable'] as bool?) ?? true,
              recipeEn: def?.recipeEn ?? '',
              recipeGu: def?.recipeGu ?? '',
            ),
          );
        }
        if (loadedMenu.isNotEmpty) {
          final seen = loadedMenu.map((e) => e.id).toSet();
          for (final d in buildDefaultCatalog()) {
            if (!seen.contains(d.id)) loadedMenu.add(d);
          }
          menuItems = loadedMenu;
        }
      }

      final menuById = {for (final m in menuItems) m.id: m};

      CliOrderItem? parseOrderItem(dynamic rawItem) {
        if (rawItem is! Map<String, dynamic>) return null;
        final mJson = rawItem['menuItem'];
        if (mJson is! Map<String, dynamic>) return null;
        final id = (mJson['id'] ?? '').toString();
        final menu = menuById[id] ??
            CliMenuItem(
              id: id,
              name: (mJson['name'] ?? 'Item').toString(),
              gujaratiName: (mJson['name'] ?? 'Item').toString(),
              category: (mJson['category'] ?? 'Other').toString(),
              makingCost: ((mJson['makingCost'] as num?)?.toDouble() ?? 0).clamp(0, 100000),
              sellingPrice: ((mJson['sellingPrice'] as num?)?.toDouble() ?? 0).clamp(0, 100000),
              recipeEn: '',
              recipeGu: '',
            );
        final qty = ((rawItem['quantity'] as num?)?.toInt() ?? 1).clamp(1, 500);
        return CliOrderItem(
          menuItem: menu,
          quantity: qty,
          note: (rawItem['note'] ?? '').toString(),
        );
      }

      if (data['tables'] is List) {
        final loadedTables = <CliTable>[];
        for (final t in (data['tables'] as List)) {
          if (t is! Map<String, dynamic>) continue;
          final items = <CliOrderItem>[];
          if (t['items'] is List) {
            for (final oi in (t['items'] as List)) {
              final parsed = parseOrderItem(oi);
              if (parsed != null) items.add(parsed);
            }
          }
          loadedTables.add(
            CliTable(
              id: (t['id'] ?? '').toString(),
              name: (t['name'] ?? 'Table').toString(),
              customerCount: ((t['customerCount'] as num?)?.toInt() ?? 2).clamp(1, 20),
              items: items,
            ),
          );
        }
        if (loadedTables.isNotEmpty) tables = loadedTables;
      }

      if (data['completedBills'] is List) {
        final bills = <CliBill>[];
        for (final b in (data['completedBills'] as List)) {
          if (b is! Map<String, dynamic>) continue;
          final items = <CliOrderItem>[];
          if (b['items'] is List) {
            for (final oi in (b['items'] as List)) {
              final parsed = parseOrderItem(oi);
              if (parsed != null) items.add(parsed);
            }
          }
          bills.add(
            CliBill(
              id: (b['id'] ?? 'BILL').toString(),
              tableName: (b['tableName'] ?? 'Table').toString(),
              customerCount: ((b['customerCount'] as num?)?.toInt() ?? 1).clamp(1, 50),
              items: items,
              subtotal: ((b['subtotal'] as num?)?.toDouble() ?? 0).clamp(0, 10000000),
              discount: ((b['discount'] as num?)?.toDouble() ?? 0).clamp(0, 10000000),
              gstAmount: ((b['gstAmount'] as num?)?.toDouble() ?? 0).clamp(0, 10000000),
              totalAmount: ((b['totalAmount'] as num?)?.toDouble() ?? 0).clamp(0, 10000000),
              totalMakingCost: ((b['totalMakingCost'] as num?)?.toDouble() ?? 0).clamp(0, 10000000),
              paymentMode: (b['paymentMode'] ?? 'Cash').toString(),
              cashAmount: ((b['cashAmount'] as num?)?.toDouble() ?? 0).clamp(0, 10000000),
              upiAmount: ((b['upiAmount'] as num?)?.toDouble() ?? 0).clamp(0, 10000000),
              timestamp: DateTime.tryParse((b['timestamp'] ?? '').toString()) ??
                  DateTime.now(),
            ),
          );
        }
        completedBills = bills;
      }

      if (data['expenses'] is List) {
        final exps = <CliExpense>[];
        for (final e in (data['expenses'] as List)) {
          if (e is! Map<String, dynamic>) continue;
          exps.add(
            CliExpense(
              id: (e['id'] ?? 'EXP').toString(),
              title: (e['title'] ?? 'Expense').toString(),
              category: (e['category'] ?? 'Other').toString(),
              amount: ((e['amount'] as num?)?.toDouble() ?? 0).clamp(0, 10000000),
              timestamp: DateTime.tryParse((e['timestamp'] ?? '').toString()) ??
                  DateTime.now(),
            ),
          );
        }
        expenses = exps;
      }

      if (data['inventoryItems'] is List) {
        final invs = <CliInventoryItem>[];
        for (final i in (data['inventoryItems'] as List)) {
          if (i is! Map<String, dynamic>) continue;
          invs.add(
            CliInventoryItem(
              id: (i['id'] ?? 'inv').toString(),
              name: (i['name'] ?? 'Item').toString(),
              unit: (i['unit'] ?? 'pcs').toString(),
              currentStock: ((i['currentStock'] as num?)?.toDouble() ?? 0).clamp(0, 1000000),
              minAlertLevel: ((i['minAlertLevel'] as num?)?.toDouble() ?? 0).clamp(0, 1000000),
            ),
          );
        }
        if (invs.isNotEmpty) inventoryItems = invs;
      }

      if (data['cashSnapshots'] is List) {
        final snaps = <CliCashSnapshot>[];
        for (final c in (data['cashSnapshots'] as List)) {
          if (c is! Map<String, dynamic>) continue;
          final counts = <int, int>{};
          if (c['counts'] is Map) {
            for (final entry in (c['counts'] as Map).entries) {
              final d = int.tryParse(entry.key.toString());
              if (d != null && entry.value is num) {
                counts[d] = (entry.value as num).toInt().clamp(0, 999999);
              }
            }
          }
          snaps.add(
            CliCashSnapshot(
              id: (c['id'] ?? 'CASH').toString(),
              label: (c['label'] ?? 'Cash Count').toString(),
              counts: counts,
              totalAmount: ((c['totalAmount'] as num?)?.toInt() ?? 0).clamp(0, 999999999),
              timestamp: DateTime.tryParse((c['timestamp'] ?? '').toString()) ??
                  DateTime.now(),
            ),
          );
        }
        cashSnapshots = snaps;
      }

      billSequence = ((data['billSequence'] as num?)?.toInt() ??
              (completedBills.length + 1))
          .clamp(1, 999999);
      final pin = (data['ownerPin'] ?? '1234').toString();
      if (pin.length == 4 && int.tryParse(pin) != null) ownerPin = pin;

      if (saveAfter) save();
      return true;
    } catch (_) {
      return false;
    }
  }

  CliTable? getTableByIndex(int idx) {
    if (idx < 0 || idx >= tables.length) return null;
    return tables[idx];
  }

  void addItemToTable(int tableIdx, CliMenuItem item, {int qty = 1, String note = ''}) {
    final table = getTableByIndex(tableIdx);
    if (table == null || !item.isAvailable) return;
    final safeQty = qty.clamp(1, 500);
    final existingIdx = table.items.indexWhere((i) => i.menuItem.id == item.id);
    if (existingIdx >= 0) {
      table.items[existingIdx].quantity =
          (table.items[existingIdx].quantity + safeQty).clamp(1, 500);
      if (note.isNotEmpty) table.items[existingIdx].note = note;
    } else {
      table.items.add(CliOrderItem(menuItem: item, quantity: safeQty, note: note));
    }
    save();
  }

  bool removeOrUpdateItem(int tableIdx, int itemIdx, int newQty) {
    final table = getTableByIndex(tableIdx);
    if (table == null || itemIdx < 0 || itemIdx >= table.items.length) {
      return false;
    }
    if (newQty <= 0) {
      table.items.removeAt(itemIdx);
    } else {
      table.items[itemIdx].quantity = newQty.clamp(1, 500);
    }
    save();
    return true;
  }

  bool transferTable(int fromIdx, int toIdx) {
    if (fromIdx == toIdx) return false;
    final fromTable = getTableByIndex(fromIdx);
    final toTable = getTableByIndex(toIdx);
    if (fromTable == null || toTable == null || fromTable.items.isEmpty) {
      return false;
    }
    for (final item in fromTable.items) {
      final idx = toTable.items.indexWhere((i) => i.menuItem.id == item.menuItem.id);
      if (idx >= 0) {
        toTable.items[idx].quantity =
            (toTable.items[idx].quantity + item.quantity).clamp(1, 500);
      } else {
        toTable.items.add(CliOrderItem(
          menuItem: item.menuItem,
          quantity: item.quantity,
          note: item.note,
        ));
      }
    }
    toTable.customerCount = fromTable.customerCount.clamp(1, 20);
    fromTable.items.clear();
    fromTable.customerCount = 2;
    save();
    return true;
  }

  void _adjustInventory(List<CliOrderItem> items, {required bool deduct}) {
    final sign = deduct ? -1.0 : 1.0;
    void change(String invId, double amount) {
      final idx = inventoryItems.indexWhere((i) => i.id == invId);
      if (idx >= 0) {
        final next = inventoryItems[idx].currentStock + (sign * amount);
        inventoryItems[idx].currentStock = next < 0 ? 0 : next;
      }
    }

    for (final orderItem in items) {
      final id = orderItem.menuItem.id;
      final q = orderItem.quantity.toDouble();
      if (id == 'm1' || id == 'm2') {
        change('inv1', 0.09 * q);
        change('inv3', 1 * q);
        change('inv6', 0.008 * q);
      } else if (id == 'm3' || id == 'm4') {
        change('inv4', 1 * q);
        if (id == 'm4') change('inv2', 0.02 * q);
      } else if (id == 'm5' || id == 'm6' || id == 'm8' || id == 'm9' || id == 'm10') {
        change('inv1', 0.18 * q);
        change('inv7', 0.01 * q);
        if (id == 'm8' || id == 'm9' || id == 'm10') change('inv8', 0.05 * q);
      } else if (id == 'm11' || id == 'm12' || id == 'm13') {
        change('inv1', 0.15 * q);
        change('inv8', 0.1 * q);
      } else if (id == 'm16') {
        change('inv3', 1 * q);
        change('inv2', 0.04 * q);
      } else if (id == 'm17') {
        change('inv5', 0.2 * q);
        change('inv2', 0.03 * q);
      } else if (id == 'm19' || id == 'm20' || id == 'm21') {
        change('inv2', 0.025 * q);
      } else if (id == 'm22') {
        change('inv8', 0.07 * q);
      } else if (id == 'c1') {
        change('inv1', 0.09 * q);
        change('inv3', 1 * q);
        change('inv6', 0.008 * q);
        change('inv4', 1 * q);
      } else if (id == 'c2') {
        change('inv1', 0.18 * q);
        change('inv7', 0.01 * q);
        change('inv8', 0.05 * q);
        change('inv5', 0.2 * q);
        change('inv2', 0.03 * q);
      } else if (id == 'c3') {
        change('inv3', 1 * q);
        change('inv2', 0.065 * q);
      }
    }
  }

  CliBill? settleTable(
    int tableIdx,
    String paymentMode, {
    double discount = 0,
    bool includeGst = false,
    double splitCashAmount = 0,
  }) {
    final table = getTableByIndex(tableIdx);
    if (table == null || table.items.isEmpty) return null;

    final billItems = table.items
        .map((e) => CliOrderItem(
            menuItem: e.menuItem, quantity: e.quantity, note: e.note))
        .toList();

    final subtotal =
        billItems.fold<double>(0, (s, i) => s + i.totalSelling);
    final safeDisc = discount.isNaN || discount.isInfinite
        ? 0.0
        : discount.clamp(0.0, subtotal).toDouble();
    final afterDisc = subtotal - safeDisc;
    final gst = includeGst ? (afterDisc * 0.05) : 0.0;
    final finalTotal = afterDisc + gst;
    final makingCost =
        billItems.fold<double>(0, (s, i) => s + i.totalMakingCost);

    double cashAmt = 0;
    double upiAmt = 0;
    if (paymentMode == 'Cash') {
      cashAmt = finalTotal;
    } else if (paymentMode == 'UPI') {
      upiAmt = finalTotal;
    } else if (paymentMode == 'Split') {
      cashAmt = splitCashAmount.isNaN || splitCashAmount.isInfinite
          ? 0.0
          : splitCashAmount.clamp(0.0, finalTotal).toDouble();
      upiAmt = finalTotal - cashAmt;
    }

    final seqStr = billSequence.toString().padLeft(3, '0');
    billSequence += 1;

    final bill = CliBill(
      id: 'BILL-$seqStr',
      tableName: table.name,
      customerCount: table.customerCount,
      items: billItems,
      subtotal: subtotal,
      discount: safeDisc,
      gstAmount: gst,
      totalAmount: finalTotal,
      totalMakingCost: makingCost,
      paymentMode: paymentMode,
      cashAmount: cashAmt,
      upiAmount: upiAmt,
      timestamp: DateTime.now(),
    );

    completedBills.insert(0, bill);
    _adjustInventory(billItems, deduct: true);
    table.items.clear();
    table.customerCount = 2;
    save();
    return bill;
  }

  bool voidBill(int billIdx) {
    if (billIdx < 0 || billIdx >= completedBills.length) return false;
    final removed = completedBills.removeAt(billIdx);
    _adjustInventory(removed.items, deduct: false);
    save();
    return true;
  }

  void addExpense(String title, String category, double amount) {
    final safeAmt =
        amount.isNaN || amount.isInfinite ? 0.0 : amount.clamp(0.0, 10000000.0);
    expenses.insert(
      0,
      CliExpense(
        id: 'EXP-${DateTime.now().millisecondsSinceEpoch}',
        title: title,
        category: category,
        amount: safeAmt,
        timestamp: DateTime.now(),
      ),
    );
    save();
  }

  bool deleteExpense(int idx) {
    if (idx < 0 || idx >= expenses.length) return false;
    expenses.removeAt(idx);
    save();
    return true;
  }

  void saveCashCount(String label, Map<int, int> counts) {
    const denoms = [500, 200, 100, 50, 20, 10, 5, 2, 1];
    final safeCounts = <int, int>{};
    var total = 0;
    for (final d in denoms) {
      final qty = (counts[d] ?? 0).clamp(0, 999999);
      safeCounts[d] = qty;
      total += d * qty;
    }
    cashSnapshots.insert(
      0,
      CliCashSnapshot(
        id: 'CASH-${DateTime.now().millisecondsSinceEpoch}',
        label: label.trim().isEmpty ? 'Cash Register Count' : label.trim(),
        counts: safeCounts,
        totalAmount: total,
        timestamp: DateTime.now(),
      ),
    );
    save();
  }

  bool _isToday(DateTime dt) {
    final now = DateTime.now();
    return dt.year == now.year && dt.month == now.month && dt.day == now.day;
  }

  List<CliBill> billsFor({required bool todayOnly}) => todayOnly
      ? completedBills.where((b) => _isToday(b.timestamp)).toList()
      : completedBills;

  List<CliExpense> expensesFor({required bool todayOnly}) => todayOnly
      ? expenses.where((e) => _isToday(e.timestamp)).toList()
      : expenses;

  double totalRevenue({required bool todayOnly}) =>
      billsFor(todayOnly: todayOnly).fold(0, (s, b) => s + b.totalAmount);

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

  Map<String, ({int qty, double revenue, double profit})> productBreakdown({
    required bool todayOnly,
  }) {
    final map = <String, ({int qty, double revenue, double profit})>{};
    for (final bill in billsFor(todayOnly: todayOnly)) {
      for (final item in bill.items) {
        final prev = map[item.menuItem.name];
        final p = item.totalSelling - item.totalMakingCost;
        map[item.menuItem.name] = (
          qty: (prev?.qty ?? 0) + item.quantity,
          revenue: (prev?.revenue ?? 0) + item.totalSelling,
          profit: (prev?.profit ?? 0) + p,
        );
      }
    }
    return map;
  }

  String exportBillsCsv({required bool todayOnly}) {
    final sb = StringBuffer()
      ..writeln(
          'Bill ID,Date,Table,Guests,Items Count,Subtotal,Discount,GST,Final Total,Making Cost,Gross Profit,Payment Mode');
    for (final b in billsFor(todayOnly: todayOnly)) {
      sb.writeln(
          '${b.id},${b.timestamp.toIso8601String()},${b.tableName},${b.customerCount},${b.totalProductsCount},${b.subtotal.toStringAsFixed(0)},${b.discount.toStringAsFixed(0)},${b.gstAmount.toStringAsFixed(0)},${b.totalAmount.toStringAsFixed(0)},${b.totalMakingCost.toStringAsFixed(0)},${b.grossProfit.toStringAsFixed(0)},${b.paymentMode}');
    }
    return sb.toString();
  }
}

