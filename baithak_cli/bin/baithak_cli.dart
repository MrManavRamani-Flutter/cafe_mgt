import 'dart:io';
import '../lib/cafe_knowledge.dart';
import '../lib/cli_store.dart';
import '../lib/safe_io.dart';
import '../lib/safe_math.dart';

void main(List<String> args) {
  final store = CliCafeStore();
  store.load();

  if (args.isNotEmpty) {
    final cmd = args.first.toLowerCase();
    switch (cmd) {
      case 'plan':
        _showWrappedDoc('BAITHAK & BREWS — BUSINESS PLAN & BUDGET', businessPlanSummary);
        return;
      case 'walls':
        _showWrappedDoc('BAITHAK & BREWS — ALL WALLS & KITCHEN LAYOUT', wallDesignGuideSummary);
        return;
      case 'recipes':
        final lang = args.length > 1 ? args[1].toLowerCase() : 'en';
        _printAllRecipes(store, gujarati: lang == 'gu');
        return;
      case 'cash':
        _runCashCalculator(store);
        return;
      case 'pnl':
        _printPnlSummary(store, todayOnly: true);
        _printPnlSummary(store, todayOnly: false);
        return;
      case 'install':
        final target = args.length > 1 ? args[1].toLowerCase() : 'all';
        _runDirectInstall(target);
        return;
      case 'backup':
        final outPath = args.length > 1 ? args[1] : null;
        _runBackupCli(store, customPath: outPath);
        return;
      case 'restore':
        final inPath = args.length > 1 ? args[1] : null;
        _runRestoreCli(store, customPath: inPath);
        return;
      case 'help':
      case '--help':
      case '-h':
        _printUsage();
        return;
      default:
        stdout.writeln('Unknown command "$cmd". Run "baithak_cli help" or start with no arguments.');
        return;
    }
  }

  _runInteractiveShell(store);
}

void _printUsage() {
  printHeader('BAITHAK & BREWS CLI — USAGE');
  stdout.writeln('  baithak_cli                   Start full interactive POS & Management CLI');
  stdout.writeln('  baithak_cli plan              Print Cafe Business Plan, Setup Budget & Surat Areas');
  stdout.writeln('  baithak_cli walls             Print Complete Shop Layout, All Walls & Storage Plan');
  stdout.writeln('  baithak_cli recipes [gu]      Print All 25 Recipes & Costing (add "gu" for Gujarati)');
  stdout.writeln('  baithak_cli cash              Open Note/Coin Cash & Cheque Words Calculator');
  stdout.writeln('  baithak_cli pnl               Print Today & All-Time Profit/Loss Summary');
  stdout.writeln('  baithak_cli install <target>  Direct build & install: android | ios | macos | windows | all');
  stdout.writeln('  baithak_cli backup [file]     Export full JSON backup (Desktop/Baithak_Backup_*.json)');
  stdout.writeln('  baithak_cli restore <file>    Restore full JSON backup into CLI');
}

void _showWrappedDoc(String title, String doc) {
  printHeader(title);
  final w = getSafeTerminalWidth() - 2;
  for (final line in wrapText(doc, w)) {
    stdout.writeln(' $line');
  }
}

void _runInteractiveShell(CliCafeStore store) {
  while (true) {
    printHeader('BAITHAK & BREWS — SURAT CAFE CLI (100% Pure Veg)');
    final lowCount = store.inventoryItems.where((i) => i.isLowStock).length;
    final lockStatus = store.isOwnerUnlocked ? 'UNLOCKED' : 'LOCKED (PIN:1234)';
    stdout.writeln(
        '  Owner: $lockStatus | Today Net: ${store.isOwnerUnlocked ? formatInr(store.netProfit(todayOnly: true)) : "Locked"} | Low Stock: $lowCount');
    printDivider();
    stdout.writeln('  [1] Tables & Billing POS (Bills, KOT, Split Pay, Move Table)');
    stdout.writeln('  [2] Cash / Note & Coin Calculator (₹500..₹1 + Cheque Words)');
    stdout.writeln('  [3] Recipes & Costing Guide (English + ગુજરાતી • 25 Items)');
    stdout.writeln('  [4] Business Plan, Budget (₹3.8L-4.7L) & Surat Locations');
    stdout.writeln('  [5] Shop Structure, All Walls & Kitchen Storage Guide');
    stdout.writeln('  [6] Expenses Tracker (Kharcho + Presets)           [PIN]');
    stdout.writeln('  [7] P&L Hisab, Day-End Cash Closing & Void Bill     [PIN]');
    stdout.writeln('  [8] Menu, Stock Inventory & Offline Backup/Restore  [PIN]');
    stdout.writeln('  [9] Direct Install POS App (Android / iOS / Windows / macOS)');
    if (store.isOwnerUnlocked) {
      stdout.writeln('  [10] Lock Owner Mode');
    }
    stdout.writeln('  [0] Exit');

    final maxOpt = store.isOwnerUnlocked ? 10 : 9;
    final choice = readIntInRange(
      '\nSelect option [0-$maxOpt]: ',
      min: 0,
      max: maxOpt,
      allowBack: false,
    );
    if (choice == null || choice == 0) {
      stdout.writeln('\nThank you! Data saved at: ${store.storagePath}');
      return;
    }

    switch (choice) {
      case 1:
        _runPosMenu(store);
        break;
      case 2:
        _runCashCalculator(store);
        break;
      case 3:
        _runRecipesMenu(store);
        break;
      case 4:
        _showWrappedDoc('BUSINESS PLAN & BUDGET', businessPlanSummary);
        break;
      case 5:
        _showWrappedDoc('SHOP STRUCTURE, ALL WALLS & STORAGE', wallDesignGuideSummary);
        break;
      case 6:
        if (_ensureOwnerUnlocked(store)) _runExpensesMenu(store);
        break;
      case 7:
        if (_ensureOwnerUnlocked(store)) _runPnlMenu(store);
        break;
      case 8:
        if (_ensureOwnerUnlocked(store)) _runMenuAndInventory(store);
        break;
      case 9:
        _runInstallerMenu();
        break;
      case 10:
        store.isOwnerUnlocked = false;
        stdout.writeln('Owner mode locked.');
        break;
    }
  }
}

