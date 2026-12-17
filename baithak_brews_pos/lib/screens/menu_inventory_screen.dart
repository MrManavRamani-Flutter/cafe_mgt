import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import '../data/menu_catalog.dart';
import '../models/cafe_models.dart';
import '../state/cafe_store.dart';
import '../utils/app_strings.dart';
import '../widgets/menu_item_image.dart';

class MenuInventoryScreen extends StatefulWidget {
  final CafeStore store;
  const MenuInventoryScreen({super.key, required this.store});

  @override
  State<MenuInventoryScreen> createState() => _MenuInventoryScreenState();
}

class _MenuInventoryScreenState extends State<MenuInventoryScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final gu = widget.store.isGujarati;
    final shortcuts = <ShortcutActivator, VoidCallback>{
      const SingleActivator(LogicalKeyboardKey.digit1, alt: true): () =>
          _tabController.animateTo(0),
      const SingleActivator(LogicalKeyboardKey.digit2, alt: true): () =>
          _tabController.animateTo(1),
      const SingleActivator(LogicalKeyboardKey.keyN, control: true): () {
        if (_tabController.index == 0) {
          _showMenuEditDialog();
        } else {
          _showAddInventoryDialog();
        }
      },
      const SingleActivator(LogicalKeyboardKey.keyN, meta: true): () {
        if (_tabController.index == 0) {
          _showMenuEditDialog();
        } else {
          _showAddInventoryDialog();
        }
      },
      const SingleActivator(LogicalKeyboardKey.keyB, control: true):
          _exportOfflineBackup,
      const SingleActivator(LogicalKeyboardKey.keyB, meta: true):
          _exportOfflineBackup,
      const SingleActivator(LogicalKeyboardKey.keyR, control: true):
          _showRestoreBackupDialog,
      const SingleActivator(LogicalKeyboardKey.keyR, meta: true):
          _showRestoreBackupDialog,
    };

    return CallbackShortcuts(
      bindings: shortcuts,
      child: Column(
        children: [
          Container(
            color: const Color(0xFFF6EFE6),
            child: TabBar(
              controller: _tabController,
              labelColor: const Color(0xFF3B2314),
              indicatorColor: const Color(0xFFC65D3B),
              tabs: [
                Tab(
                    text: AppStrings.t(
                        'Menu & Prices (Alt+1)', 'મેનુ અને ભાવ (Alt+1)', gu)),
                Tab(
                  text: widget.store.lowStockCount > 0
                      ? '${AppStrings.t('Stock', 'સ્ટોક', gu)} (${widget.store.lowStockCount} ${AppStrings.t('Low', 'ઓછો', gu)}) (Alt+2)'
                      : AppStrings.t(
                          'Stock / Inventory (Alt+2)', 'સ્ટોક / સામગ્રી (Alt+2)', gu),
                ),
              ],
            ),
          ),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildMenuTab(),
                _buildInventoryTab(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMenuTab() {
    final gu = widget.store.isGujarati;
    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: const Color(0xFFC65D3B),
        foregroundColor: Colors.white,
        onPressed: () => _showMenuEditDialog(),
        icon: const Icon(Icons.add),
        label: Text(AppStrings.t('Add Dish', 'નવી આઈટમ', gu)),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.fromLTRB(12, 12, 12, 80),
        itemCount: widget.store.menuItems.length,
        itemBuilder: (context, idx) {
          final item = widget.store.menuItems[idx];
          return Card(
            margin: const EdgeInsets.only(bottom: 8),
            child: ListTile(
              leading: MenuItemImage(
                item: item,
                width: 46,
                height: 46,
                borderRadius: BorderRadius.circular(10),
              ),
              title: Text(
                AppStrings.dishName(item, gu),
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  decoration:
                      item.isAvailable ? null : TextDecoration.lineThrough,
                ),
              ),
              subtitle: Text(
                '${AppStrings.categoryName(item.category, gu)} • ${AppStrings.t('Cost', 'ખર્ચ', gu)}: ₹${item.makingCost.toStringAsFixed(0)} | ${AppStrings.t('Sell', 'વેચાણ', gu)}: ₹${item.sellingPrice.toStringAsFixed(0)}',
                style: const TextStyle(fontSize: 12),
              ),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Switch(
                    value: item.isAvailable,
                    activeThumbColor: const Color(0xFF2D6A4F),
                    onChanged: (_) =>
                        widget.store.toggleMenuAvailability(item.id),
                  ),
                  IconButton(
                    icon: const Icon(Icons.edit, size: 20),
                    onPressed: () => _showMenuEditDialog(existing: item),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildInventoryTab() {
    final gu = widget.store.isGujarati;
    return ListView(
      padding: const EdgeInsets.all(12),
      children: [
        ...widget.store.inventoryItems.map((inv) {
          return Card(
            margin: const EdgeInsets.only(bottom: 8),
            color: inv.isLowStock ? Colors.red.shade50 : Colors.white,
            child: ListTile(
              leading: Icon(
                inv.isLowStock ? Icons.warning_amber_rounded : Icons.inventory,
                color: inv.isLowStock ? Colors.red : const Color(0xFF2D6A4F),
              ),
              title: Text(AppStrings.inventoryName(inv, gu),
                  style: const TextStyle(fontWeight: FontWeight.w600)),
              subtitle: Text(
                '${AppStrings.t('Min Alert', 'ઓછામાં ઓછો', gu)}: ${inv.minAlertLevel} ${inv.unit}${inv.isLowStock ? ' • ${AppStrings.t('LOW STOCK!', 'સ્ટોક ઓછો છે!', gu)}' : ''}',
                style: TextStyle(
                  fontSize: 12,
                  color: inv.isLowStock ? Colors.red.shade800 : Colors.grey[700],
                  fontWeight:
                      inv.isLowStock ? FontWeight.bold : FontWeight.normal,
                ),
              ),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: const Icon(Icons.remove_circle_outline),
                    onPressed: () => widget.store.adjustInventory(inv.id, -1),
                  ),
                  Text(
                    '${inv.currentStock.toStringAsFixed(inv.currentStock % 1 == 0 ? 0 : 1)} ${inv.unit}',
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 14),
                  ),
                  IconButton(
                    icon: const Icon(Icons.add_circle_outline),
                    onPressed: () => widget.store.adjustInventory(inv.id, 1),
                  ),
                ],
              ),
            ),
          );
        }),
        const SizedBox(height: 16),
        OutlinedButton.icon(
          onPressed: _showAddInventoryDialog,
          icon: const Icon(Icons.add),
          label: Text(AppStrings.t(
              'Add New Raw Material', 'નવી સામગ્રી ઉમેરો', gu)),
        ),
        const SizedBox(height: 12),
        Card(
          child: ListTile(
            leading: const Icon(Icons.lock_reset, color: Color(0xFF3B2314)),
            title: Text(
                AppStrings.t('Change Owner PIN', 'માલિક પિન બદલો', gu),
                style: const TextStyle(fontWeight: FontWeight.w600)),
            subtitle: Text(
                '${AppStrings.t('Current PIN', 'હાલનો પિન', gu)}: ${widget.store.ownerPin}'),
            trailing: ElevatedButton(
              onPressed: _showChangePinDialog,
              child: Text(AppStrings.t('Change', 'બદલો', gu)),
            ),
          ),
        ),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppStrings.t('Offline Backup & Restore (Bina Internet)',
                      'ઓફલાઈન બેકઅપ અને રીસ્ટોર', gu),
                  style: const TextStyle(
                      fontWeight: FontWeight.bold, fontSize: 15),
                ),
                const SizedBox(height: 4),
                Text(
                  AppStrings.t(
                    'Export all bills, menu, stock & expenses as JSON to transfer to another device or keep safe.',
                    'બધા બિલ, મેનુ, સ્ટોક અને ખર્ચ JSON તરીકે સાચવો કે બીજા ડિવાઈસમાં લો.',
                    gu,
                  ),
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF3B2314),
                          foregroundColor: Colors.white,
                        ),
                        onPressed: _exportOfflineBackup,
                        icon: const Icon(Icons.save_alt, size: 18),
                        label: Text(AppStrings.t(
                            'Backup (Ctrl+B)', 'બેકઅપ (Ctrl+B)', gu)),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _showRestoreBackupDialog,
                        icon: const Icon(Icons.restore, size: 18),
                        label: Text(AppStrings.t(
                            'Restore (Ctrl+R)', 'રીસ્ટોર (Ctrl+R)', gu)),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  void _showMenuEditDialog({MenuItemModel? existing}) {
    final nameCtrl = TextEditingController(text: existing?.name ?? '');
    final costCtrl = TextEditingController(
        text: existing != null ? existing.makingCost.toStringAsFixed(0) : '');
    final priceCtrl = TextEditingController(
        text: existing != null ? existing.sellingPrice.toStringAsFixed(0) : '');
    String category = existing?.category ?? menuCategories[1];
    bool isJain = existing?.isJainAvailable ?? false;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: Text(existing == null ? 'Add New Dish' : 'Edit Dish'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameCtrl,
                  decoration: const InputDecoration(
                      labelText: 'Dish Name', border: OutlineInputBorder()),
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  initialValue: category,
                  isExpanded: true,
                  decoration: const InputDecoration(
                      labelText: 'Category', border: OutlineInputBorder()),
                  items: menuCategories
                      .where((c) => c != 'All')
                      .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setDialogState(() => category = v);
                  },
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: costCtrl,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                            labelText: 'Making Cost (₹)',
                            border: OutlineInputBorder()),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: priceCtrl,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                            labelText: 'Sell Price (₹)',
                            border: OutlineInputBorder()),
                      ),
                    ),
                  ],
                ),
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Jain Option Available'),
                  value: isJain,
                  onChanged: (v) =>
                      setDialogState(() => isJain = v ?? false),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                final name = nameCtrl.text.trim();
                final cost = double.tryParse(costCtrl.text.trim()) ?? 0;
                final price = double.tryParse(priceCtrl.text.trim()) ?? 0;
                if (name.isEmpty || price <= 0) return;

                widget.store.addOrUpdateMenuItem(
                  MenuItemModel(
                    id: existing?.id ??
                        'm_${DateTime.now().millisecondsSinceEpoch}',
                    name: name,
                    category: category,
                    makingCost: cost,
                    sellingPrice: price,
                    isJainAvailable: isJain,
                    isAvailable: existing?.isAvailable ?? true,
                    imageAsset: existing?.imageAsset,
                  ),
                );
                Navigator.pop(ctx);
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }

  void _showChangePinDialog() {
    final pinCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Change 4-Digit Owner PIN'),
        content: TextField(
          controller: pinCtrl,
          keyboardType: TextInputType.number,
          maxLength: 4,
          decoration: const InputDecoration(
            labelText: 'New 4-Digit PIN',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              final p = pinCtrl.text.trim();
              if (p.length == 4) {
                widget.store.changeOwnerPin(p);
                Navigator.pop(ctx);
              }
            },
            child: const Text('Update PIN'),
          ),
        ],
      ),
    );
  }

  void _showAddInventoryDialog() {
    final nameCtrl = TextEditingController();
    final unitCtrl = TextEditingController(text: 'kg');
    final stockCtrl = TextEditingController(text: '5');
    final minCtrl = TextEditingController(text: '1');

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Add Raw Material'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameCtrl,
              decoration: const InputDecoration(
                  labelText: 'Material Name', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: stockCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                        labelText: 'Current Stock',
                        border: OutlineInputBorder()),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    controller: unitCtrl,
                    decoration: const InputDecoration(
                        labelText: 'Unit (kg/L/pcs)',
                        border: OutlineInputBorder()),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            TextField(
              controller: minCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                  labelText: 'Low Alert Level', border: OutlineInputBorder()),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              final name = nameCtrl.text.trim();
              if (name.isEmpty) return;
              widget.store.addInventoryItem(
                InventoryItem(
                  id: 'inv_${DateTime.now().millisecondsSinceEpoch}',
                  name: name,
                  unit: unitCtrl.text.trim().isEmpty
                      ? 'pcs'
                      : unitCtrl.text.trim(),
                  currentStock: double.tryParse(stockCtrl.text.trim()) ?? 0,
                  minAlertLevel: double.tryParse(minCtrl.text.trim()) ?? 1,
                ),
              );
              Navigator.pop(ctx);
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  Future<void> _exportOfflineBackup() async {
    final jsonStr = widget.store.exportFullBackupJson();
    await Clipboard.setData(ClipboardData(text: jsonStr));

    final stamp = DateTime.now()
        .toIso8601String()
        .substring(0, 10)
        .replaceAll('-', '');
    final fileName = 'Baithak_Backup_$stamp.json';
    String msg = 'Backup JSON copied to clipboard!';

    if (!kIsWeb) {
      try {
        final docs = await getApplicationDocumentsDirectory();
        final sep = Platform.pathSeparator;
        final bDir = Directory('${docs.path}${sep}Baithak_Backups');
        if (!await bDir.exists()) await bDir.create(recursive: true);
        final docFile = File('${bDir.path}$sep$fileName');
        await docFile.writeAsString(jsonStr);
        msg = 'Backup saved ($fileName) & copied to clipboard!';
      } catch (_) {}

      if (Platform.isMacOS || Platform.isWindows) {
        try {
          final home = Platform.environment['HOME'] ??
              Platform.environment['USERPROFILE'] ??
              '';
          if (home.isNotEmpty) {
            final sep = Platform.pathSeparator;
            final dir = Directory('$home${sep}Desktop');
            if (await dir.exists()) {
              await File('${dir.path}$sep$fileName').writeAsString(jsonStr);
              msg = 'Backup saved to Desktop ($fileName) & copied!';
            }
          }
        } catch (_) {}
      }
    }

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
    }
  }

  Future<File?> _findLatestBackupFile() async {
    if (kIsWeb) return null;
    final candidates = <File>[];
    final sep = Platform.pathSeparator;
    try {
      final docs = await getApplicationDocumentsDirectory();
      final bDir = Directory('${docs.path}${sep}Baithak_Backups');
      if (await bDir.exists()) {
        candidates.addAll(bDir
            .listSync()
            .whereType<File>()
            .where((f) => f.path.endsWith('.json')));
      }
    } catch (_) {}
    if (Platform.isMacOS || Platform.isWindows) {
      try {
        final home = Platform.environment['HOME'] ??
            Platform.environment['USERPROFILE'] ??
            '';
        final dDir = Directory('$home${sep}Desktop');
        if (await dDir.exists()) {
          candidates.addAll(dDir.listSync().whereType<File>().where((f) =>
              f.path.endsWith('.json') &&
              f.path.contains('Baithak_Backup_')));
        }
      } catch (_) {}
    }
    if (candidates.isEmpty) return null;
    candidates.sort((a, b) => b.path.compareTo(a.path));
    return candidates.first;
  }

  void _showRestoreBackupDialog() {
    final jsonCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Restore Offline Backup'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Paste Backup JSON below, or load latest saved file:',
              style: TextStyle(fontSize: 12, color: Colors.grey),
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () async {
                  final f = await _findLatestBackupFile();
                  if (f != null) {
                    jsonCtrl.text = await f.readAsString();
                  } else if (ctx.mounted) {
                    ScaffoldMessenger.of(ctx).showSnackBar(
                      const SnackBar(
                          content: Text('No saved backup file found.')),
                    );
                  }
                },
                icon: const Icon(Icons.folder_open, size: 18),
                label: const Text('Load Latest Saved Backup File'),
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: jsonCtrl,
              maxLines: 5,
              decoration: const InputDecoration(
                hintText: '{"version": 2, ...}',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              final ok =
                  widget.store.importFullBackupJson(jsonCtrl.text.trim());
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(ok
                      ? 'Backup restored successfully!'
                      : 'Invalid backup JSON format.'),
                ),
              );
            },
            child: const Text('Restore'),
          ),
        ],
      ),
    );
  }
}

