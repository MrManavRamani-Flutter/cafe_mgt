import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:baithak_brews_pos/main.dart';
import 'package:baithak_brews_pos/services/bill_pdf_service.dart';
import 'package:baithak_brews_pos/state/cafe_store.dart';
import 'package:baithak_brews_pos/utils/app_strings.dart';
import 'package:baithak_brews_pos/utils/number_to_words.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('BaithakBrewsApp builds smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const BaithakBrewsApp());
    expect(find.byType(BaithakBrewsApp), findsOneWidget);
  });

  test('Indian rupee cheque words formatting', () {
    expect(amountToIndianWords(0), 'Zero Rupees Only');
    expect(amountToIndianWords(1), 'One Rupee Only');
    expect(
      amountToIndianWords(125450),
      'One Lakh Twenty Five Thousand Four Hundred Fifty Rupees Only',
    );
    expect(
      amountToIndianWords(125450, gujarati: true),
      'એક લાખ પચ્ચીસ હજાર ચાર સો પચાસ રૂપિયા પૂરા',
    );
    expect(AppStrings.tableName('Table 1', true), 'ટેબલ 1');
    expect(AppStrings.categoryName('Combos', true), 'કોમ્બો');
    expect(formatInr(125450), '₹1,25,450');
  });

  test('CafeStore table billing, stock deduction, void & backup', () async {
    final store = CafeStore();
    await store.loadData();

    final chai = store.menuItems.firstWhere((m) => m.id == 'm1');
    expect(store.menuItems.every((m) => m.imageAsset != null), isTrue);
    final initialKulhads =
        store.inventoryItems.firstWhere((i) => i.id == 'inv3').currentStock;

    store.addItemToTable('t1', chai);
    store.updateItemNote('t1', chai.id, 'Less Sugar');
    expect(store.selectedTable.items.first.note, 'Less Sugar');

    // Transfer t1 -> t2
    store.transferTable('t1', 't2');
    expect(store.tables.firstWhere((t) => t.id == 't1').isOccupied, isFalse);
    expect(store.tables.firstWhere((t) => t.id == 't2').isOccupied, isTrue);

    // Settle Split bill
    final bill = store.settleTableBill(
      't2',
      'Split',
      splitCashAmount: 20,
    );
    expect(bill, isNotNull);
    expect(bill!.cashAmount, 20);
    expect(bill.upiAmount, 15);

    // PDF Receipt bytes generation check
    final pdfBytes = await BillPdfService.buildPdfBytes(bill);
    expect(pdfBytes.isNotEmpty, isTrue);
    expect(ascii.decode(pdfBytes.take(5).toList()), '%PDF-');
    expect(
      store.inventoryItems.firstWhere((i) => i.id == 'inv3').currentStock,
      initialKulhads - 1,
    );

    // Backup & Restore roundtrip
    final backupJson = store.exportFullBackupJson();
    store.voidBill(bill.id);
    expect(store.completedBills, isEmpty);
    expect(
      store.inventoryItems.firstWhere((i) => i.id == 'inv3').currentStock,
      initialKulhads,
    );

    final restored = store.importFullBackupJson(backupJson);
    expect(restored, isTrue);
    expect(store.completedBills.length, 1);
  });
}
