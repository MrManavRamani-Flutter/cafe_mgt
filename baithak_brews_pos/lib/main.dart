import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'screens/cash_calculator_screen.dart';
import 'screens/expenses_screen.dart';
import 'screens/menu_inventory_screen.dart';
import 'screens/pnl_dashboard_screen.dart';
import 'screens/pos_tables_screen.dart';
import 'services/local_sync_server.dart';
import 'state/cafe_store.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const BaithakBrewsApp());
}

class BaithakBrewsApp extends StatelessWidget {
  const BaithakBrewsApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Baithak & Brews POS',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFC65D3B),
          primary: const Color(0xFFC65D3B),
          secondary: const Color(0xFF3B2314),
          surface: const Color(0xFFFAF6F0),
        ),
        scaffoldBackgroundColor: const Color(0xFFFAF6F0),
        cardTheme: CardThemeData(
          elevation: 0.5,
          color: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: const BorderSide(color: Color(0xFFE7D9CA)),
          ),
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF3B2314),
          foregroundColor: Color(0xFFF6EFE6),
          elevation: 0,
        ),
      ),
      home: const CafeHomeShell(),
    );
  }
}

class CafeHomeShell extends StatefulWidget {
  const CafeHomeShell({super.key});

  @override
  State<CafeHomeShell> createState() => _CafeHomeShellState();
}

class _CafeHomeShellState extends State<CafeHomeShell> {
  final CafeStore _store = CafeStore();
  late final LocalSyncServer _syncServer = LocalSyncServer(_store);
  int _tabIndex = 0;

  @override
  void initState() {
    super.initState();
    _store.loadData();
  }

  @override
  void dispose() {
    _syncServer.stop();
    _store.dispose();
    super.dispose();
  }