bool _ensureOwnerUnlocked(CliCafeStore store) {
  if (store.isOwnerUnlocked) return true;
  final pin = readTextSafe('Enter 4-digit Owner PIN (default 1234, or b to cancel): ',
      maxLength: 8);
  if (pin.toLowerCase() == 'b' || pin.isEmpty) return false;
  if (pin == store.ownerPin) {
    store.isOwnerUnlocked = true;
    stdout.writeln('Owner mode unlocked.');
    return true;
  }
  stdout.writeln('Incorrect PIN!');
  return false;
}

// ============================================================================
// 1. TABLES & BILLING POS
// ============================================================================
void _runPosMenu(CliCafeStore store) {
  var selectedTableIdx = 0;
  while (true) {
    final table = store.getTableByIndex(selectedTableIdx) ?? store.tables[0];
    printHeader('TABLES & BILLING — Active: ${table.name} (${table.customerCount} Guests)');
    final w = getSafeTerminalWidth();

    // Compact adaptive table grid
    for (int i = 0; i < store.tables.length; i++) {
      final t = store.tables[i];
      final mark = i == selectedTableIdx ? '▶' : ' ';
      final status = t.isOccupied
          ? '${formatInr(t.currentTotal)} (${t.totalItemsCount} items, ${t.customerCount}P)'
          : 'Available';
      stdout.writeln(' $mark [${i + 1}] ${fitText(t.name, 14)} : ${fitText(status, w - 22)}');
    }

    printDivider();
    if (table.items.isEmpty) {
      stdout.writeln('  Active Bill is empty.');
    } else {
      stdout.writeln('  Current Bill (${table.name}):');
      for (int i = 0; i < table.items.length; i++) {
        final oi = table.items[i];
        final noteStr = oi.note.isNotEmpty ? ' [${oi.note}]' : '';
        final nameW = (w - 28).clamp(14, 50);
        stdout.writeln(
            '   (${i + 1}) ${fitText('${oi.menuItem.name}$noteStr', nameW)} x${oi.quantity.toString().padRight(2)} = ${fitText(formatInr(oi.totalSelling), 8, alignRight: true)}');
      }
      stdout.writeln('  GRAND TOTAL: ${formatInr(table.currentTotal)}');
    }

    printDivider();
    stdout.writeln(
        '  [1] Switch Table   [2] Add Item to Bill   [3] Edit Qty/Note   [4] Guests (+/-)');
    stdout.writeln(
        '  [5] View KOT       [6] Move/Merge Table   [7] Settle & Bill   [8] Clear Table   [0] Back');

    final action = readIntInRange('Action [0-8]: ', min: 0, max: 8);
    if (action == null || action == 0) return;

    switch (action) {
      case 1:
        final tChoice = readIntInRange(
          'Select Table [1-${store.tables.length}]: ',
          min: 1,
          max: store.tables.length,
        );
        if (tChoice != null) selectedTableIdx = tChoice - 1;
        break;
      case 2:
        _addItemFlow(store, selectedTableIdx);
        break;
      case 3:
        _editTableItemFlow(store, selectedTableIdx);
        break;
      case 4:
        final g = readIntInRange(
          'Enter guest count [1-20]: ',
          min: 1,
          max: 20,
          defaultValue: table.customerCount,
        );
        if (g != null) {
          table.customerCount = g;
          store.save();
        }
        break;
      case 5:
        _printKot(table);
        break;
      case 6:
        if (!table.isOccupied) {
          stdout.writeln('Cannot move an empty table.');
          break;
        }
        final target = readIntInRange(
          'Move ${table.name} to Table [1-${store.tables.length}]: ',
          min: 1,
          max: store.tables.length,
        );
        if (target != null && store.transferTable(selectedTableIdx, target - 1)) {
          selectedTableIdx = target - 1;
          stdout.writeln('Order moved to ${store.tables[selectedTableIdx].name}.');
        }
        break;
      case 7:
        _settleBillFlow(store, selectedTableIdx);
        break;
      case 8:
        if (table.isOccupied) {
          final confirm = readTextSafe('Type YES to clear ${table.name}: ');
          if (confirm.toUpperCase() == 'YES') {
            table.items.clear();
            table.customerCount = 2;
            store.save();
            stdout.writeln('Table cleared.');
          }
        }
        break;
    }
  }
}

void _addItemFlow(CliCafeStore store, int tableIdx) {
  final avail = store.menuItems.where((m) => m.isAvailable).toList();
  if (avail.isEmpty) {
    stdout.writeln('No available items in menu.');
    return;
  }
  final w = getSafeTerminalWidth();
  final nameW = (w - 24).clamp(16, 48);
  printHeader('SELECT MENU ITEM TO ADD');
  for (int i = 0; i < avail.length; i++) {
    final m = avail[i];
    final jain = m.isJainAvailable ? ' [Jain]' : '';
    stdout.writeln(
        '  [${(i + 1).toString().padLeft(2)}] ${fitText('${m.name}$jain', nameW)} ${fitText(formatInr(m.sellingPrice), 7, alignRight: true)}');
  }
  final idx = readIntInRange('Item # [1-${avail.length}] (b=back): ',
      min: 1, max: avail.length);
  if (idx == null) return;
  final qty = readIntInRange('Quantity [1-100, default 1]: ',
      min: 1, max: 100, defaultValue: 1);
  if (qty == null) return;
  final note = readTextSafe(
      'Kitchen Note (Jain / Less Sugar / Parcel / Enter=none): ',
      maxLength: 30);
  store.addItemToTable(tableIdx, avail[idx - 1], qty: qty, note: note);
  stdout.writeln('Added ${avail[idx - 1].name} x$qty.');
}

