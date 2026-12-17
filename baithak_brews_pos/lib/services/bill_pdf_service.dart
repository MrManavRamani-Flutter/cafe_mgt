import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import '../models/cafe_models.dart';
import '../utils/number_to_words.dart';

class GeneratedBillPdf {
  final Uint8List bytes;
  final String? savedPath;

  GeneratedBillPdf({required this.bytes, this.savedPath});
}

class BillPdfService {
  static String _rs(num val) => 'Rs. ${val.round()}';

  static Future<Uint8List> buildPdfBytes(CompletedBill bill) async {
    final doc = pw.Document();

    pw.MemoryImage? logoImg;
    try {
      final data = await rootBundle.load('assets/logo.jpg');
      logoImg = pw.MemoryImage(data.buffer.asUint8List());
    } catch (_) {}

    final dateStr = DateFormat('dd MMM yyyy, hh:mm a').format(bill.timestamp);
    final terracotta = PdfColor.fromHex('#C65D3B');
    final espresso = PdfColor.fromHex('#3B2314');
    final cream = PdfColor.fromHex('#FAF6F0');
    final border = PdfColor.fromHex('#DFCBB8');

    doc.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a5,
        margin: const pw.EdgeInsets.all(20),
        build: (context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.stretch,
            children: [
              // Brand Header
              pw.Container(
                padding: const pw.EdgeInsets.all(12),
                decoration: pw.BoxDecoration(
                  color: cream,
                  borderRadius: pw.BorderRadius.circular(8),
                  border: pw.Border.all(color: terracotta, width: 1.5),
                ),
                child: pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Row(
                      children: [
                        if (logoImg != null) ...[
                          pw.ClipRRect(
                            horizontalRadius: 6,
                            verticalRadius: 6,
                            child: pw.Image(logoImg, width: 42, height: 42),
                          ),
                          pw.SizedBox(width: 10),
                        ],
                        pw.Column(
                          crossAxisAlignment: pw.CrossAxisAlignment.start,
                          children: [
                            pw.Text(
                              'BAITHAK & BREWS',
                              style: pw.TextStyle(
                                fontSize: 16,
                                fontWeight: pw.FontWeight.bold,
                                color: espresso,
                              ),
                            ),
                            pw.Text(
                              'Surti Swad | Modern Mijaj | Surat',
                              style: pw.TextStyle(
                                fontSize: 9,
                                color: terracotta,
                                fontWeight: pw.FontWeight.bold,
                              ),
                            ),
                            pw.Text(
                              '100% Pure Veg | Jain Options Available',
                              style: const pw.TextStyle(fontSize: 8),
                            ),
                          ],
                        ),
                      ],
                    ),
                    pw.Container(
                      padding: const pw.EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                      decoration: pw.BoxDecoration(
                        color: espresso,
                        borderRadius: pw.BorderRadius.circular(4),
                      ),
                      child: pw.Text(
                        bill.id,
                        style: pw.TextStyle(
                          color: PdfColors.white,
                          fontWeight: pw.FontWeight.bold,
                          fontSize: 10,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              pw.SizedBox(height: 12),

              // Bill Metadata
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text(
                        'Table: ${bill.tableName} (${bill.customerCount} Guests)',
                        style: pw.TextStyle(
                            fontSize: 10, fontWeight: pw.FontWeight.bold),
                      ),
                      pw.Text('Date: $dateStr',
                          style: const pw.TextStyle(fontSize: 9)),
                    ],
                  ),
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.end,
                    children: [
                      pw.Text(
                        'Payment: ${bill.paymentMode}',
                        style: pw.TextStyle(
                            fontSize: 10, fontWeight: pw.FontWeight.bold),
                      ),
                      if (bill.paymentMode == 'Split')
                        pw.Text(
                          'Cash ${_rs(bill.cashAmount)} + UPI ${_rs(bill.upiAmount)}',
                          style: const pw.TextStyle(fontSize: 8.5),
                        ),
                    ],
                  ),
                ],
              ),
              pw.SizedBox(height: 10),

              // Items Table
              pw.TableHelper.fromTextArray(
                headerDecoration: pw.BoxDecoration(color: espresso),
                headerStyle: pw.TextStyle(
                  color: PdfColors.white,
                  fontWeight: pw.FontWeight.bold,
                  fontSize: 9,
                ),
                cellStyle: const pw.TextStyle(fontSize: 9),
                cellPadding: const pw.EdgeInsets.symmetric(
                    horizontal: 6, vertical: 5),
                border: pw.TableBorder.all(color: border, width: 0.6),
                headers: ['Item', 'Qty', 'Rate', 'Amount'],
                columnWidths: {
                  0: const pw.FlexColumnWidth(4),
                  1: const pw.FlexColumnWidth(1),
                  2: const pw.FlexColumnWidth(1.3),
                  3: const pw.FlexColumnWidth(1.5),
                },
                cellAlignments: {
                  0: pw.Alignment.centerLeft,
                  1: pw.Alignment.center,
                  2: pw.Alignment.centerRight,
                  3: pw.Alignment.centerRight,
                },
                data: bill.items.map((item) {
                  final note =
                      item.note.isNotEmpty ? ' [${item.note}]' : '';
                  return [
                    '${item.menuItem.name}$note',
                    '${item.quantity}',
                    _rs(item.menuItem.sellingPrice),
                    _rs(item.totalSelling),
                  ];
                }).toList(),
              ),
              pw.SizedBox(height: 10),

              // Totals Summary
              pw.Container(
                padding: const pw.EdgeInsets.all(10),
                decoration: pw.BoxDecoration(
                  color: cream,
                  borderRadius: pw.BorderRadius.circular(6),
                  border: pw.Border.all(color: border),
                ),
                child: pw.Column(
                  children: [
                    _summaryRow('Subtotal', _rs(bill.subtotal)),
                    if (bill.discount > 0)
                      _summaryRow('Discount', '-${_rs(bill.discount)}'),
                    if (bill.gstAmount > 0)
                      _summaryRow('GST (5%)', _rs(bill.gstAmount)),
                    pw.Divider(color: border),
                    pw.Row(
                      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                      children: [
                        pw.Text(
                          'GRAND TOTAL',
                          style: pw.TextStyle(
                            fontSize: 12,
                            fontWeight: pw.FontWeight.bold,
                            color: espresso,
                          ),
                        ),
                        pw.Text(
                          _rs(bill.totalAmount),
                          style: pw.TextStyle(
                            fontSize: 14,
                            fontWeight: pw.FontWeight.bold,
                            color: terracotta,
                          ),
                        ),
                      ],
                    ),
                    pw.SizedBox(height: 4),
                    pw.Align(
                      alignment: pw.Alignment.centerLeft,
                      child: pw.Text(
                        'In Words: ${amountToIndianWords(bill.totalAmount.round())}',
                        style: pw.TextStyle(
                          fontSize: 8.5,
                          fontStyle: pw.FontStyle.italic,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              pw.Spacer(),
              pw.Divider(color: border),
              pw.Center(
                child: pw.Text(
                  'Thank you for visiting Baithak & Brews! | Baithak Jamaviye!',
                  style: pw.TextStyle(
                    fontSize: 9,
                    fontWeight: pw.FontWeight.bold,
                    color: terracotta,
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );

    return doc.save();
  }

  static pw.Widget _summaryRow(String label, String value) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 1.5),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text(label, style: const pw.TextStyle(fontSize: 9.5)),
          pw.Text(value, style: const pw.TextStyle(fontSize: 9.5)),
        ],
      ),
    );
  }

  static Future<GeneratedBillPdf> generateAndSave(CompletedBill bill) async {
    final bytes = await buildPdfBytes(bill);
    String? savedPath;

    if (!kIsWeb) {
      try {
        final docsDir = await getApplicationDocumentsDirectory();
        final billsDir =
            Directory('${docsDir.path}${Platform.pathSeparator}Baithak_Bills');
        if (!await billsDir.exists()) {
          await billsDir.create(recursive: true);
        }
        final file =
            File('${billsDir.path}${Platform.pathSeparator}${bill.id}.pdf');
        await file.writeAsBytes(bytes);
        savedPath = file.path;
      } catch (_) {}
    }

    return GeneratedBillPdf(bytes: bytes, savedPath: savedPath);
  }
}