  void _navigateToTab(int index) {
    if (index <= 1 || _store.isOwnerUnlocked) {
      setState(() => _tabIndex = index);
    } else {
      _promptOwnerPin(index);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _store,
      builder: (context, _) {
        if (!_store.isLoaded) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        final isDesktop = MediaQuery.of(context).size.width >= 900;
        final pages = [
          PosTablesScreen(store: _store),
          CashCalculatorScreen(store: _store),
          ExpensesScreen(store: _store),
          PnlDashboardScreen(store: _store),
          MenuInventoryScreen(store: _store),
        ];

        final lowStock = _store.lowStockCount;

        final globalShortcuts = <ShortcutActivator, VoidCallback>{
          const SingleActivator(LogicalKeyboardKey.digit1, control: true): () =>
              _navigateToTab(0),
          const SingleActivator(LogicalKeyboardKey.digit1, meta: true): () =>
              _navigateToTab(0),
          const SingleActivator(LogicalKeyboardKey.digit2, control: true): () =>
              _navigateToTab(1),
          const SingleActivator(LogicalKeyboardKey.digit2, meta: true): () =>
              _navigateToTab(1),
          const SingleActivator(LogicalKeyboardKey.digit3, control: true): () =>
              _navigateToTab(2),
          const SingleActivator(LogicalKeyboardKey.digit3, meta: true): () =>
              _navigateToTab(2),
          const SingleActivator(LogicalKeyboardKey.digit4, control: true): () =>
              _navigateToTab(3),
          const SingleActivator(LogicalKeyboardKey.digit4, meta: true): () =>
              _navigateToTab(3),
          const SingleActivator(LogicalKeyboardKey.digit5, control: true): () =>
              _navigateToTab(4),
          const SingleActivator(LogicalKeyboardKey.digit5, meta: true): () =>
              _navigateToTab(4),
          const SingleActivator(LogicalKeyboardKey.keyL, control: true): () {
            if (_store.isOwnerUnlocked) {
              _store.lockOwnerMode();
              setState(() => _tabIndex = 0);
            }
          },
          const SingleActivator(LogicalKeyboardKey.keyL, meta: true): () {
            if (_store.isOwnerUnlocked) {
              _store.lockOwnerMode();
              setState(() => _tabIndex = 0);
            }
          },
          const SingleActivator(LogicalKeyboardKey.f1): _showShortcutsDialog,
          const SingleActivator(LogicalKeyboardKey.slash, control: true):
              _showShortcutsDialog,
          const SingleActivator(LogicalKeyboardKey.slash, meta: true):
              _showShortcutsDialog,
        };

        return CallbackShortcuts(
          bindings: globalShortcuts,
          child: Focus(
            autofocus: true,
            child: Scaffold(
              appBar: AppBar(
                title: Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.asset(
                        'assets/logo.jpg',
                        width: 36,
                        height: 36,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => const Icon(
                          Icons.local_cafe,
                          color: Color(0xFFD99B26),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _store.isGujarati ? 'બેઠક & બ્રુઝ' : 'Baithak & Brews',
                          style: const TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 16),
                        ),
                        Text(
                          _store.isGujarati
                              ? 'સુરતી સ્વાદ • મોર્ડન મિજાજ'
                              : 'Surti Swad • Modern Mijaj',
                          style: const TextStyle(
                              fontSize: 11, color: Color(0xFFD99B26)),
                        ),
                      ],
                    ),
                  ],
                ),
                actions: [
                  TextButton(
                    onPressed: _store.toggleGujarati,
                    child: Text(
                      _store.isGujarati ? 'EN' : 'ગુજ',
                      style: const TextStyle(
                        color: Color(0xFFD99B26),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Cafe Wi-Fi Live Waiter Pad (No Server Needed)',
                    icon: Icon(
                      _syncServer.isRunning ? Icons.wifi : Icons.wifi_off,
                      color: _syncServer.isRunning
                          ? Colors.lightGreenAccent
                          : const Color(0xFFF6EFE6),
                    ),
                    onPressed: _showWifiServerDialog,
                  ),
                  IconButton(
                    tooltip: 'Keyboard Shortcuts (F1)',
                    icon: const Icon(Icons.keyboard_alt_outlined,
                        color: Color(0xFFF6EFE6)),
                    onPressed: _showShortcutsDialog,
                  ),
                  if (_store.isOwnerUnlocked) ...[
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: Center(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            'Today Net: ₹${_store.netProfit(todayOnly: true).toStringAsFixed(0)}',
                            style: const TextStyle(
                              color: Color(0xFFD99B26),
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                            ),
                          ),
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: 'Lock Owner Mode (Ctrl+L)',
                      icon: const Icon(Icons.lock_open,
                          color: Color(0xFFD99B26)),
                      onPressed: () {
                        _store.lockOwnerMode();
                        setState(() => _tabIndex = 0);
                      },
                    ),
                  ] else
                    Padding(
                      padding: const EdgeInsets.only(right: 14),
                      child: Center(
                        child: Text(
                          _store.isGujarati
                              ? '૧૦૦% શુદ્ધ શાકાહારી'
                              : '100% Pure Veg',
                          style: const TextStyle(
                            color: Color(0xFFD99B26),
                            fontWeight: FontWeight.w600,
                            fontSize: 12.5,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              body: isDesktop
                  ? Row(
                      children: [
                        NavigationRail(
                          selectedIndex: _tabIndex,
                          onDestinationSelected: _navigateToTab,
                          backgroundColor: const Color(0xFFF6EFE6),
                          indicatorColor:
                              const Color(0xFFC65D3B).withValues(alpha: 0.2),
                          labelType: NavigationRailLabelType.all,
                          destinations: [
                            NavigationRailDestination(
                              icon: const Icon(Icons.table_restaurant_outlined),
                              selectedIcon: const Icon(Icons.table_restaurant,
                                  color: Color(0xFFC65D3B)),
                              label: Text(_store.isGujarati ? 'ટેબલ' : 'Tables'),
                            ),
                            NavigationRailDestination(
                              icon: const Icon(Icons.calculate_outlined),
                              selectedIcon: const Icon(Icons.calculate,
                                  color: Color(0xFFC65D3B)),
                              label: Text(_store.isGujarati ? 'કેશ' : 'Cash Calc'),
                            ),
                            NavigationRailDestination(
                              icon: const Icon(Icons.payments_outlined),
                              selectedIcon: const Icon(Icons.payments,
                                  color: Color(0xFFC65D3B)),
                              label: Text(_store.isGujarati ? 'ખર્ચ' : 'Expenses'),
                            ),
                            NavigationRailDestination(
                              icon: const Icon(Icons.analytics_outlined),
                              selectedIcon: const Icon(Icons.analytics,
                                  color: Color(0xFFC65D3B)),
                              label: Text(_store.isGujarati ? 'હિસાબ' : 'P&L Hisab'),
                            ),
                            NavigationRailDestination(
                              icon: Badge(
                                isLabelVisible: lowStock > 0,
                                label: Text('$lowStock'),
                                child: const Icon(Icons.inventory_2_outlined),
                              ),
                              selectedIcon: Badge(
                                isLabelVisible: lowStock > 0,
                                label: Text('$lowStock'),
                                child: const Icon(Icons.inventory_2,
                                    color: Color(0xFFC65D3B)),
                              ),
                              label: Text(_store.isGujarati ? 'મેનુ/સ્ટોક' : 'Menu/Stock'),
                            ),
                          ],
                        ),
                        const VerticalDivider(width: 1),
                        Expanded(child: pages[_tabIndex]),
                      ],
                    )
                  : pages[_tabIndex],
              bottomNavigationBar: isDesktop
                  ? null
                  : NavigationBar(
                      selectedIndex: _tabIndex,
                      onDestinationSelected: _navigateToTab,
                      destinations: [
                        NavigationDestination(
                          icon: const Icon(Icons.table_restaurant_outlined),
                          selectedIcon: const Icon(Icons.table_restaurant),
                          label: _store.isGujarati ? 'ટેબલ' : 'Tables',
                        ),
                        NavigationDestination(
                          icon: const Icon(Icons.calculate_outlined),
                          selectedIcon: const Icon(Icons.calculate),
                          label: _store.isGujarati ? 'કેશ' : 'Cash Calc',
                        ),
                        NavigationDestination(
                          icon: const Icon(Icons.payments_outlined),
                          selectedIcon: const Icon(Icons.payments),
                          label: _store.isGujarati ? 'ખર્ચ' : 'Expenses',
                        ),
                        NavigationDestination(
                          icon: const Icon(Icons.analytics_outlined),
                          selectedIcon: const Icon(Icons.analytics),
                          label: _store.isGujarati ? 'હિસાબ' : 'P&L',
                        ),
                        NavigationDestination(
                          icon: Badge(
                            isLabelVisible: lowStock > 0,
                            label: Text('$lowStock'),
                            child: const Icon(Icons.inventory_2_outlined),
                          ),
                          selectedIcon: Badge(
                            isLabelVisible: lowStock > 0,
                            label: Text('$lowStock'),
                            child: const Icon(Icons.inventory_2),
                          ),
                          label: _store.isGujarati ? 'મેનુ' : 'Menu',
                        ),
                      ],
                    ),
            ),
          ),
        );
      },
    );
  }

  void _showWifiServerDialog() {
    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) {
          final running = _syncServer.isRunning;
          final url = _syncServer.activeUrl;
          return AlertDialog(
            title: const Row(
              children: [
                Icon(Icons.wifi, color: Color(0xFF2D6A4F)),
                SizedBox(width: 8),
                Text('Cafe Wi-Fi Live Waiter Pad'),
              ],
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'No external server or internet needed! Start this built-in Wi-Fi server on your counter PC, then open the URL below in Chrome/Safari on staff phones.',
                  style: TextStyle(fontSize: 12.5, color: Colors.black87),
                ),
                const SizedBox(height: 12),
                if (running && url != null) ...[
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF6EFE6),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: const Color(0xFFC65D3B)),
                    ),
                    child: SelectableText(
                      url,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                        color: Color(0xFF3B2314),
                      ),
                    ),
                  ),
                ] else
                  const Text(
                    'Status: Stopped',
                    style: TextStyle(
                        color: Colors.grey, fontWeight: FontWeight.w600),
                  ),
              ],
            ),
            actions: [
              if (running && url != null)
                TextButton.icon(
                  onPressed: () {
                    Clipboard.setData(ClipboardData(text: url));
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Wi-Fi URL copied!')),
                    );
                  },
                  icon: const Icon(Icons.copy, size: 18),
                  label: const Text('Copy URL'),
                ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor:
                      running ? Colors.red : const Color(0xFF2D6A4F),
                  foregroundColor: Colors.white,
                ),
                onPressed: () async {
                  if (running) {
                    await _syncServer.stop();
                  } else {
                    await _syncServer.start();
                  }
                  if (mounted) {
                    setState(() {});
                    setDialogState(() {});
                  }
                },
                child: Text(running ? 'Stop Server' : 'Start Wi-Fi Live'),
              ),
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Close'),
              ),
            ],
          );
        },
      ),
    );
  }

  void _showShortcutsDialog() {
    const sections = [
      (
        'Global Navigation',
        [
          ('Ctrl / Cmd + 1..5', 'Switch Tabs (Tables, Cash Calc, Expenses, P&L, Stock)'),
          ('Ctrl / Cmd + L', 'Lock Owner Mode'),
          ('F1  or  Ctrl/Cmd + /', 'Open Shortcuts Guide'),
        ]
      ),
      (
        'Tables & Billing',
        [
          ('Alt + 1..9', 'Quick Switch Table 1..7, Outdoor, Takeaway'),
          ('Ctrl / Cmd + F', 'Search Menu (Press Enter to Quick-Add top item)'),
          ('Ctrl / Cmd + [ or ]', 'Previous / Next Menu Category'),
          ('Ctrl / Cmd + Up / Down', 'Increase / Decrease Guests on Table'),
          ('F8  or  Ctrl/Cmd + K', 'Print / View Kitchen Order Ticket (KOT)'),
          ('F9  or  Ctrl/Cmd + Enter', 'Open Settle & Bill Dialog'),
          ('Alt + U / C / R / S', 'Inside Settle: UPI / Cash / Card / Split'),
          ('Alt + G', 'Inside Settle: Toggle 5% GST'),
          ('Ctrl / Cmd + M', 'Move / Merge Table Order'),
          ('F10', 'Clear Active Table (with confirm)'),
        ]
      ),
      (
        'Cash Calculator',
        [
          ('Enter (in Note Box)', 'Jump to Next Note/Coin (₹500 ➔ ₹1)'),
          ('F6', 'Copy Cash Summary & Cheque Words'),
          ('Ctrl / Cmd + S', 'Save Cash Count Snapshot'),
          ('F5  or  Ctrl/Cmd + R', 'Reset All Counts to 0'),
        ]
      ),
      (
        'Expenses, P&L & Stock',
        [
          ('Expenses: Alt + 1..6', '1-Tap Preset (Milk, Ice, Kulhad, Gas...)'),
          ('Expenses: Ctrl/Cmd + N / Enter', 'New Expense / Save Expense'),
          ('P&L: Ctrl/Cmd + T', 'Toggle Today vs All Time'),
          ('P&L: F6 / Ctrl+D  •  F7 / Ctrl+W', 'Export CSV  •  Day-End Cash Closing'),
          ('Stock: Alt+1 / Alt+2', 'Switch Menu vs Inventory Sub-Tabs'),
          ('Stock: Ctrl+N  •  Ctrl+B / R', 'Add Dish/Item  •  Backup / Restore JSON'),
        ]
      ),
    ];

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.keyboard, color: Color(0xFFC65D3B)),
            SizedBox(width: 8),
            Text('All Keyboard Shortcuts'),
          ],
        ),
        content: SizedBox(
          width: 500,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: sections.map((sec) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        sec.$1,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 13.5,
                          color: Color(0xFFC65D3B),
                        ),
                      ),
                      const Divider(height: 8),
                      ...sec.$2.map((s) => Padding(
                            padding: const EdgeInsets.symmetric(vertical: 3.5),
                            child: Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 8, vertical: 3),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFF6EFE6),
                                    borderRadius: BorderRadius.circular(6),
                                    border: Border.all(
                                        color: const Color(0xFFD8C5B4)),
                                  ),
                                  child: Text(
                                    s.$1,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 11.5,
                                      color: Color(0xFF3B2314),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(s.$2,
                                      style: const TextStyle(fontSize: 12.5)),
                                ),
                              ],
                            ),
                          )),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
        ),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Got It'),
          ),
        ],
      ),
    );
  }

  void _promptOwnerPin(int targetTab) {
    final pinCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) {
        void submit() {
          if (_store.verifyOwnerPin(pinCtrl.text.trim())) {
            Navigator.pop(ctx);
            setState(() => _tabIndex = targetTab);
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Incorrect PIN!')),
            );
          }
        }

        return AlertDialog(
          title: const Text('Owner PIN Required'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Enter 4-digit Owner PIN (default: 1234)',
                  style: TextStyle(fontSize: 12, color: Colors.grey)),
              const SizedBox(height: 10),
              TextField(
                controller: pinCtrl,
                keyboardType: TextInputType.number,
                obscureText: true,
                maxLength: 4,
                autofocus: true,
                onSubmitted: (_) => submit(),
                decoration: const InputDecoration(
                  labelText: 'PIN',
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
              onPressed: submit,
              child: const Text('Unlock'),
            ),
          ],
        );
      },
    );
  }
}
