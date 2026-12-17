import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:printing/printing.dart';
import '../services/bill_pdf_service.dart';
import '../state/cafe_store.dart';
import '../utils/app_strings.dart';

class PnlDashboardScreen extends StatefulWidget {
  final CafeStore store;
  const PnlDashboardScreen({super.key, required this.store});

  @override
  State<PnlDashboardScreen> createState() => _PnlDashboardScreenState();
}

class _PnlDashboardScreenState extends State<PnlDashboardScreen> {
  bool _todayOnly = true;

  @override
  Widget build(BuildContext context) {
    final gu = widget.store.isGujarati;
    final revenue = widget.store.totalRevenue(todayOnly: _todayOnly);
    final makingCost = widget.store.totalMakingCost(todayOnly: _todayOnly);
    final grossProfit = widget.store.grossProfit(todayOnly: _todayOnly);
    final expenses = widget.store.totalExpenses(todayOnly: _todayOnly);
    final netProfit = widget.store.netProfit(todayOnly: _todayOnly);
    final customers = widget.store.totalCustomers(todayOnly: _todayOnly);
    final productsSold = widget.store.totalProductsSold(todayOnly: _todayOnly);
    final bills = widget.store.billsFor(todayOnly: _todayOnly);
    final breakdown = widget.store.productBreakdown(todayOnly: _todayOnly);

    final isProfit = netProfit >= 0;

    void exportCsv() {
      final csv = widget.store.exportBillsCsv(todayOnly: _todayOnly);
      Clipboard.setData(ClipboardData(text: csv));
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('CSV Report copied! Paste in Excel / Google Sheets.')),
      );
    }

    final shortcuts = <ShortcutActivator, VoidCallback>{
      const SingleActivator(LogicalKeyboardKey.keyT, control: true): () =>
          setState(() => _todayOnly = !_todayOnly),
      const SingleActivator(LogicalKeyboardKey.keyT, meta: true): () =>
          setState(() => _todayOnly = !_todayOnly),
      const SingleActivator(LogicalKeyboardKey.f6): exportCsv,
      const SingleActivator(LogicalKeyboardKey.keyD, control: true): exportCsv,
      const SingleActivator(LogicalKeyboardKey.keyD, meta: true): exportCsv,
      const SingleActivator(LogicalKeyboardKey.f7): _showCashClosingDialog,
      const SingleActivator(LogicalKeyboardKey.keyW, control: true):
          _showCashClosingDialog,
      const SingleActivator(LogicalKeyboardKey.keyW, meta: true):
          _showCashClosingDialog,
    };

    return CallbackShortcuts(
      bindings: shortcuts,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                AppStrings.t('Cafe Hisab & P&L', 'કેફે હિસાબ અને નફો-નુકસાન', gu),
                style:
                    const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              Row(
                children: [
                  IconButton(
                    tooltip: 'Day-End Cash Closing (F7 / Ctrl+W)',
                    icon: const Icon(Icons.point_of_sale,
                        color: Color(0xFFC65D3B)),
                    onPressed: _showCashClosingDialog,
                  ),
                  IconButton(
                    tooltip: 'Export CSV Report (F6 / Ctrl+D)',
                    icon: const Icon(Icons.download, color: Color(0xFF3B2314)),
                    onPressed: exportCsv,
                  ),
                  SegmentedButton<bool>(
                    segments: [
                      ButtonSegment(
                          value: true,
                          label: Text(AppStrings.t('Today', 'આજનો', gu))),
                      ButtonSegment(
                          value: false,
                          label: Text(AppStrings.t('All Time', 'કુલ', gu))),
                    ],
                  selected: {_todayOnly},
                  onSelectionChanged: (s) =>
                      setState(() => _todayOnly = s.first),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 14),

        // Net Profit / Loss Banner
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: isProfit
                ? const Color(0xFF2D6A4F)
                : const Color(0xFFB91C1C),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isProfit
                        ? AppStrings.t('NET PROFIT (After Expenses)',
                            'ચોખ્ખો નફો (ખર્ચ બાદ)', gu)
                        : AppStrings.t('NET LOSS (After Expenses)',
                            'ચોખ્ખું નુકસાન (ખર્ચ બાદ)', gu),
                    style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 12,
                        fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '₹${netProfit.toStringAsFixed(0)}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 28,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ],
              ),
              Icon(
                isProfit ? Icons.trending_up : Icons.trending_down,
                color: Colors.white,
                size: 40,
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // KPI Grid
        GridView.count(
          crossAxisCount: MediaQuery.of(context).size.width >= 700 ? 4 : 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisSpacing: 10,
          mainAxisSpacing: 10,
          childAspectRatio: 1.75,
          children: [
            _kpiCard(AppStrings.t('Total Sales', 'કુલ વેચાણ', gu),
                '₹${revenue.toStringAsFixed(0)}',
                Icons.currency_rupee, const Color(0xFF3B2314)),
            _kpiCard(AppStrings.t('Making Cost (COGS)', 'બનાવવાનો ખર્ચ', gu),
                '₹${makingCost.toStringAsFixed(0)}',
                Icons.soup_kitchen, const Color(0xFF6B5344)),
            _kpiCard(AppStrings.t('Gross Profit', 'ગ્રોસ નફો', gu),
                '₹${grossProfit.toStringAsFixed(0)}',
                Icons.account_balance_wallet, const Color(0xFF2D6A4F)),
            _kpiCard(AppStrings.t('Expenses', 'ખર્ચ', gu),
                '₹${expenses.toStringAsFixed(0)}',
                Icons.payments, const Color(0xFFC65D3B)),
            _kpiCard(AppStrings.t('Total Customers', 'કુલ ગ્રાહકો', gu),
                '$customers', Icons.people, const Color(0xFF1D4ED8)),
            _kpiCard(AppStrings.t('Products Sold', 'વેચાયેલી આઈટમ', gu),
                '$productsSold', Icons.local_cafe, const Color(0xFFD99B26)),
            _kpiCard(AppStrings.t('Total Bills', 'કુલ બિલ', gu),
                '${bills.length}', Icons.receipt, const Color(0xFF4B5563)),
            _kpiCard(
              AppStrings.t('Avg Bill Value', 'સરેરાશ બિલ', gu),
              bills.isEmpty
                  ? '₹0'
                  : '₹${(revenue / bills.length).toStringAsFixed(0)}',
              Icons.analytics,
              const Color(0xFF7C3AED),
            ),
          ],
        ),
        const SizedBox(height: 16),

        // Payment Mode Split
        Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _payBadge(
                    AppStrings.t('Cash', 'રોકડ', gu),
                    widget.store.paymentTotal('Cash', todayOnly: _todayOnly),
                    const Color(0xFF2D6A4F)),
                _payBadge(
                    'UPI',
                    widget.store.paymentTotal('UPI', todayOnly: _todayOnly),
                    const Color(0xFF1D4ED8)),
                _payBadge(
                    AppStrings.t('Card', 'કાર્ડ', gu),
                    widget.store.paymentTotal('Card', todayOnly: _todayOnly),
                    const Color(0xFF7C3AED)),
              ],
            ),
          ),
        ),
        const SizedBox(height: 20),

        // Product-Wise Sales Report
        Text(
          AppStrings.t('Product-Wise Sales (Kitni Products Biki)',
              'આઈટમ મુજબ વેચાણ', gu),
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        if (breakdown.isEmpty)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Center(
                child: Text(
                    AppStrings.t(
                        'No sales recorded yet.', 'હજુ કોઈ વેચાણ નથી.', gu),
                    style: const TextStyle(color: Colors.grey)),
              ),
            ),
          )
        else
          Card(
            child: Column(
              children: breakdown.map((stat) {
                return ListTile(
                  dense: true,
                  title: Text(stat.name,
                      style: const TextStyle(fontWeight: FontWeight.w600)),
                  subtitle: Text(
                      '${AppStrings.t('Sold', 'વેચાણ', gu)}: ${stat.quantity} • ${AppStrings.t('Profit', 'નફો', gu)}: ₹${stat.profit.toStringAsFixed(0)}'),
                  trailing: Text(
                    '₹${stat.revenue.toStringAsFixed(0)}',
                    style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                        color: Color(0xFF3B2314)),
                  ),
                );
              }).toList(),
            ),
          ),

        const SizedBox(height: 20),
        Text(
          AppStrings.t('Recent Table Bills', 'તાજેતરના બિલ', gu),
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        if (bills.isEmpty)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Center(
                child: Text(
                    AppStrings.t(
                        'No bills settled yet.', 'હજુ કોઈ બિલ નથી.', gu),
                    style: const TextStyle(color: Colors.grey)),
              ),
            ),
          )
        else
          ...bills.take(20).map((b) {
            final dt = DateFormat('dd MMM, hh:mm a').format(b.timestamp);
            return Card(
              margin: const EdgeInsets.only(bottom: 8),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: const Color(0xFFF6EFE6),
                  child: Text(
                    b.tableName.replaceAll('Table ', 'T'),
                    style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                        color: Color(0xFF3B2314)),
                  ),
                ),
                title: Text(
                    '${b.id} • ${b.tableName} • ${b.customerCount}G (${b.paymentMode})',
                    style: const TextStyle(fontWeight: FontWeight.w600)),
                subtitle: Text('$dt • ${b.totalProductsCount} items',
                    style: const TextStyle(fontSize: 12)),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '₹${b.totalAmount.toStringAsFixed(0)}',
                      style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                          color: Color(0xFF2D6A4F)),
                    ),
                    IconButton(
                      tooltip: 'View / Print Bill PDF',
                      icon: const Icon(Icons.picture_as_pdf,
                          color: Color(0xFFC65D3B), size: 20),
                      onPressed: () async {
                        final pdf = await BillPdfService.generateAndSave(b);
                        await Printing.layoutPdf(
                          name: '${b.id}.pdf',
                          onLayout: (_) async => pdf.bytes,
                        );
                      },
                    ),
                    IconButton(
                      tooltip: 'Void / Cancel Bill',
                      icon: const Icon(Icons.delete_outline,
                          color: Colors.redAccent, size: 20),
                      onPressed: () {
                        showDialog(
                          context: context,
                          builder: (ctx) => AlertDialog(
                            title: Text('Void ${b.id}?'),
                            content: const Text(
                                'This deletes the bill from P&L and restores stock.'),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(ctx),
                                child: const Text('Keep'),
                              ),
                              ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.red,
                                  foregroundColor: Colors.white,
                                ),
                                onPressed: () {
                                  widget.store.voidBill(b.id);
                                  Navigator.pop(ctx);
                                },
                                child: const Text('Void Bill'),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            );
          }),
      ],
    ),
    );
  }

  Widget _payBadge(String label, double amount, Color color) {
    return Column(
      children: [
        Text(label,
            style: TextStyle(fontSize: 12, color: Colors.grey[700])),
        const SizedBox(height: 2),
        Text(
          '₹${amount.toStringAsFixed(0)}',
          style: TextStyle(
              fontSize: 16, fontWeight: FontWeight.bold, color: color),
        ),
      ],
    );
  }

  Widget _kpiCard(String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE5D7C8)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(title,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 12, color: Colors.grey[700])),
              ),
              Icon(icon, size: 18, color: color),
            ],
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  void _showCashClosingDialog() {
    double openingCash = 0;
    double actualCash = 0;
    final openCtrl = TextEditingController();
    final actualCtrl = TextEditingController();
    final cashSales = widget.store.todayCashSales();
    final todayExp = widget.store.totalExpenses(todayOnly: true);

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) {
          final expected = openingCash + cashSales - todayExp;
          final diff = actualCash - expected;
          return AlertDialog(
            title: const Text('Day-End Cash Drawer Closing'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextField(
                    controller: openCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Opening Cash in Drawer (₹)',
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                    onChanged: (v) => setDialogState(
                        () => openingCash = double.tryParse(v) ?? 0),
                  ),
                  const SizedBox(height: 10),
                  Text('Today Cash Sales: +₹${cashSales.toStringAsFixed(0)}'),
                  Text('Today Expenses: -₹${todayExp.toStringAsFixed(0)}'),
                  const Divider(),
                  Text(
                    'Expected Cash: ₹${expected.toStringAsFixed(0)}',
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: actualCtrl,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: 'Actual Cash Counted (₹)',
                      border: const OutlineInputBorder(),
                      isDense: true,
                      suffixIcon: widget.store.latestCashCountAmount != null
                          ? TextButton(
                              onPressed: () {
                                final last =
                                    widget.store.latestCashCountAmount!;
                                setDialogState(() {
                                  actualCash = last.toDouble();
                                  actualCtrl.text = last.toString();
                                });
                              },
                              child: const Text('Use Calc',
                                  style: TextStyle(fontSize: 11)),
                            )
                          : null,
                    ),
                    onChanged: (v) => setDialogState(
                        () => actualCash = double.tryParse(v) ?? 0),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    diff == 0
                        ? 'Drawer Matched Perfectly!'
                        : diff > 0
                            ? 'Excess Cash: +₹${diff.toStringAsFixed(0)}'
                            : 'Cash Short: -₹${diff.abs().toStringAsFixed(0)}',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: diff == 0
                          ? const Color(0xFF2D6A4F)
                          : diff > 0
                              ? Colors.blue
                              : Colors.red,
                    ),
                  ),
                ],
              ),
            ),
            actions: [
              ElevatedButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Close'),
              ),
            ],
          );
        },
      ),
    );
  }
}

