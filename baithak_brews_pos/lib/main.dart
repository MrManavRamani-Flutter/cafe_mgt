import 'package:flutter/material.dart';
import 'screens/expenses_screen.dart';
import 'screens/pnl_dashboard_screen.dart';
import 'screens/pos_tables_screen.dart';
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
  int _tabIndex = 0;

  @override
  void initState() {
    super.initState();
    _store.loadData();
  }

  @override
  void dispose() {
    _store.dispose();
    super.dispose();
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

        final pages = [
          PosTablesScreen(store: _store),
          ExpensesScreen(store: _store),
          PnlDashboardScreen(store: _store),
        ];

        return Scaffold(
          appBar: AppBar(
            title: const Row(
              children: [
                Icon(Icons.local_cafe, color: Color(0xFFD99B26)),
                SizedBox(width: 10),
                Text(
                  'Baithak & Brews POS',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ],
            ),
            actions: [
              Padding(
                padding: const EdgeInsets.only(right: 16),
                child: Center(
                  child: Text(
                    'Today Net: ₹${_store.netProfit(todayOnly: true).toStringAsFixed(0)}',
                    style: const TextStyle(
                      color: Color(0xFFD99B26),
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                ),
              ),
            ],
          ),
          body: pages[_tabIndex],
          bottomNavigationBar: NavigationBar(
            selectedIndex: _tabIndex,
            onDestinationSelected: (i) => setState(() => _tabIndex = i),
            destinations: const [
              NavigationDestination(
                icon: Icon(Icons.table_restaurant_outlined),
                selectedIcon: Icon(Icons.table_restaurant),
                label: 'Tables & Bill',
              ),
              NavigationDestination(
                icon: Icon(Icons.payments_outlined),
                selectedIcon: Icon(Icons.payments),
                label: 'Expenses',
              ),
              NavigationDestination(
                icon: Icon(Icons.analytics_outlined),
                selectedIcon: Icon(Icons.analytics),
                label: 'P&L Hisab',
              ),
            ],
          ),
        );
      },
    );
  }
}
