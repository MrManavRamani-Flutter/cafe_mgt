import 'dart:io';
import 'package:test/test.dart';
import '../lib/cli_store.dart';
import '../lib/safe_io.dart';
import '../lib/safe_math.dart';

void main() {
  test('fitText and wrapText never throw RangeError across extreme widths', () {
    expect(fitText('Baithak & Brews', -5), '');
    expect(fitText('Baithak & Brews', 0), '');
    expect(fitText('Baithak & Brews', 1), 'B');
    expect(fitText('Baithak & Brews', 2), 'Ba');
    expect(fitText('Baithak & Brews', 3), 'Bai');
    expect(fitText('Baithak & Brews', 6), 'Bai...');
    expect(fitText('', 10), '          ');

    final wrapped = wrapText('SuperLongWordWithoutAnySpacesAtAllToTestWrapping\n\nNext line', 10);
    expect(wrapped.isNotEmpty, isTrue);
    expect(wrapped.any((l) => l.length > 20), isFalse);
  });

  test('formatInr, amountToIndianWords & change breakdown handle all numeric bounds safely', () {
    expect(formatInr(0), '₹0');
    expect(formatInr(-450), '-₹450');
    expect(formatInr(125450), '₹1,25,450');
    expect(formatInr(double.nan), '₹0');
    expect(formatInr(double.infinity), '₹0');

    expect(amountToIndianWords(-5), 'Minus Five Rupees Only');
    expect(amountToIndianWords(0), 'Zero Rupees Only');
    expect(amountToIndianWords(1), 'One Rupee Only');
    expect(
      amountToIndianWords(999999999),
      'Ninety Nine Crore Ninety Nine Lakh Ninety Nine Thousand Nine Hundred Ninety Nine Rupees Only',
    );
    expect(
      amountToIndianWords(1000000000),
      contains('Exceeds 99 Crore'),
    );

    expect(suggestChangeBreakdown(-10), isEmpty);
    expect(suggestChangeBreakdown(0), isEmpty);
    final parts = suggestChangeBreakdown(1888);
    final total = parts.fold<int>(0, (s, e) => s + e.key * e.value);
    expect(total, 1888);
  });

  test('CliCafeStore guards all out-of-range indices, NaN discounts & corrupt JSON', () {
    final tempFile = '${Directory.systemTemp.path}/baithak_cli_test_${DateTime.now().millisecondsSinceEpoch}.json';
    final store = CliCafeStore(storagePath: tempFile);

    // Out-of-bounds guards
    expect(store.getTableByIndex(-1), isNull);
    expect(store.getTableByIndex(999), isNull);
    expect(store.transferTable(-1, 0), isFalse);
    expect(store.transferTable(0, 999), isFalse);
    expect(store.removeOrUpdateItem(0, -1, 5), isFalse);
    expect(store.voidBill(-1), isFalse);
    expect(store.voidBill(100), isFalse);
    expect(store.deleteExpense(-1), isFalse);
    expect(store.deleteExpense(100), isFalse);

    // Add item with extreme qty clamped & discount > subtotal clamped
    store.addItemToTable(0, store.menuItems.first, qty: 9999);
    expect(store.tables[0].items.first.quantity, 500);

    final bill = store.settleTable(
      0,
      'Split',
      discount: 99999999,
      splitCashAmount: 99999999,
    );
    expect(bill, isNotNull);
    expect(bill!.totalAmount, 0);
    expect(bill.cashAmount, 0);
    expect(bill.upiAmount, 0);

    // NaN expense clamped safely
    store.addExpense('Test', 'Misc', double.nan);
    expect(store.expenses.first.amount, 0);

    // Corrupt JSON handled gracefully
    expect(store.importFromJsonString('{bad json'), isFalse);

    // Valid round-trip
    final jsonStr = store.exportToJsonString();
    expect(store.importFromJsonString(jsonStr), isTrue);

    try {
      File(tempFile).deleteSync();
    } catch (_) {}
  });
}

