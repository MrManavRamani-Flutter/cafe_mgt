import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:printing/printing.dart';
import '../data/menu_catalog.dart';
import '../models/cafe_models.dart';
import '../services/bill_pdf_service.dart';
import '../state/cafe_store.dart';
import '../utils/app_strings.dart';
import '../widgets/menu_item_image.dart';

class PosTablesScreen extends StatefulWidget {
  final CafeStore store;
  const PosTablesScreen({super.key, required this.store});

  @override
  State<PosTablesScreen> createState() => _PosTablesScreenState();
}

class _PosTablesScreenState extends State<PosTablesScreen> {
  String _selectedCategory = 'All';
  String _searchQuery = '';
  final TextEditingController _searchCtrl = TextEditingController();
  final FocusNode _searchFocus = FocusNode();

  @override
  void dispose() {
    _searchCtrl.dispose();
    _searchFocus.dispose();
    super.dispose();
  }

  List<MenuItemModel> get _filteredMenu {
    return widget.store.menuItems.where((item) {
      final matchesCat =
          _selectedCategory == 'All' || item.category == _selectedCategory;
      final q = _searchQuery.toLowerCase();
      final guName = AppStrings.dishName(item, true).toLowerCase();
      final matchesSearch = _searchQuery.isEmpty ||
          item.name.toLowerCase().contains(q) ||
          guName.contains(q);
      return matchesCat && matchesSearch;
    }).toList();
  }

  int _qtyInActiveTable(String menuItemId) {
    final idx = widget.store.selectedTable.items
        .indexWhere((i) => i.menuItem.id == menuItemId);
    return idx >= 0 ? widget.store.selectedTable.items[idx].quantity : 0;
  }

  void _cycleCategory(int delta) {
    final idx = menuCategories.indexOf(_selectedCategory);
    final next = (idx + delta) % menuCategories.length;
    setState(() {
      _selectedCategory =
          menuCategories[next < 0 ? menuCategories.length - 1 : next];
    });
  }