void _editTableItemFlow(CliCafeStore store, int tableIdx) {
  final table = store.getTableByIndex(tableIdx);
  if (table == null || table.items.isEmpty) {
    stdout.writeln('No items on this table.');
    return;
  }
  final idx = readIntInRange(
    'Enter item line # [1-${table.items.length}]: ',
    min: 1,
    max: table.items.length,
  );
  if (idx == null) return;
  final item = table.items[idx - 1];
  final newQty = readIntInRange(
    'New quantity for ${item.menuItem.name} [0 to remove, 1-100]: ',
    min: 0,
    max: 100,
    defaultValue: item.quantity,
  );
  if (newQty != null) {
    store.removeOrUpdateItem(tableIdx, idx - 1, newQty);
    if (newQty > 0 && idx - 1 < table.items.length) {
      final note = readTextSafe(
          'Update note (current: "${item.note}", Enter to keep): ',
          maxLength: 30,
          defaultValue: item.note);
      table.items[idx - 1].note = note;
      store.save();
    }
  }
}

void _printKot(CliTable table) {
  if (table.items.isEmpty) {
    stdout.writeln('No items to print KOT.');
    return;
  }
  printHeader('KITCHEN ORDER TICKET (KOT) — ${table.name}');
  stdout.writeln('  Guests: ${table.customerCount} | Time: ${DateTime.now().toString().substring(11, 16)}');
  printDivider();
  for (final i in table.items) {
    final note = i.note.isNotEmpty ? '  <-- ${i.note.toUpperCase()}' : '';
    stdout.writeln('  ${i.quantity}x  ${i.menuItem.name}$note');
  }
  printDivider();
}

void _settleBillFlow(CliCafeStore store, int tableIdx) {
  final table = store.getTableByIndex(tableIdx);
  if (table == null || table.items.isEmpty) {
    stdout.writeln('Table is empty.');
    return;
  }
  final subtotal = table.currentTotal;
  stdout.writeln('\nSubtotal: ${formatInr(subtotal)}');
  final discount = readDoubleInRange(
        'Discount in ₹ [0 - ${subtotal.toStringAsFixed(0)}, Enter=0]: ',
        min: 0,
        max: subtotal,
        defaultValue: 0,
      ) ??
      0;
  final gstAns = readTextSafe('Add 5% GST? (y/N): ', maxLength: 3);
  final includeGst = gstAns.toLowerCase() == 'y';
  final afterDisc = subtotal - discount;
  final gst = includeGst ? afterDisc * 0.05 : 0.0;
  final finalTotal = afterDisc + gst;

  stdout.writeln('Final Total: ${formatInr(finalTotal)}');
  stdout.writeln('Payment Mode: [1] UPI   [2] Cash   [3] Card   [4] Split (Cash+UPI)');
  final modeNum = readIntInRange('Mode [1-4]: ', min: 1, max: 4);
  if (modeNum == null) return;

  String mode = 'UPI';
  double splitCash = 0;
  if (modeNum == 2) {
    mode = 'Cash';
    final given = readDoubleInRange(
      'Cash given by customer (Enter=${finalTotal.toStringAsFixed(0)}): ',
      min: finalTotal,
      max: 1000000,
      defaultValue: finalTotal,
    );
    if (given != null && given > finalTotal) {
      final change = (given - finalTotal).round();
      stdout.writeln('>>> CHANGE TO RETURN: ${formatInr(change)} <<<');
      final parts = suggestChangeBreakdown(change);
      if (parts.isNotEmpty) {
        stdout.writeln(
            '    Notes/Coins: ${parts.map((e) => "₹${e.key}x${e.value}").join(", ")}');
      }
    }
  } else if (modeNum == 3) {
    mode = 'Card';
  } else if (modeNum == 4) {
    mode = 'Split';
    splitCash = readDoubleInRange(
          'Cash portion [0 - ${finalTotal.toStringAsFixed(0)}]: ',
          min: 0,
          max: finalTotal,
          defaultValue: 0,
        ) ??
        0;
    stdout.writeln('UPI remaining: ${formatInr(finalTotal - splitCash)}');
  }

  final bill = store.settleTable(
    tableIdx,
    mode,
    discount: discount,
    includeGst: includeGst,
    splitCashAmount: splitCash,
  );
  if (bill != null) {
    printHeader('RECEIPT — ${bill.id} (${bill.tableName})');
    for (final i in bill.items) {
      stdout.writeln('  ${i.menuItem.name} x${i.quantity} = ${formatInr(i.totalSelling)}');
    }
    printDivider();
    if (bill.discount > 0) stdout.writeln('  Discount: -${formatInr(bill.discount)}');
    if (bill.gstAmount > 0) stdout.writeln('  GST (5%):  ${formatInr(bill.gstAmount)}');
    stdout.writeln('  TOTAL:     ${formatInr(bill.totalAmount)} ($mode)');
    if (mode == 'Split') {
      stdout.writeln('  Split:     Cash ${formatInr(bill.cashAmount)} + UPI ${formatInr(bill.upiAmount)}');
    }
    stdout.writeln('  Thank you! Visit Again • 100% Pure Veg');
  }
}

