import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../state/cafe_store.dart';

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

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Cafe Hisab & P&L',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            SegmentedButton<bool>(
              segments: const [
                ButtonSegment(value: true, label: Text('Today')),
                ButtonSegment(value: false, label: Text('All Time')),
              ],
              selected: {_todayOnly},
              onSelectionChanged: (s) => setState(() => _todayOnly = s.first),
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
                        ? 'NET PROFIT (After Expenses)'
                        : 'NET LOSS (After Expenses)',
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
            _kpiCard('Total Sales', '₹${revenue.toStringAsFixed(0)}',
                Icons.currency_rupee, const Color(0xFF3B2314)),
            _kpiCard('Making Cost (COGS)', '₹${makingCost.toStringAsFixed(0)}',
                Icons.soup_kitchen, const Color(0xFF6B5344)),
            _kpiCard('Gross Profit', '₹${grossProfit.toStringAsFixed(0)}',
                Icons.account_balance_wallet, const Color(0xFF2D6A4F)),
            _kpiCard('Expenses', '₹${expenses.toStringAsFixed(0)}',
                Icons.payments, const Color(0xFFC65D3B)),
            _kpiCard('Total Customers', '$customers', Icons.people,
                const Color(0xFF1D4ED8)),
            _kpiCard('Products Sold', '$productsSold', Icons.local_cafe,
                const Color(0xFFD99B26)),
            _kpiCard('Total Bills', '${bills.length}', Icons.receipt,
                const Color(0xFF4B5563)),
            _kpiCard(
              'Avg Bill Value',
              bills.isEmpty
                  ? '₹0'
                  : '₹${(revenue / bills.length).toStringAsFixed(0)}',
              Icons.analytics,
              const Color(0xFF7C3AED),
            ),
          ],
        ),
        const SizedBox(height: 20),

        // Product-Wise Sales Report
        const Text(
          'Product-Wise Sales (Kitni Products Biki)',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        if (breakdown.isEmpty)
          const Card(
            child: Padding(
              padding: EdgeInsets.all(20),
              child: Center(
                child: Text('No sales recorded yet.',
                    style: TextStyle(color: Colors.grey)),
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
                      'Sold: ${stat.quantity} • Profit: ₹${stat.profit.toStringAsFixed(0)}'),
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
        const Text(
          'Recent Table Bills',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        if (bills.isEmpty)
          const Card(
            child: Padding(
              padding: EdgeInsets.all(20),
              child: Center(
                child: Text('No bills settled yet.',
                    style: TextStyle(color: Colors.grey)),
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
                    '${b.tableName} • ${b.customerCount} Guests (${b.paymentMode})',
                    style: const TextStyle(fontWeight: FontWeight.w600)),
                subtitle: Text('$dt • ${b.totalProductsCount} items',
                    style: const TextStyle(fontSize: 12)),
                trailing: Text(
                  '₹${b.totalAmount.toStringAsFixed(0)}',
                  style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                      color: Color(0xFF2D6A4F)),
                ),
              ),
            );
          }),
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
}

