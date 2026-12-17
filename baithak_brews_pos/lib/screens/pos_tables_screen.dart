import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../data/menu_catalog.dart';
import '../models/cafe_models.dart';
import '../state/cafe_store.dart';

class PosTablesScreen extends StatefulWidget {
  final CafeStore store;
  const PosTablesScreen({super.key, required this.store});

  @override
  State<PosTablesScreen> createState() => _PosTablesScreenState();
}

class _PosTablesScreenState extends State<PosTablesScreen> {
  String _selectedCategory = 'All';
  String _searchQuery = '';

  List<MenuItemModel> get _filteredMenu {
    return defaultMenuCatalog.where((item) {
      final matchesCat =
          _selectedCategory == 'All' || item.category == _selectedCategory;
      final matchesSearch = _searchQuery.isEmpty ||
          item.name.toLowerCase().contains(_searchQuery.toLowerCase());
      return matchesCat && matchesSearch;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.of(context).size.width >= 850;
    final table = widget.store.selectedTable;

    if (isWide) {
      return Row(
        children: [
          Expanded(
            flex: 6,
            child: Column(
              children: [
                _buildTableSelectorBar(),
                _buildCategoryAndSearchBar(),
                Expanded(child: _buildMenuGrid(crossAxisCount: 3)),
              ],
            ),
          ),
          const VerticalDivider(width: 1),
          SizedBox(
            width: 360,
            child: _buildBillPanel(table),
          ),
        ],
      );
    }

    // Mobile layout (Android / iPhone)
    return Column(
      children: [
        _buildTableSelectorBar(),
        _buildCategoryAndSearchBar(),
        Expanded(child: _buildMenuGrid(crossAxisCount: 2)),
        _buildMobileBottomBillBar(table),
      ],
    );
  }

  Widget _buildTableSelectorBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      color: const Color(0xFFF6EFE6),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: widget.store.tables.map((t) {
            final isSelected = t.id == widget.store.selectedTableId;
            return Padding(
              padding: const EdgeInsets.only(right: 8),
              child: InkWell(
                onTap: () => widget.store.selectTable(t.id),
                borderRadius: BorderRadius.circular(10),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? const Color(0xFF3B2314)
                        : t.isOccupied
                            ? const Color(0xFFC65D3B).withValues(alpha: 0.15)
                            : Colors.white,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: isSelected
                          ? const Color(0xFF3B2314)
                          : t.isOccupied
                              ? const Color(0xFFC65D3B)
                              : const Color(0xFFD8C5B4),
                      width: 1.5,
                    ),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        t.name,
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                          color: isSelected
                              ? Colors.white
                              : const Color(0xFF3B2314),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        t.isOccupied
                            ? '₹${t.currentTotal.toStringAsFixed(0)} • ${t.customerCount}P'
                            : 'Empty',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: isSelected
                              ? const Color(0xFFD99B26)
                              : t.isOccupied
                                  ? const Color(0xFFC65D3B)
                                  : Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildCategoryAndSearchBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
      child: Column(
        children: [
          TextField(
            decoration: InputDecoration(
              hintText: 'Search Chai, Coffee, Kulhad Pizza, Khakhra...',
              prefixIcon: const Icon(Icons.search, size: 20),
              isDense: true,
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(color: Color(0xFFE2D4C5)),
              ),
            ),
            onChanged: (v) => setState(() => _searchQuery = v),
          ),
          const SizedBox(height: 8),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: menuCategories.map((cat) {
                final selected = _selectedCategory == cat;
                return Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: ChoiceChip(
                    label: Text(cat, style: const TextStyle(fontSize: 12)),
                    selected: selected,
                    selectedColor: const Color(0xFFC65D3B),
                    labelStyle: TextStyle(
                      color: selected ? Colors.white : const Color(0xFF3B2314),
                      fontWeight: FontWeight.w600,
                    ),
                    onSelected: (_) => setState(() => _selectedCategory = cat),
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMenuGrid({required int crossAxisCount}) {
    final items = _filteredMenu;
    return GridView.builder(
      padding: const EdgeInsets.all(12),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: crossAxisCount,
        childAspectRatio: 1.35,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
      ),
      itemCount: items.length,
      itemBuilder: (context, index) {
        final item = items[index];
        return InkWell(
          onTap: () =>
              widget.store.addItemToTable(widget.store.selectedTableId, item),
          borderRadius: BorderRadius.circular(12),
          child: Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFE5D7C8)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.03),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        item.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                          color: Color(0xFF3B2314),
                        ),
                      ),
                    ),
                    if (item.isJainAvailable)
                      const Padding(
                        padding: EdgeInsets.only(left: 4),
                        child: Icon(Icons.circle,
                            color: Color(0xFF2D6A4F), size: 10),
                      ),
                  ],
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '₹${item.sellingPrice.toStringAsFixed(0)}',
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 15,
                        color: Color(0xFFC65D3B),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF6EFE6),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: const Text(
                        '+ Add',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF3B2314),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildBillPanel(CafeTable table) {
    return Container(
      color: Colors.white,
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            color: const Color(0xFF3B2314),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${table.name} — Active Bill',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${table.totalItemsCount} items',
                      style: const TextStyle(
                          color: Color(0xFFD99B26), fontSize: 12),
                    ),
                  ],
                ),
                Row(
                  children: [
                    const Icon(Icons.people, color: Colors.white70, size: 18),
                    IconButton(
                      icon: const Icon(Icons.remove_circle_outline,
                          color: Colors.white70, size: 20),
                      onPressed: () =>
                          widget.store.updateCustomerCount(table.id, -1),
                    ),
                    Text(
                      '${table.customerCount}',
                      style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 15),
                    ),
                    IconButton(
                      icon: const Icon(Icons.add_circle_outline,
                          color: Colors.white70, size: 20),
                      onPressed: () =>
                          widget.store.updateCustomerCount(table.id, 1),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            child: table.items.isEmpty
                ? const Center(
                    child: Text(
                      'Tap any menu item to add to bill',
                      style: TextStyle(color: Colors.grey),
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.all(12),
                    itemCount: table.items.length,
                    separatorBuilder: (_, __) => const Divider(height: 12),
                    itemBuilder: (context, idx) {
                      final orderItem = table.items[idx];
                      return Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  orderItem.menuItem.name,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                      fontSize: 13),
                                ),
                                Text(
                                  '₹${orderItem.menuItem.sellingPrice.toStringAsFixed(0)} × ${orderItem.quantity}',
                                  style: TextStyle(
                                      fontSize: 12, color: Colors.grey[600]),
                                ),
                              ],
                            ),
                          ),
                          Row(
                            children: [
                              IconButton(
                                icon: const Icon(Icons.remove_circle,
                                    color: Color(0xFFC65D3B), size: 22),
                                onPressed: () => widget.store.updateItemQuantity(
                                    table.id, orderItem.menuItem.id, -1),
                              ),
                              Text(
                                '${orderItem.quantity}',
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold),
                              ),
                              IconButton(
                                icon: const Icon(Icons.add_circle,
                                    color: Color(0xFF2D6A4F), size: 22),
                                onPressed: () => widget.store.updateItemQuantity(
                                    table.id, orderItem.menuItem.id, 1),
                              ),
                            ],
                          ),
                          SizedBox(
                            width: 55,
                            child: Text(
                              '₹${orderItem.totalSelling.toStringAsFixed(0)}',
                              textAlign: TextAlign.right,
                              style:
                                  const TextStyle(fontWeight: FontWeight.bold),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
          ),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: const BoxDecoration(
              color: Color(0xFFF6EFE6),
              border: Border(top: BorderSide(color: Color(0xFFE0D2C3))),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Grand Total',
                        style: TextStyle(
                            fontSize: 16, fontWeight: FontWeight.bold)),
                    Text(
                      '₹${table.currentTotal.toStringAsFixed(0)}',
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w900,
                        color: Color(0xFF3B2314),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: table.items.isEmpty
                            ? null
                            : () => widget.store.clearTable(table.id),
                        child: const Text('Clear'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      flex: 2,
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF2D6A4F),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                        onPressed: table.items.isEmpty
                            ? null
                            : () => _showSettleDialog(table),
                        icon: const Icon(Icons.receipt_long),
                        label: const Text('Settle & Bill'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMobileBottomBillBar(CafeTable table) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      color: const Color(0xFF3B2314),
      child: SafeArea(
        top: false,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '${table.name} (${table.customerCount} Guests)',
                  style: const TextStyle(color: Colors.white70, fontSize: 12),
                ),
                Text(
                  '₹${table.currentTotal.toStringAsFixed(0)} • ${table.totalItemsCount} items',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFC65D3B),
                foregroundColor: Colors.white,
              ),
              onPressed: () {
                showModalBottomSheet(
                  context: context,
                  isScrollControlled: true,
                  builder: (_) => SizedBox(
                    height: MediaQuery.of(context).size.height * 0.78,
                    child: AnimatedBuilder(
                      animation: widget.store,
                      builder: (_, __) =>
                          _buildBillPanel(widget.store.selectedTable),
                    ),
                  ),
                );
              },
              child: const Text('View & Settle Bill'),
            ),
          ],
        ),
      ),
    );
  }

  void _showSettleDialog(CafeTable table) {
    String paymentMode = 'UPI';
    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: Text('Settle ${table.name} Bill'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Total Amount: ₹${table.currentTotal.toStringAsFixed(0)}',
                style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFFC65D3B)),
              ),
              Text('Customers: ${table.customerCount}'),
              const SizedBox(height: 14),
              const Text('Payment Mode:',
                  style: TextStyle(fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: ['UPI', 'Cash', 'Card'].map((mode) {
                  return ChoiceChip(
                    label: Text(mode),
                    selected: paymentMode == mode,
                    onSelected: (_) => setDialogState(() => paymentMode = mode),
                  );
                }).toList(),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF2D6A4F),
                foregroundColor: Colors.white,
              ),
              onPressed: () {
                final bill =
                    widget.store.settleTableBill(table.id, paymentMode);
                Navigator.pop(ctx);
                if (bill != null && mounted) {
                  _showReceiptPreview(bill);
                }
              },
              child: const Text('Confirm & Save Bill'),
            ),
          ],
        ),
      ),
    );
  }

  void _showReceiptPreview(CompletedBill bill) {
    final timeStr = DateFormat('dd MMM yyyy, hh:mm a').format(bill.timestamp);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Baithak & Brews — Receipt',
            textAlign: TextAlign.center),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Bill ID: ${bill.id}',
                  style: const TextStyle(fontSize: 12)),
              Text('Table: ${bill.tableName} (${bill.customerCount} Guests)',
                  style: const TextStyle(fontSize: 12)),
              Text('Date: $timeStr', style: const TextStyle(fontSize: 12)),
              Text('Paid via: ${bill.paymentMode}',
                  style: const TextStyle(fontSize: 12)),
              const Divider(),
              ...bill.items.map((i) => Padding(
                    padding: const EdgeInsets.symmetric(vertical: 2),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                            child: Text('${i.menuItem.name} ×${i.quantity}',
                                style: const TextStyle(fontSize: 12))),
                        Text('₹${i.totalSelling.toStringAsFixed(0)}',
                            style: const TextStyle(
                                fontSize: 12, fontWeight: FontWeight.bold)),
                      ],
                    ),
                  )),
              const Divider(),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('TOTAL',
                      style: TextStyle(fontWeight: FontWeight.bold)),
                  Text('₹${bill.totalAmount.toStringAsFixed(0)}',
                      style: const TextStyle(
                          fontWeight: FontWeight.bold, fontSize: 16)),
                ],
              ),
              const SizedBox(height: 8),
              const Center(
                child: Text('Thank you! Visit Again • 100% Pure Veg',
                    style: TextStyle(fontSize: 11, color: Colors.grey)),
              ),
            ],
          ),
        ),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Done'),
          ),
        ],
      ),
    );
  }
}