// ============================================================================
// 2. NOTE & COIN CASH CALCULATOR (CHEQUE WORDS)
// ============================================================================
void _runCashCalculator(CliCafeStore store) {
  const denoms = [500, 200, 100, 50, 20, 10, 5, 2, 1];
  final counts = <int, int>{for (final d in denoms) d: 0};

  while (true) {
    var total = 0;
    var pieces = 0;
    for (final d in denoms) {
      final qty = counts[d] ?? 0;
      total += d * qty;
      pieces += qty;
    }

    printHeader('CASH / NOTE & COIN CALCULATOR (Cheque Format)');
    for (int i = 0; i < denoms.length; i++) {
      final d = denoms[i];
      final qty = counts[d] ?? 0;
      final kind = d >= 10 ? 'Note' : 'Coin';
      stdout.writeln(
          '  [${i + 1}] ₹${d.toString().padLeft(3)} $kind  x  ${qty.toString().padLeft(5)}  =  ${fitText(formatInr(d * qty), 12, alignRight: true)}');
    }
    printDivider();
    stdout.writeln('  Total Notes/Coins : $pieces');
    stdout.writeln('  GRAND TOTAL       : ${formatInr(total)}');
    for (final line in wrapText(
        'In Words (Cheque) : ${amountToIndianWords(total)}',
        getSafeTerminalWidth() - 4)) {
      stdout.writeln('  $line');
    }
    printDivider();
    stdout.writeln(
        '  [1-9] Edit Note/Coin   [10] Enter All Notes Step-by-Step   [11] Change Return Helper');
    stdout.writeln(
        '  [12] Save Snapshot     [13] View Saved History             [14] Reset All   [0] Back');

    final opt = readIntInRange('Option [0-14]: ', min: 0, max: 14);
    if (opt == null || opt == 0) return;

    if (opt >= 1 && opt <= 9) {
      final d = denoms[opt - 1];
      final q = readIntInRange(
        'Count for ₹$d [0 - 999999]: ',
        min: 0,
        max: 999999,
        defaultValue: counts[d],
      );
      if (q != null) counts[d] = q;
    } else if (opt == 10) {
      for (final d in denoms) {
        final q = readIntInRange(
          '₹$d count [0-999999, Enter=${counts[d]}]: ',
          min: 0,
          max: 999999,
          defaultValue: counts[d],
        );
        if (q == null) break;
        counts[d] = q;
      }
    } else if (opt == 11) {
      final billAmt = readIntInRange('Bill Amount ₹ [0-1000000]: ', min: 0, max: 1000000);
      if (billAmt == null) continue;
      final given = readIntInRange(
        'Cash Received ₹ [0-10000000, Enter=$total]: ',
        min: 0,
        max: 10000000,
        defaultValue: total,
      );
      if (given == null) continue;
      final diff = given - billAmt;
      if (diff < 0) {
        stdout.writeln('Short by: ${formatInr(-diff)}');
      } else {
        stdout.writeln('Return Change: ${formatInr(diff)}');
        final parts = suggestChangeBreakdown(diff);
        if (parts.isNotEmpty) {
          stdout.writeln(
              'Breakdown: ${parts.map((e) => "₹${e.key} x ${e.value}").join(" | ")}');
        }
      }
    } else if (opt == 12) {
      if (total == 0) {
        stdout.writeln('Count is 0; add notes/coins first.');
        continue;
      }
      final lbl = readTextSafe('Snapshot label (Enter="Night Cash Drawer"): ',
          defaultValue: 'Night Cash Drawer');
      store.saveCashCount(lbl, counts);
      stdout.writeln('Saved ${formatInr(total)} as "$lbl".');
    } else if (opt == 13) {
      printHeader('SAVED CASH SNAPSHOTS');
      if (store.cashSnapshots.isEmpty) {
        stdout.writeln('  No saved cash counts yet.');
      } else {
        for (int i = 0; i < store.cashSnapshots.length; i++) {
          final s = store.cashSnapshots[i];
          stdout.writeln(
              '  [${i + 1}] ${s.label} — ${formatInr(s.totalAmount)} (${s.timestamp.toString().substring(0, 16)})');
        }
      }
    } else if (opt == 14) {
      for (final d in denoms) {
        counts[d] = 0;
      }
      stdout.writeln('All counts reset to 0.');
    }
  }
}

// ============================================================================
// 3. RECIPES & COSTING (EN + GUJARATI)
// ============================================================================
void _runRecipesMenu(CliCafeStore store) {
  var gujarati = false;
  while (true) {
    _printAllRecipes(store, gujarati: gujarati);
    stdout.writeln('\n  [1] Toggle English / ગુજરાતી   [2] View Single Recipe Detail   [0] Back');
    final opt = readIntInRange('Option [0-2]: ', min: 0, max: 2);
    if (opt == null || opt == 0) return;
    if (opt == 1) {
      gujarati = !gujarati;
    } else if (opt == 2) {
      final idx = readIntInRange(
        'Enter item # [1-${store.menuItems.length}]: ',
        min: 1,
        max: store.menuItems.length,
      );
      if (idx != null) {
        final m = store.menuItems[idx - 1];
        printHeader(gujarati ? m.gujaratiName : m.name);
        stdout.writeln('  Category    : ${m.category}');
        stdout.writeln(
            '  Making Cost : ${formatInr(m.makingCost)} | Sell: ${formatInr(m.sellingPrice)} | Profit: ${formatInr(m.profit)} (${m.marginPct.toStringAsFixed(0)}%)');
        stdout.writeln('  Jain Option : ${m.isJainAvailable ? "YES (Available)" : "Standard"}');
        printDivider();
        for (final line in wrapText(
            gujarati ? m.recipeGu : m.recipeEn, getSafeTerminalWidth() - 4)) {
          stdout.writeln('  $line');
        }
      }
    }
  }
}