  void _confirmClearTable(CafeTable table) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Clear ${table.name}?'),
        content: const Text('Remove all items from this active bill?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red, foregroundColor: Colors.white),
            onPressed: () {
              widget.store.clearTable(table.id);
              Navigator.pop(ctx);
            },
            child: const Text('Clear'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final isWide = width >= 880;
    final table = widget.store.selectedTable;
    final gridCols = width >= 1280 ? 4 : (isWide ? 3 : 2);

    final shortcuts = <ShortcutActivator, VoidCallback>{
      const SingleActivator(LogicalKeyboardKey.keyF, control: true): () =>
          _searchFocus.requestFocus(),
      const SingleActivator(LogicalKeyboardKey.keyF, meta: true): () =>
          _searchFocus.requestFocus(),
      const SingleActivator(LogicalKeyboardKey.f8): () {
        if (table.items.isNotEmpty) _showKotDialog(table);
      },
      const SingleActivator(LogicalKeyboardKey.keyK, control: true): () {
        if (table.items.isNotEmpty) _showKotDialog(table);
      },
      const SingleActivator(LogicalKeyboardKey.keyK, meta: true): () {
        if (table.items.isNotEmpty) _showKotDialog(table);
      },
      const SingleActivator(LogicalKeyboardKey.f9): () {
        if (table.items.isNotEmpty) _showSettleDialog(table);
      },
      const SingleActivator(LogicalKeyboardKey.enter, control: true): () {
        if (table.items.isNotEmpty) _showSettleDialog(table);
      },
      const SingleActivator(LogicalKeyboardKey.enter, meta: true): () {
        if (table.items.isNotEmpty) _showSettleDialog(table);
      },
      const SingleActivator(LogicalKeyboardKey.f10): () {
        if (table.items.isNotEmpty) _confirmClearTable(table);
      },
      const SingleActivator(LogicalKeyboardKey.keyM, control: true): () {
        if (table.isOccupied) _showMoveTableDialog(table);
      },
      const SingleActivator(LogicalKeyboardKey.keyM, meta: true): () {
        if (table.isOccupied) _showMoveTableDialog(table);
      },
      const SingleActivator(LogicalKeyboardKey.bracketLeft, control: true):
          () => _cycleCategory(-1),
      const SingleActivator(LogicalKeyboardKey.bracketLeft, meta: true): () =>
          _cycleCategory(-1),
      const SingleActivator(LogicalKeyboardKey.bracketRight, control: true):
          () => _cycleCategory(1),
      const SingleActivator(LogicalKeyboardKey.bracketRight, meta: true):
          () => _cycleCategory(1),
      const SingleActivator(LogicalKeyboardKey.arrowUp, control: true): () =>
          widget.store.updateCustomerCount(table.id, 1),
      const SingleActivator(LogicalKeyboardKey.arrowUp, meta: true): () =>
          widget.store.updateCustomerCount(table.id, 1),
      const SingleActivator(LogicalKeyboardKey.arrowDown, control: true):
          () => widget.store.updateCustomerCount(table.id, -1),
      const SingleActivator(LogicalKeyboardKey.arrowDown, meta: true): () =>
          widget.store.updateCustomerCount(table.id, -1),
      // Alt + 1..9 quick table switch
      const SingleActivator(LogicalKeyboardKey.digit1, alt: true): () =>
          widget.store.selectTable('t1'),
      const SingleActivator(LogicalKeyboardKey.digit2, alt: true): () =>
          widget.store.selectTable('t2'),
      const SingleActivator(LogicalKeyboardKey.digit3, alt: true): () =>
          widget.store.selectTable('t3'),
      const SingleActivator(LogicalKeyboardKey.digit4, alt: true): () =>
          widget.store.selectTable('t4'),
      const SingleActivator(LogicalKeyboardKey.digit5, alt: true): () =>
          widget.store.selectTable('t5'),
      const SingleActivator(LogicalKeyboardKey.digit6, alt: true): () =>
          widget.store.selectTable('t6'),
      const SingleActivator(LogicalKeyboardKey.digit7, alt: true): () =>
          widget.store.selectTable('t7'),
      const SingleActivator(LogicalKeyboardKey.digit8, alt: true): () =>
          widget.store.selectTable('t8'),
      const SingleActivator(LogicalKeyboardKey.digit9, alt: true): () =>
          widget.store.selectTable('t9'),
    };

    return CallbackShortcuts(
      bindings: shortcuts,
      child: isWide
          ? Row(
              children: [
                Expanded(
                  flex: 6,
                  child: Column(
                    children: [
                      _buildTableSelectorBar(),
                      _buildCategoryAndSearchBar(),
                      Expanded(child: _buildMenuGrid(crossAxisCount: gridCols)),
                    ],
                  ),
                ),
                const VerticalDivider(width: 1),
                SizedBox(
                  width: 375,
                  child: _buildBillPanel(table),
                ),
              ],
            )
          : Column(
              children: [
                _buildTableSelectorBar(),
                _buildCategoryAndSearchBar(),
                Expanded(child: _buildMenuGrid(crossAxisCount: gridCols)),
                _buildMobileBottomBillBar(table),
              ],
            ),
    );
  }

  Widget _buildTableSelectorBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: const BoxDecoration(
        color: Color(0xFFF6EFE6),
        border: Border(bottom: BorderSide(color: Color(0xFFE6D8CA))),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: widget.store.tables.map((t) {
            final isSelected = t.id == widget.store.selectedTableId;
            return Padding(
              padding: const EdgeInsets.only(right: 8),
              child: InkWell(
                onTap: () => widget.store.selectTable(t.id),
                borderRadius: BorderRadius.circular(12),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 160),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? const Color(0xFF3B2314)
                        : t.isOccupied
                            ? const Color(0xFFC65D3B).withValues(alpha: 0.12)
                            : Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isSelected
                          ? const Color(0xFF3B2314)
                          : t.isOccupied
                              ? const Color(0xFFC65D3B)
                              : const Color(0xFFD8C5B4),
                      width: 1.5,
                    ),
                    boxShadow: isSelected
                        ? [
                            BoxShadow(
                              color: const Color(0xFF3B2314)
                                  .withValues(alpha: 0.18),
                              blurRadius: 6,
                              offset: const Offset(0, 2),
                            )
                          ]
                        : null,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: t.isOccupied
                              ? const Color(0xFFC65D3B)
                              : const Color(0xFF2D6A4F),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            AppStrings.tableName(t.name, widget.store.isGujarati),
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                              color: isSelected
                                  ? Colors.white
                                  : const Color(0xFF3B2314),
                            ),
                          ),
                          Text(
                            t.isOccupied
                                ? '₹${t.currentTotal.toStringAsFixed(0)} • ${t.customerCount}P'
                                : AppStrings.t('Available', 'ખાલી', widget.store.isGujarati),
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
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 4),
      child: Column(
        children: [
          TextField(
            controller: _searchCtrl,
            focusNode: _searchFocus,
            decoration: InputDecoration(
              hintText: AppStrings.t(
                'Search & press Enter to quick-add (Ctrl+F / Cmd+F)',
                'ચા, કોફી, કુલ્હડ પિઝા શોધો... (Ctrl+F)',
                widget.store.isGujarati,
              ),
              prefixIcon: const Icon(Icons.search, size: 20),
              suffixIcon: _searchQuery.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.close, size: 18),
                      onPressed: () {
                        _searchCtrl.clear();
                        setState(() => _searchQuery = '');
                      },
                    )
                  : null,
              isDense: true,
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: Color(0xFFE2D4C5)),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: Color(0xFFE2D4C5)),
              ),
            ),
            onChanged: (v) => setState(() => _searchQuery = v),
            onSubmitted: (_) {
              final avail =
                  _filteredMenu.where((item) => item.isAvailable).toList();
              if (avail.isNotEmpty) {
                widget.store
                    .addItemToTable(widget.store.selectedTableId, avail.first);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    duration: const Duration(milliseconds: 900),
                    content: Text('Added: ${avail.first.name}'),
                  ),
                );
                _searchCtrl.clear();
                setState(() => _searchQuery = '');
              }
              _searchFocus.requestFocus();
            },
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
                    label: Text(
                      AppStrings.categoryName(cat, widget.store.isGujarati),
                      style: const TextStyle(fontSize: 12),
                    ),
                    selected: selected,
                    showCheckmark: false,
                    selectedColor: const Color(0xFFC65D3B),
                    backgroundColor: Colors.white,
                    side: BorderSide(
                      color: selected
                          ? const Color(0xFFC65D3B)
                          : const Color(0xFFE2D4C5),
                    ),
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
    if (items.isEmpty) {
      return const Center(
        child: Text('No menu items match your search.',
            style: TextStyle(color: Colors.grey)),
      );
    }

    return GridView.builder(
      padding: const EdgeInsets.all(12),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: crossAxisCount,
        childAspectRatio: 0.88,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
      ),
      itemCount: items.length,
      itemBuilder: (context, index) {
        final item = items[index];
        final activeQty = _qtyInActiveTable(item.id);
        return InkWell(
          onTap: item.isAvailable
              ? () => widget.store
                  .addItemToTable(widget.store.selectedTableId, item)
              : null,
          borderRadius: BorderRadius.circular(14),
          child: Opacity(
            opacity: item.isAvailable ? 1.0 : 0.45,
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: activeQty > 0
                      ? const Color(0xFFC65D3B)
                      : const Color(0xFFE5D7C8),
                  width: activeQty > 0 ? 1.8 : 1.0,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.04),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        MenuItemImage(
                          item: item,
                          borderRadius: const BorderRadius.vertical(
                              top: Radius.circular(13)),
                        ),
                        if (item.isJainAvailable)
                          Positioned(
                            top: 6,
                            left: 6,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: const Color(0xFF2D6A4F),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                AppStrings.t('JAIN', 'જૈન', widget.store.isGujarati),
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 9,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                        if (activeQty > 0)
                          Positioned(
                            top: 6,
                            right: 6,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: const Color(0xFF3B2314),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                '×$activeQty',
                                style: const TextStyle(
                                  color: Color(0xFFD99B26),
                                  fontWeight: FontWeight.bold,
                                  fontSize: 11,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(9, 7, 9, 8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          AppStrings.dishName(item, widget.store.isGujarati),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 12.5,
                            height: 1.2,
                            color: Color(0xFF3B2314),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              '₹${item.sellingPrice.toStringAsFixed(0)}',
                              style: const TextStyle(
                                fontWeight: FontWeight.w900,
                                fontSize: 15,
                                color: Color(0xFFC65D3B),
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: item.isAvailable
                                    ? const Color(0xFFF6EFE6)
                                    : Colors.red.shade50,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                item.isAvailable
                                    ? AppStrings.t('+ Add', '+ ઉમેરો', widget.store.isGujarati)
                                    : AppStrings.t('Out', 'ખતમ', widget.store.isGujarati),
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  color: item.isAvailable
                                      ? const Color(0xFF3B2314)
                                      : Colors.red.shade700,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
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
                      '${AppStrings.tableName(table.name, widget.store.isGujarati)} — ${AppStrings.t('Active Bill', 'ચાલુ બિલ', widget.store.isGujarati)}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 15.5,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${table.totalItemsCount} ${AppStrings.t('items', 'આઈટમ', widget.store.isGujarati)} • Alt+1..9',
                      style: const TextStyle(
                          color: Color(0xFFD99B26), fontSize: 11),
                    ),
                  ],
                ),
                Row(
                  children: [
                    if (table.isOccupied)
                      IconButton(
                        tooltip: 'Move Table (Ctrl+M)',
                        icon: const Icon(Icons.swap_horiz,
                            color: Color(0xFFD99B26), size: 22),
                        onPressed: () => _showMoveTableDialog(table),
                      ),
                    const Icon(Icons.people, color: Colors.white70, size: 17),
                    IconButton(
                      icon: const Icon(Icons.remove_circle_outline,
                          color: Colors.white70, size: 19),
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
                          color: Colors.white70, size: 19),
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
                ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.receipt_long_outlined,
                            size: 42, color: Color(0xFFD8C5B4)),
                        const SizedBox(height: 8),
                        Text(
                          AppStrings.t(
                            'Tap any product card to add to bill',
                            'બિલમાં ઉમેરવા કોઈપણ આઈટમ પર ક્લિક કરો',
                            widget.store.isGujarati,
                          ),
                          style: const TextStyle(color: Colors.grey),
                        ),
                      ],
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.all(12),
                    itemCount: table.items.length,
                    separatorBuilder: (_, _) => const Divider(height: 12),
                    itemBuilder: (context, idx) {
                      final orderItem = table.items[idx];
                      return Row(
                        children: [
                          MenuItemImage(
                            item: orderItem.menuItem,
                            width: 40,
                            height: 40,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: InkWell(
                              onTap: () =>
                                  _showItemNoteDialog(table.id, orderItem),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    AppStrings.dishName(orderItem.menuItem,
                                        widget.store.isGujarati),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                        fontWeight: FontWeight.w600,
                                        fontSize: 12.5),
                                  ),
                                  Row(
                                    children: [
                                      Text(
                                        '₹${orderItem.menuItem.sellingPrice.toStringAsFixed(0)} × ${orderItem.quantity}',
                                        style: TextStyle(
                                            fontSize: 11.5,
                                            color: Colors.grey[600]),
                                      ),
                                      const SizedBox(width: 6),
                                      if (orderItem.note.isNotEmpty)
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 6, vertical: 1),
                                          decoration: BoxDecoration(
                                            color: const Color(0xFF2D6A4F)
                                                .withValues(alpha: 0.14),
                                            borderRadius:
                                                BorderRadius.circular(4),
                                          ),
                                          child: Text(
                                            orderItem.note,
                                            style: const TextStyle(
                                              fontSize: 10,
                                              fontWeight: FontWeight.bold,
                                              color: Color(0xFF2D6A4F),
                                            ),
                                          ),
                                        )
                                      else
                                        Text(
                                          '+ Note',
                                          style: TextStyle(
                                            fontSize: 10,
                                            color: Colors.grey[500],
                                          ),
                                        ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                padding: EdgeInsets.zero,
                                constraints: const BoxConstraints(
                                    minWidth: 28, minHeight: 28),
                                icon: const Icon(Icons.remove_circle,
                                    color: Color(0xFFC65D3B), size: 20),
                                onPressed: () => widget.store.updateItemQuantity(
                                    table.id, orderItem.menuItem.id, -1),
                              ),
                              Text(
                                '${orderItem.quantity}',
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold, fontSize: 13),
                              ),
                              IconButton(
                                padding: EdgeInsets.zero,
                                constraints: const BoxConstraints(
                                    minWidth: 28, minHeight: 28),
                                icon: const Icon(Icons.add_circle,
                                    color: Color(0xFF2D6A4F), size: 20),
                                onPressed: () => widget.store.updateItemQuantity(
                                    table.id, orderItem.menuItem.id, 1),
                              ),
                            ],
                          ),
                          SizedBox(
                            width: 48,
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
                    Text(
                      AppStrings.t(
                          'Grand Total', 'કુલ બિલ', widget.store.isGujarati),
                      style: const TextStyle(
                          fontSize: 16, fontWeight: FontWeight.bold),
                    ),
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
                            : () => _showKotDialog(table),
                        child: const Text('KOT (F8)',
                            style: TextStyle(fontSize: 12)),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: OutlinedButton(
                        onPressed: table.items.isEmpty
                            ? null
                            : () => _confirmClearTable(table),
                        child: Text(
                            AppStrings.t('Clear (F10)', 'ખાલી (F10)',
                                widget.store.isGujarati),
                            style: const TextStyle(fontSize: 11.5)),
                      ),
                    ),
                    const SizedBox(width: 8),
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
                        icon: const Icon(Icons.receipt_long, size: 18),
                        label: Text(
                            AppStrings.t('Settle (F9)', 'બિલ (F9)',
                                widget.store.isGujarati),
                            style: const TextStyle(fontSize: 13)),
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
                  '${AppStrings.tableName(table.name, widget.store.isGujarati)} (${table.customerCount} ${AppStrings.t('Guests', 'મહેમાન', widget.store.isGujarati)})',
                  style: const TextStyle(color: Colors.white70, fontSize: 12),
                ),
                Text(
                  '₹${table.currentTotal.toStringAsFixed(0)} • ${table.totalItemsCount} ${AppStrings.t('items', 'આઈટમ', widget.store.isGujarati)}',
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
                      builder: (_, _) =>
                          _buildBillPanel(widget.store.selectedTable),
                    ),
                  ),
                );
              },
              child: Text(AppStrings.t('View & Settle Bill', 'બિલ જુઓ અને બનાવો',
                  widget.store.isGujarati)),
            ),
          ],
        ),
      ),
    );
  }

  void _showMoveTableDialog(CafeTable fromTable) {
    final otherTables =
        widget.store.tables.where((t) => t.id != fromTable.id).toList();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Move ${fromTable.name} Order To:'),
        content: SizedBox(
          width: 280,
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: otherTables.map((t) {
              return ActionChip(
                label: Text(t.isOccupied ? '${t.name} (Merge)' : t.name),
                onPressed: () {
                  widget.store.transferTable(fromTable.id, t.id);
                  Navigator.pop(ctx);
                },
              );
            }).toList(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
        ],
      ),
    );
  }

  void _showItemNoteDialog(String tableId, OrderItem item) {
    final noteCtrl = TextEditingController(text: item.note);
    const presets = ['Jain', 'Less Sugar', 'Extra Spicy', 'No Ice', 'Parcel'];
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Kitchen Note — ${item.menuItem.name}',
            style: const TextStyle(fontSize: 15)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: presets
                  .map((p) => ActionChip(
                        label: Text(p, style: const TextStyle(fontSize: 12)),
                        onPressed: () {
                          widget.store
                              .updateItemNote(tableId, item.menuItem.id, p);
                          Navigator.pop(ctx);
                        },
                      ))
                  .toList(),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: noteCtrl,
              decoration: const InputDecoration(
                labelText: 'Custom Note (optional)',
                border: OutlineInputBorder(),
                isDense: true,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              widget.store.updateItemNote(tableId, item.menuItem.id, '');
              Navigator.pop(ctx);
            },
            child: const Text('Clear'),
          ),
          ElevatedButton(
            onPressed: () {
              widget.store
                  .updateItemNote(tableId, item.menuItem.id, noteCtrl.text);
              Navigator.pop(ctx);
            },
            child: const Text('Save Note'),
          ),
        ],
      ),
    );
  }

  void _showKotDialog(CafeTable table) {
    final timeStr = DateFormat('hh:mm a').format(DateTime.now());
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('KOT — ${table.name} ($timeStr)'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Guests: ${table.customerCount}',
                style: const TextStyle(fontWeight: FontWeight.bold)),
            const Divider(),
            ...table.items.map((i) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 3),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(i.menuItem.name),
                            if (i.note.isNotEmpty)
                              Text(
                                'Note: ${i.note}',
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFFC65D3B),
                                ),
                              ),
                          ],
                        ),
                      ),
                      Text('× ${i.quantity}',
                          style: const TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 15)),
                    ],
                  ),
                )),
          ],
        ),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Sent to Kitchen'),
          ),
        ],
      ),
    );
  }

  void _showSettleDialog(CafeTable table) {
    String paymentMode = 'UPI';
    double discount = 0;
    double splitCash = 0;
    double cashTendered = 0;
    bool includeGst = false;
    final discountCtrl = TextEditingController();
    final splitCashCtrl = TextEditingController();
    final cashTenderCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) {
          final subtotal = table.currentTotal;
          final afterDisc = (subtotal - discount).clamp(0, subtotal);
          final gst = includeGst ? afterDisc * 0.05 : 0.0;
          final finalTotal = afterDisc + gst;
          final changeDue = cashTendered - finalTotal;

          Future<void> confirmSave() async {
            final bill = widget.store.settleTableBill(
              table.id,
              paymentMode,
              discount: discount,
              includeGst: includeGst,
              splitCashAmount: paymentMode == 'Split' ? splitCash : null,
            );
            Navigator.pop(ctx);
            if (bill != null && mounted) {
              final pdf = await BillPdfService.generateAndSave(bill);
              if (mounted) {
                _showReceiptPreview(bill, generatedPdf: pdf);
              }
            }
          }

          return CallbackShortcuts(
            bindings: {
              const SingleActivator(LogicalKeyboardKey.keyU, alt: true): () =>
                  setDialogState(() => paymentMode = 'UPI'),
              const SingleActivator(LogicalKeyboardKey.keyC, alt: true): () =>
                  setDialogState(() => paymentMode = 'Cash'),
              const SingleActivator(LogicalKeyboardKey.keyR, alt: true): () =>
                  setDialogState(() => paymentMode = 'Card'),
              const SingleActivator(LogicalKeyboardKey.keyS, alt: true): () =>
                  setDialogState(() => paymentMode = 'Split'),
              const SingleActivator(LogicalKeyboardKey.keyG, alt: true): () =>
                  setDialogState(() => includeGst = !includeGst),
              const SingleActivator(LogicalKeyboardKey.enter, control: true):
                  confirmSave,
              const SingleActivator(LogicalKeyboardKey.enter, meta: true):
                  confirmSave,
            },
            child: AlertDialog(
              title: Text('Settle ${table.name} Bill'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Subtotal: ₹${subtotal.toStringAsFixed(0)}'),
                    const SizedBox(height: 8),
                    TextField(
                      controller: discountCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Discount (₹)',
                        border: OutlineInputBorder(),
                        isDense: true,
                      ),
                      onChanged: (v) {
                        setDialogState(() {
                          discount = double.tryParse(v) ?? 0;
                        });
                      },
                    ),
                    CheckboxListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Add 5% GST (Alt+G)',
                          style: TextStyle(fontSize: 13)),
                      value: includeGst,
                      onChanged: (v) =>
                          setDialogState(() => includeGst = v ?? false),
                    ),
                    Text(
                      'Final Total: ₹${finalTotal.toStringAsFixed(0)}',
                      style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFFC65D3B)),
                    ),
                    const SizedBox(height: 10),
                    const Text('Payment Mode (Alt+U/C/R/S):',
                        style: TextStyle(fontWeight: FontWeight.w600)),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 8,
                      children: ['UPI', 'Cash', 'Card', 'Split'].map((mode) {
                        return ChoiceChip(
                          label: Text(mode),
                          selected: paymentMode == mode,
                          onSelected: (_) =>
                              setDialogState(() => paymentMode = mode),
                        );
                      }).toList(),
                    ),
                    if (paymentMode == 'Cash') ...[
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 6,
                        children: {
                          finalTotal.round(),
                          100,
                          200,
                          500,
                          1000,
                          2000,
                        }
                            .where((amt) => amt >= finalTotal.round())
                            .map((amt) => ActionChip(
                                  label: Text(amt == finalTotal.round()
                                      ? 'Exact'
                                      : '₹$amt'),
                                  visualDensity: VisualDensity.compact,
                                  onPressed: () {
                                    setDialogState(() {
                                      cashTendered = amt.toDouble();
                                      cashTenderCtrl.text = amt.toString();
                                    });
                                  },
                                ))
                            .toList(),
                      ),
                      const SizedBox(height: 8),
                      TextField(
                        controller: cashTenderCtrl,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          labelText: 'Cash Given by Customer (₹)',
                          helperText: cashTendered > 0
                              ? (changeDue >= 0
                                  ? 'Change to Return: ₹${changeDue.toStringAsFixed(0)}'
                                  : 'Short by: ₹${(-changeDue).toStringAsFixed(0)}')
                              : null,
                          helperStyle: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: changeDue >= 0
                                ? const Color(0xFF2D6A4F)
                                : Colors.red,
                          ),
                          border: const OutlineInputBorder(),
                          isDense: true,
                        ),
                        onChanged: (v) {
                          setDialogState(() {
                            cashTendered = double.tryParse(v) ?? 0;
                          });
                        },
                      ),
                    ],
                    if (paymentMode == 'Split') ...[
                      const SizedBox(height: 10),
                      TextField(
                        controller: splitCashCtrl,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          labelText: 'Cash Paid (₹)',
                          helperText:
                              'UPI Remaining: ₹${(finalTotal - splitCash).clamp(0, finalTotal).toStringAsFixed(0)}',
                          border: const OutlineInputBorder(),
                          isDense: true,
                        ),
                        onChanged: (v) {
                          setDialogState(() {
                            splitCash = double.tryParse(v) ?? 0;
                          });
                        },
                      ),
                    ],
                  ],
                ),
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
                  onPressed: confirmSave,
                  child: const Text('Confirm & Save (Ctrl+Enter)'),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  void _showReceiptPreview(CompletedBill bill,
      {GeneratedBillPdf? generatedPdf}) {
    final timeStr = DateFormat('dd MMM yyyy, hh:mm a').format(bill.timestamp);
    final receiptText = StringBuffer()
      ..writeln('BAITHAK & BREWS (100% Pure Veg)')
      ..writeln('Bill: ${bill.id} | ${bill.tableName}')
      ..writeln('Date: $timeStr | Paid: ${bill.paymentMode}')
      ..writeln('----------------------------');
    for (final i in bill.items) {
      receiptText.writeln(
          '${i.menuItem.name} x${i.quantity} = ₹${i.totalSelling.toStringAsFixed(0)}');
    }
    receiptText.writeln('----------------------------');
    if (bill.discount > 0) {
      receiptText.writeln('Discount: -₹${bill.discount.toStringAsFixed(0)}');
    }
    if (bill.gstAmount > 0) {
      receiptText.writeln('GST (5%): ₹${bill.gstAmount.toStringAsFixed(0)}');
    }
    receiptText.writeln('TOTAL: ₹${bill.totalAmount.toStringAsFixed(0)}');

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
              if (generatedPdf != null)
                Container(
                  width: double.infinity,
                  margin: const EdgeInsets.only(bottom: 8),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: const Color(0xFF2D6A4F).withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: const Color(0xFF2D6A4F)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.picture_as_pdf,
                          color: Color(0xFF2D6A4F), size: 18),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          generatedPdf.savedPath != null
                              ? 'PDF Generated & Saved:\n${bill.id}.pdf'
                              : 'PDF Ready (${bill.id}.pdf)',
                          style: const TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF2D6A4F),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              Text('Bill ID: ${bill.id}',
                  style: const TextStyle(fontSize: 12)),
              Text('Table: ${bill.tableName} (${bill.customerCount} Guests)',
                  style: const TextStyle(fontSize: 12)),
              Text('Date: $timeStr', style: const TextStyle(fontSize: 12)),
              Text(
                  'Paid via: ${bill.paymentMode}'
                  '${bill.paymentMode == 'Split' ? ' (Cash ₹${bill.cashAmount.toStringAsFixed(0)} + UPI ₹${bill.upiAmount.toStringAsFixed(0)})' : ''}',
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
              if (bill.discount > 0)
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Discount', style: TextStyle(fontSize: 12)),
                    Text('-₹${bill.discount.toStringAsFixed(0)}',
                        style: const TextStyle(fontSize: 12, color: Colors.red)),
                  ],
                ),
              if (bill.gstAmount > 0)
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('GST (5%)', style: TextStyle(fontSize: 12)),
                    Text('₹${bill.gstAmount.toStringAsFixed(0)}',
                        style: const TextStyle(fontSize: 12)),
                  ],
                ),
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
          if (generatedPdf != null) ...[
            TextButton.icon(
              onPressed: () async {
                await Printing.layoutPdf(
                  name: '${bill.id}.pdf',
                  onLayout: (_) async => generatedPdf.bytes,
                );
              },
              icon: const Icon(Icons.print, size: 18),
              label: const Text('Print / View PDF'),
            ),
            TextButton.icon(
              onPressed: () async {
                await Printing.sharePdf(
                  bytes: generatedPdf.bytes,
                  filename: '${bill.id}.pdf',
                );
              },
              icon: const Icon(Icons.share, size: 18),
              label: const Text('Share PDF'),
            ),
          ],
          TextButton.icon(
            onPressed: () {
              Clipboard.setData(ClipboardData(text: receiptText.toString()));
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                    content: Text('Receipt copied! Paste in WhatsApp.')),
              );
            },
            icon: const Icon(Icons.copy, size: 18),
            label: const Text('Copy Text'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Done'),
          ),
        ],
      ),
    );
  }
}