void _printAllRecipes(CliCafeStore store, {required bool gujarati}) {
  printHeader(gujarati
      ? 'BAITHAK & BREWS — ગુજરાતી કોસ્ટિંગ અને રેસીપી (25 Items)'
      : 'BAITHAK & BREWS — COSTING & RECIPES (25 Items)');
  final w = getSafeTerminalWidth();
  final nameW = (w - 38).clamp(16, 44);
  stdout.writeln(
      '  #  ${fitText("Product", nameW)}  Cost   Sell   Profit  Margin');
  printDivider();
  for (int i = 0; i < store.menuItems.length; i++) {
    final m = store.menuItems[i];
    final label = gujarati ? m.gujaratiName : m.name;
    stdout.writeln(
        ' ${(i + 1).toString().padLeft(2)}  ${fitText(label, nameW)}  ${fitText(formatInr(m.makingCost), 5, alignRight: true)}  ${fitText(formatInr(m.sellingPrice), 5, alignRight: true)}  ${fitText(formatInr(m.profit), 6, alignRight: true)}   ${m.marginPct.toStringAsFixed(0).padLeft(2)}%');
  }
}

// ============================================================================
// 6. EXPENSES TRACKER
// ============================================================================
void _runExpensesMenu(CliCafeStore store) {
  const presets = [
    ('Amul Milk', 'Raw Material (Milk/Veggies)'),
    ('Ice Cubes', 'Raw Material (Milk/Veggies)'),
    ('Bread / Buns / Veggies', 'Raw Material (Milk/Veggies)'),
    ('Earthen Kulhad', 'Packaging & Misc'),
    ('Gas / Electricity', 'Electricity / Gas / Wi-Fi'),
    ('Staff Tiffin / Advance', 'Staff Salary'),
  ];
  const categories = [
    'Raw Material (Milk/Veggies)',
    'Shop Rent',
    'Staff Salary',
    'Electricity / Gas / Wi-Fi',
    'Packaging & Misc',
  ];

  while (true) {
    printHeader('EXPENSES TRACKER (Kharcho)');
    stdout.writeln(
        '  Today Expenses: ${formatInr(store.totalExpenses(todayOnly: true))}  |  All-Time: ${formatInr(store.totalExpenses(todayOnly: false))}');
    printDivider();
    if (store.expenses.isEmpty) {
      stdout.writeln('  No expenses logged yet.');
    } else {
      final showCount = store.expenses.length > 10 ? 10 : store.expenses.length;
      for (int i = 0; i < showCount; i++) {
        final e = store.expenses[i];
        stdout.writeln(
            '  [${i + 1}] ${e.title} (${e.category}) — ${formatInr(e.amount)}');
      }
    }
    printDivider();
    stdout.writeln('  [1] Add Custom Expense   [2] Quick Preset Expense   [3] Delete Expense   [0] Back');
    final opt = readIntInRange('Option [0-3]: ', min: 0, max: 3);
    if (opt == null || opt == 0) return;

    if (opt == 1) {
      final title = readTextSafe('Expense description: ', maxLength: 60);
      if (title.isEmpty) continue;
      for (int i = 0; i < categories.length; i++) {
        stdout.writeln('  [${i + 1}] ${categories[i]}');
      }
      final cIdx = readIntInRange('Category [1-${categories.length}]: ',
          min: 1, max: categories.length, defaultValue: 1);
      if (cIdx == null) continue;
      final amt = readDoubleInRange('Amount (₹) [1-10000000]: ',
          min: 1, max: 10000000);
      if (amt == null) continue;
      store.addExpense(title, categories[cIdx - 1], amt);
      stdout.writeln('Expense saved.');
    } else if (opt == 2) {
      for (int i = 0; i < presets.length; i++) {
        stdout.writeln('  [${i + 1}] ${presets[i].$1} (${presets[i].$2})');
      }
      final pIdx = readIntInRange('Preset [1-${presets.length}]: ',
          min: 1, max: presets.length);
      if (pIdx == null) continue;
      final amt = readDoubleInRange('Amount (₹) [1-10000000]: ',
          min: 1, max: 10000000);
      if (amt == null) continue;
      store.addExpense(presets[pIdx - 1].$1, presets[pIdx - 1].$2, amt);
      stdout.writeln('Preset expense saved.');
    } else if (opt == 3 && store.expenses.isNotEmpty) {
      final idx = readIntInRange(
          'Expense # to delete [1-${store.expenses.length}]: ',
          min: 1,
          max: store.expenses.length);
      if (idx != null && store.deleteExpense(idx - 1)) {
        stdout.writeln('Deleted.');
      }
    }
  }
}

// ============================================================================
// 7. P&L HISAB & DAY-END CASH CLOSING
// ============================================================================
void _runPnlMenu(CliCafeStore store) {
  var todayOnly = true;
  while (true) {
    _printPnlSummary(store, todayOnly: todayOnly);
    stdout.writeln(
        '  [1] Toggle Today/All-Time   [2] Day-End Cash Closing   [3] Void Bill   [4] Export CSV   [0] Back');
    final opt = readIntInRange('Option [0-4]: ', min: 0, max: 4);
    if (opt == null || opt == 0) return;

    if (opt == 1) {
      todayOnly = !todayOnly;
    } else if (opt == 2) {
      final opening = readDoubleInRange('Opening Cash in Drawer (₹) [0-1000000]: ',
          min: 0, max: 1000000, defaultValue: 0) ?? 0;
      final cashSales = store.paymentTotal('Cash', todayOnly: true);
      final todayExp = store.totalExpenses(todayOnly: true);
      final expected = opening + cashSales - todayExp;
      stdout.writeln('  Today Cash Sales : +${formatInr(cashSales)}');
      stdout.writeln('  Today Expenses   : -${formatInr(todayExp)}');
      stdout.writeln('  EXPECTED CASH    :  ${formatInr(expected)}');
      final lastCalc = store.cashSnapshots.isNotEmpty
          ? store.cashSnapshots.first.totalAmount.toDouble()
          : null;
      final actual = readDoubleInRange(
        'Actual Cash Counted${lastCalc != null ? " (Enter=${lastCalc.toStringAsFixed(0)} from Calc)" : ""}: ',
        min: 0,
        max: 10000000,
        defaultValue: lastCalc,
      );
      if (actual != null) {
        final diff = actual - expected;
        stdout.writeln(diff == 0
            ? '  >>> DRAWER MATCHED PERFECTLY! <<<'
            : diff > 0
                ? '  >>> EXCESS CASH: +${formatInr(diff)} <<<'
                : '  >>> CASH SHORT: -${formatInr(diff.abs())} <<<');
      }
    } else if (opt == 3 && store.completedBills.isNotEmpty) {
      for (int i = 0; i < store.completedBills.length && i < 15; i++) {
        final b = store.completedBills[i];
        stdout.writeln(
            '  [${i + 1}] ${b.id} | ${b.tableName} | ${formatInr(b.totalAmount)} (${b.paymentMode})');
      }
      final idx = readIntInRange(
          'Bill # to Void [1-${store.completedBills.length}]: ',
          min: 1,
          max: store.completedBills.length);
      if (idx != null && store.voidBill(idx - 1)) {
        stdout.writeln('Bill voided and stock restored.');
      }
    } else if (opt == 4) {
      final path = 'baithak_pnl_${todayOnly ? "today" : "all"}.csv';
      try {
        File(path).writeAsStringSync(store.exportBillsCsv(todayOnly: todayOnly));
        stdout.writeln('CSV saved to: ${File(path).absolute.path}');
      } catch (e) {
        stdout.writeln('Failed to write CSV: $e');
      }
    }
  }
}

void _printPnlSummary(CliCafeStore store, {required bool todayOnly}) {
  printHeader('CAFE P&L HISAB (${todayOnly ? "TODAY" : "ALL TIME"})');
  final rev = store.totalRevenue(todayOnly: todayOnly);
  final cost = store.totalMakingCost(todayOnly: todayOnly);
  final gross = store.grossProfit(todayOnly: todayOnly);
  final exp = store.totalExpenses(todayOnly: todayOnly);
  final net = store.netProfit(todayOnly: todayOnly);
  final cust = store.totalCustomers(todayOnly: todayOnly);
  final sold = store.totalProductsSold(todayOnly: todayOnly);
  final bills = store.billsFor(todayOnly: todayOnly);

  stdout.writeln('  Total Sales     : ${formatInr(rev)} (${bills.length} Bills)');
  stdout.writeln('  Making Cost     : ${formatInr(cost)}');
  stdout.writeln('  Gross Profit    : ${formatInr(gross)}');
  stdout.writeln('  Expenses        : ${formatInr(exp)}');
  stdout.writeln('  NET ${net >= 0 ? "PROFIT" : "LOSS "}      : ${formatInr(net)}');
  printDivider();
  stdout.writeln('  Customers Visited: $cust  |  Products Sold: $sold');
  stdout.writeln(
      '  Payment Split    : Cash ${formatInr(store.paymentTotal("Cash", todayOnly: todayOnly))} | UPI ${formatInr(store.paymentTotal("UPI", todayOnly: todayOnly))} | Card ${formatInr(store.paymentTotal("Card", todayOnly: todayOnly))}');

  final prod = store.productBreakdown(todayOnly: todayOnly);
  if (prod.isNotEmpty) {
    printDivider();
    stdout.writeln('  Product-Wise Sales:');
    prod.forEach((name, stat) {
      stdout.writeln(
          '   • $name: ${stat.qty} sold | Rev ${formatInr(stat.revenue)} | Profit ${formatInr(stat.profit)}');
    });
  }
}

// ============================================================================
// 8. MENU, INVENTORY & OFFLINE BACKUP / RESTORE
// ============================================================================
void _runMenuAndInventory(CliCafeStore store) {
  while (true) {
    printHeader('MENU, INVENTORY & OFFLINE BACKUP');
    stdout.writeln('  [1] Toggle Dish In-Stock / Out-of-Stock');
    stdout.writeln('  [2] Edit Dish Making Cost / Selling Price');
    stdout.writeln('  [3] Add New Dish');
    stdout.writeln('  [4] View & Adjust Raw Material Stock');
    stdout.writeln('  [5] Export Offline Backup JSON');
    stdout.writeln('  [6] Restore Backup JSON from File');
    stdout.writeln('  [7] Change 4-Digit Owner PIN');
    stdout.writeln('  [0] Back');

    final opt = readIntInRange('Option [0-7]: ', min: 0, max: 7);
    if (opt == null || opt == 0) return;

    if (opt == 1) {
      for (int i = 0; i < store.menuItems.length; i++) {
        final m = store.menuItems[i];
        stdout.writeln('  [${i + 1}] ${m.name} — ${m.isAvailable ? "IN STOCK" : "OUT OF STOCK"}');
      }
      final idx = readIntInRange('Dish # [1-${store.menuItems.length}]: ',
          min: 1, max: store.menuItems.length);
      if (idx != null) {
        store.menuItems[idx - 1].isAvailable = !store.menuItems[idx - 1].isAvailable;
        store.save();
      }
    } else if (opt == 2) {
      for (int i = 0; i < store.menuItems.length; i++) {
        final m = store.menuItems[i];
        stdout.writeln(
            '  [${i + 1}] ${m.name} (Cost ${formatInr(m.makingCost)}, Sell ${formatInr(m.sellingPrice)})');
      }
      final idx = readIntInRange('Dish # [1-${store.menuItems.length}]: ',
          min: 1, max: store.menuItems.length);
      if (idx != null) {
        final m = store.menuItems[idx - 1];
        final cost = readDoubleInRange('New Making Cost [0-100000]: ',
            min: 0, max: 100000, defaultValue: m.makingCost);
        final sell = readDoubleInRange('New Selling Price [1-100000]: ',
            min: 1, max: 100000, defaultValue: m.sellingPrice);
        if (cost != null && sell != null) {
          m.makingCost = cost;
          m.sellingPrice = sell;
          store.save();
          stdout.writeln('Updated ${m.name}.');
        }
      }
    } else if (opt == 3) {
      final name = readTextSafe('New Dish Name: ', maxLength: 60);
      if (name.isEmpty) continue;
      final cat = readTextSafe('Category (Enter="Surti Fusion Bites"): ',
          defaultValue: 'Surti Fusion Bites');
      final cost = readDoubleInRange('Making Cost (₹) [0-100000]: ',
          min: 0, max: 100000) ?? 0;
      final sell = readDoubleInRange('Selling Price (₹) [1-100000]: ',
          min: 1, max: 100000);
      if (sell == null) continue;
      final jain = readTextSafe('Jain available? (y/N): ').toLowerCase() == 'y';
      store.menuItems.add(
        CliMenuItem(
          id: 'm_${DateTime.now().millisecondsSinceEpoch}',
          name: name,
          gujaratiName: name,
          category: cat,
          makingCost: cost,
          sellingPrice: sell,
          isJainAvailable: jain,
          recipeEn: '',
          recipeGu: '',
        ),
      );
      store.save();
      stdout.writeln('Added $name.');
    } else if (opt == 4) {
      for (int i = 0; i < store.inventoryItems.length; i++) {
        final inv = store.inventoryItems[i];
        stdout.writeln(
            '  [${i + 1}] ${inv.name}: ${inv.currentStock.toStringAsFixed(1)} ${inv.unit}${inv.isLowStock ? " [LOW!]" : ""}');
      }
      final idx = readIntInRange('Stock # to edit [1-${store.inventoryItems.length}]: ',
          min: 1, max: store.inventoryItems.length);
      if (idx != null) {
        final inv = store.inventoryItems[idx - 1];
        final val = readDoubleInRange(
          'Set stock for ${inv.name} (${inv.unit}) [0-100000]: ',
          min: 0,
          max: 100000,
          defaultValue: inv.currentStock,
        );
        if (val != null) {
          inv.currentStock = val;
          store.save();
        }
      }
    } else if (opt == 5) {
      _runBackupCli(store);
    } else if (opt == 6) {
      final path = readTextSafe('Enter backup JSON file path (Enter=latest Desktop backup): ',
          maxLength: 250);
      _runRestoreCli(store, customPath: path.isEmpty ? null : path);
    } else if (opt == 7) {
      final p = readTextSafe('Enter new 4-digit PIN: ', maxLength: 4);
      if (p.length == 4 && int.tryParse(p) != null) {
        store.ownerPin = p;
        store.save();
        stdout.writeln('Owner PIN updated.');
      } else {
        stdout.writeln('Invalid PIN. Must be 4 digits.');
      }
    }
  }
}

// ============================================================================
// 9. DIRECT MULTI-PLATFORM INSTALLER & CLI BACKUP / RESTORE
// ============================================================================
String _defaultBackupPath() {
  final home = Platform.environment['HOME'] ??
      Platform.environment['USERPROFILE'] ??
      Directory.current.path;
  final sep = Platform.pathSeparator;
  final desktop = Directory('$home${sep}Desktop');
  final stamp =
      DateTime.now().toIso8601String().substring(0, 10).replaceAll('-', '');
  final dirPath = desktop.existsSync() ? desktop.path : Directory.current.path;
  return '$dirPath${sep}Baithak_Backup_$stamp.json';
}

void _runBackupCli(CliCafeStore store, {String? customPath}) {
  final path = (customPath == null || customPath.trim().isEmpty)
      ? _defaultBackupPath()
      : customPath.trim();
  try {
    final file = File(path);
    if (!file.parent.existsSync()) {
      file.parent.createSync(recursive: true);
    }
    file.writeAsStringSync(store.exportToJsonString());
    stdout.writeln('Backup saved successfully: ${file.absolute.path}');
  } catch (e) {
    stdout.writeln('Backup failed: $e');
  }
}

void _runRestoreCli(CliCafeStore store, {String? customPath}) {
  var path = customPath?.trim() ?? '';
  if (path.isEmpty) {
    final home = Platform.environment['HOME'] ??
        Platform.environment['USERPROFILE'] ??
        '';
    final sep = Platform.pathSeparator;
    final desktop = Directory('$home${sep}Desktop');
    if (desktop.existsSync()) {
      final backups = desktop
          .listSync()
          .whereType<File>()
          .where((f) =>
              f.path.endsWith('.json') && f.path.contains('Baithak_Backup_'))
          .toList()
        ..sort((a, b) => b.path.compareTo(a.path));
      if (backups.isNotEmpty) {
        path = backups.first.path;
      }
    }
  }
  if (path.isEmpty) {
    stdout.writeln('Usage: baithak_cli restore <backup_file.json>');
    return;
  }
  try {
    final ok = store.importFromJsonString(File(path).readAsStringSync());
    stdout.writeln(ok
        ? 'Backup restored successfully from: $path'
        : 'Invalid backup JSON in: $path');
  } catch (e) {
    stdout.writeln('Could not restore file "$path": $e');
  }
}

String? _findPosProjectDir() {
  final sep = Platform.pathSeparator;
  final home = Platform.environment['HOME'] ??
      Platform.environment['USERPROFILE'] ??
      '';
  final candidates = [
    '${Directory.current.path}${sep}baithak_brews_pos',
    '${Directory.current.parent.path}${sep}baithak_brews_pos',
    if (home.isNotEmpty) '$home${sep}Desktop${sep}cafe_planner${sep}baithak_brews_pos',
  ];
  for (final c in candidates) {
    if (File('$c${sep}pubspec.yaml').existsSync()) return c;
  }
  return null;
}

String _findFlutterBin() {
  final home = Platform.environment['HOME'] ??
      Platform.environment['USERPROFILE'] ??
      '';
  final sep = Platform.pathSeparator;
  final localMac = '$home${sep}flutter${sep}bin${sep}flutter';
  if (!Platform.isWindows && File(localMac).existsSync()) return localMac;
  return Platform.isWindows ? 'flutter.bat' : 'flutter';
}

void _runProcessLive(String exe, List<String> args, String workingDir) {
  stdout.writeln('> $exe ${args.join(' ')}');
  final res = Process.runSync(
    exe,
    args,
    workingDirectory: workingDir,
    runInShell: true,
  );
  if (res.stdout.toString().trim().isNotEmpty) stdout.writeln(res.stdout);
  if (res.stderr.toString().trim().isNotEmpty) stdout.writeln(res.stderr);
  stdout.writeln('Exit code: ${res.exitCode}');
}

void _runInstallerMenu() {
  while (true) {
    printHeader('DIRECT INSTALLER (Android / iOS / Windows / macOS)');
    stdout.writeln('  [1] Install on Connected Android Phone (APK + ADB)');
    stdout.writeln('  [2] Install on Connected iPhone / iPad (iOS)');
    stdout.writeln('  [3] Install on This Mac Desktop (.app)');
    stdout.writeln('  [4] Build & Install on Windows (Setup.exe / Desktop)');
    stdout.writeln('  [5] Run ALL Available Targets for This Machine');
    stdout.writeln('  [0] Back');

    final opt = readIntInRange('Select [0-5]: ', min: 0, max: 5);
    if (opt == null || opt == 0) return;
    const targets = ['android', 'ios', 'macos', 'windows', 'all'];
    _runDirectInstall(targets[opt - 1]);
  }
}

void _runDirectInstall(String target) {
  final posDir = _findPosProjectDir();
  if (posDir == null) {
    stdout.writeln('Could not locate baithak_brews_pos folder.');
    return;
  }
  final flutter = _findFlutterBin();
  final sep = Platform.pathSeparator;
  final home = Platform.environment['HOME'] ??
      Platform.environment['USERPROFILE'] ??
      '';

  if (target == 'android' || target == 'all') {
    printHeader('INSTALLING ON ANDROID');
    _runProcessLive(flutter, ['build', 'apk', '--release'], posDir);
    _runProcessLive(flutter, ['install', '--release'], posDir);
  }

  if (target == 'ios' || target == 'all') {
    printHeader('INSTALLING ON iOS (iPhone / iPad)');
    if (!Platform.isMacOS) {
      stdout.writeln('Skipping iOS: iOS install requires macOS + Xcode.');
    } else {
      _runProcessLive(flutter, ['install', '--release'], posDir);
    }
  }

  if (target == 'macos' || (target == 'all' && Platform.isMacOS)) {
    printHeader('INSTALLING ON macOS DESKTOP');
    if (!Platform.isMacOS) {
      stdout.writeln('Skipping macOS: requires macOS.');
    } else {
      _runProcessLive(flutter, ['build', 'macos', '--release'], posDir);
      final builtApp =
          '$posDir${sep}build${sep}macos${sep}Build${sep}Products${sep}Release${sep}baithak_brews_pos.app';
      final desktopApp = '$home${sep}Desktop${sep}Baithak & Brews POS.app';
      if (Directory(builtApp).existsSync()) {
        _runProcessLive('rm', ['-rf', desktopApp], posDir);
        _runProcessLive('cp', ['-R', builtApp, desktopApp], posDir);
        stdout.writeln('Installed to Desktop: $desktopApp');
      }
    }
  }

  if (target == 'windows' || (target == 'all' && Platform.isWindows)) {
    printHeader('INSTALLING ON WINDOWS');
    if (!Platform.isWindows) {
      stdout.writeln(
          'Note: Windows .exe / Setup.exe cannot be compiled on macOS/Linux.\n'
          'Run "baithak_cli install windows" on a Windows PC, OR run GitHub Action\n'
          '"0. Build & Install All Platforms" to download Baithak_and_Brews_POS_Windows_Setup.exe!');
    } else {
      _runProcessLive(flutter, ['build', 'windows', '--release'], posDir);
      final releaseDir =
          '$posDir${sep}build${sep}windows${sep}x64${sep}runner${sep}Release';
      final desktopFolder = '$home${sep}Desktop${sep}Baithak & Brews POS';
      _runProcessLive(
          'xcopy', ['/E', '/I', '/Y', releaseDir, desktopFolder], posDir);
      // Also run Inno Setup if installed
      _runProcessLive(
          'iscc', ['windows${sep}installer${sep}baithak_setup.iss'], posDir);
      stdout.writeln('Installed on Windows Desktop: $desktopFolder');
    }
  }
}

