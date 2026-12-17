import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import '../state/cafe_store.dart';
import '../utils/app_strings.dart';
import '../utils/number_to_words.dart';

class CashCalculatorScreen extends StatefulWidget {
  final CafeStore store;
  const CashCalculatorScreen({super.key, required this.store});

  @override
  State<CashCalculatorScreen> createState() => _CashCalculatorScreenState();
}

class _CashCalculatorScreenState extends State<CashCalculatorScreen> {
  static const List<int> _denoms = [500, 200, 100, 50, 20, 10, 5, 2, 1];

  final Map<int, int> _counts = {
    for (final d in _denoms) d: 0,
  };
  final Map<int, TextEditingController> _controllers = {};
  final Map<int, FocusNode> _focusNodes = {};
  final TextEditingController _billAmountCtrl = TextEditingController();
  final TextEditingController _cashGivenCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    for (final d in _denoms) {
      _controllers[d] = TextEditingController();
      _focusNodes[d] = FocusNode();
    }
  }

  @override
  void dispose() {
    for (final ctrl in _controllers.values) {
      ctrl.dispose();
    }
    for (final fn in _focusNodes.values) {
      fn.dispose();
    }
    _billAmountCtrl.dispose();
    _cashGivenCtrl.dispose();
    super.dispose();
  }

  int get _grandTotal => _denoms.fold(0, (sum, d) => sum + (d * (_counts[d] ?? 0)));

  int get _totalPieces => _denoms.fold(0, (sum, d) => sum + (_counts[d] ?? 0));

  void _setCount(int denom, int newCount) {
    final safe = newCount < 0 ? 0 : (newCount > 999999 ? 999999 : newCount);
    setState(() {
      _counts[denom] = safe;
      final text = safe == 0 ? '' : safe.toString();
      final ctrl = _controllers[denom]!;
      if (ctrl.text != text) {
        ctrl.value = TextEditingValue(
          text: text,
          selection: TextSelection.collapsed(offset: text.length),
        );
      }
    });
  }

  void _resetAll() {
    setState(() {
      for (final d in _denoms) {
        _counts[d] = 0;
        _controllers[d]!.clear();
      }
    });
  }

  void _loadSnapshot(Map<int, int> savedCounts) {
    setState(() {
      for (final d in _denoms) {
        final v = savedCounts[d] ?? 0;
        _counts[d] = v;
        final text = v == 0 ? '' : v.toString();
        _controllers[d]!.value = TextEditingValue(
          text: text,
          selection: TextSelection.collapsed(offset: text.length),
        );
      }
    });
  }

  Color _denomBadgeColor(int d) {
    switch (d) {
      case 500:
        return const Color(0xFF5D6D7E);
      case 200:
        return const Color(0xFFD97706);
      case 100:
        return const Color(0xFF7C3AED);
      case 50:
        return const Color(0xFF0284C7);
      case 20:
        return const Color(0xFF65A30D);
      case 10:
        return const Color(0xFF9A3412);
      default:
        return const Color(0xFF475569);
    }
  }

  List<MapEntry<int, int>> _suggestChangeBreakdown(int changeAmount) {
    final result = <MapEntry<int, int>>[];
    var rem = changeAmount;
    for (final d in _denoms) {
      if (rem >= d) {
        final qty = rem ~/ d;
        result.add(MapEntry(d, qty));
        rem %= d;
      }
    }
    return result;
  }

  void _copySummary() {
    final total = _grandTotal;
    final sb = StringBuffer()
      ..writeln('BAITHAK & BREWS — CASH / NOTE COUNT')
      ..writeln(DateFormat('dd MMM yyyy, hh:mm a').format(DateTime.now()))
      ..writeln('------------------------------------');
    for (final d in _denoms) {
      final qty = _counts[d] ?? 0;
      if (qty > 0) {
        final label = d >= 10 ? 'Note' : 'Coin';
        sb.writeln('₹$d $label × $qty = ${formatInr(d * qty)}');
      }
    }
    sb
      ..writeln('------------------------------------')
      ..writeln('Total Notes/Coins: $_totalPieces')
      ..writeln('Grand Total: ${formatInr(total)}')
      ..writeln('In Words: ${amountToIndianWords(total)}');

    Clipboard.setData(ClipboardData(text: sb.toString()));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Cash summary & words copied!')),
    );
  }

  void _promptSaveSnapshot() {
    if (_grandTotal == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter at least one note/coin first.')),
      );
      return;
    }
    final labelCtrl = TextEditingController(text: 'Night Cash Drawer');
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Save Cash Count'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Total: ${formatInr(_grandTotal)}',
              style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF2D6A4F)),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: labelCtrl,
              decoration: const InputDecoration(
                labelText: 'Label (e.g. Night Drawer, Bank Deposit)',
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
              widget.store.saveCashSnapshot(
                label: labelCtrl.text,
                counts: _counts,
                totalAmount: _grandTotal,
              );
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Cash count saved offline!')),
              );
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final gu = widget.store.isGujarati;
    final isWide = MediaQuery.of(context).size.width >= 900;
    final total = _grandTotal;
    final words = amountToIndianWords(total, gujarati: gu);

    final denominationCard = Card(
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  AppStrings.t(
                      'Notes & Coins Count (Enter ➔ Next)',
                      'નોટ અને સિક્કા ગણતરી (Enter ➔ આગળ)',
                      gu),
                  style: const TextStyle(
                      fontSize: 15.5, fontWeight: FontWeight.bold),
                ),
                TextButton.icon(
                  onPressed: total == 0 ? null : _resetAll,
                  icon: const Icon(Icons.refresh, size: 18),
                  label: Text(AppStrings.t('Reset (F5)', 'રીસેટ (F5)', gu)),
                ),
              ],
            ),
            const Divider(),
            ..._denoms.map((d) {
              final qty = _counts[d] ?? 0;
              final rowTotal = d * qty;
              final isNote = d >= 10;
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 5),
                child: Row(
                  children: [
                    Container(
                      width: 72,
                      padding: const EdgeInsets.symmetric(
                          vertical: 7, horizontal: 8),
                      decoration: BoxDecoration(
                        color: _denomBadgeColor(d),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Column(
                        children: [
                          Text(
                            '₹$d',
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                          Text(
                            isNote
                                ? AppStrings.t('NOTE', 'નોટ', gu)
                                : AppStrings.t('COIN', 'સિક્કો', gu),
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 9,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton(
                      icon: const Icon(Icons.remove_circle_outline,
                          color: Color(0xFFC65D3B)),
                      onPressed: qty > 0 ? () => _setCount(d, qty - 1) : null,
                    ),
                    SizedBox(
                      width: 68,
                      child: TextField(
                        controller: _controllers[d],
                        focusNode: _focusNodes[d],
                        textAlign: TextAlign.center,
                        keyboardType: TextInputType.number,
                        textInputAction: TextInputAction.next,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        decoration: const InputDecoration(
                          hintText: '0',
                          isDense: true,
                          contentPadding:
                              EdgeInsets.symmetric(horizontal: 6, vertical: 8),
                          border: OutlineInputBorder(),
                        ),
                        onChanged: (val) {
                          final parsed = int.tryParse(val) ?? 0;
                          setState(() {
                            _counts[d] = parsed > 999999 ? 999999 : parsed;
                          });
                        },
                        onSubmitted: (_) {
                          final idx = _denoms.indexOf(d);
                          if (idx + 1 < _denoms.length) {
                            _focusNodes[_denoms[idx + 1]]?.requestFocus();
                          }
                        },
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.add_circle_outline,
                          color: Color(0xFF2D6A4F)),
                      onPressed: () => _setCount(d, qty + 1),
                    ),
                    Expanded(
                      child: Text(
                        '= ${formatInr(rowTotal)}',
                        textAlign: TextAlign.right,
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                          color: rowTotal > 0
                              ? const Color(0xFF3B2314)
                              : Colors.grey[500],
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );

    final summaryAndTools = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Cheque-Style Grand Total Card
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: const Color(0xFF3B2314),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    AppStrings.t('TOTAL CASH AMOUNT', 'કુલ રોકડ રકમ', gu),
                    style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 12,
                        fontWeight: FontWeight.w600),
                  ),
                  Text(
                    '$_totalPieces ${AppStrings.t('Notes/Coins', 'નોટ/સિક્કા', gu)}',
                    style: const TextStyle(
                        color: Color(0xFFD99B26),
                        fontWeight: FontWeight.bold,
                        fontSize: 12),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                formatInr(total),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 32,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 8),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      AppStrings.t('Cheque Format (In Words):',
                          'ચેક મુજબ શબ્દોમાં:', gu),
                      style: const TextStyle(
                          color: Color(0xFFD99B26), fontSize: 11),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      words,
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 13,
                          fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.white,
                        side: const BorderSide(color: Colors.white54),
                      ),
                      onPressed: total == 0 ? null : _copySummary,
                      icon: const Icon(Icons.copy, size: 18),
                      label: Text(AppStrings.t('Copy (F6)', 'કોપી (F6)', gu)),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFC65D3B),
                        foregroundColor: Colors.white,
                      ),
                      onPressed: _promptSaveSnapshot,
                      icon: const Icon(Icons.save, size: 18),
                      label: Text(
                          AppStrings.t('Save (Ctrl+S)', 'સેવ (Ctrl+S)', gu)),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // Change / Return Helper
        _buildChangeHelperCard(total),
        const SizedBox(height: 14),

        // Saved History
        _buildHistoryCard(),
      ],
    );

    final shortcuts = <ShortcutActivator, VoidCallback>{
      const SingleActivator(LogicalKeyboardKey.keyS, control: true):
          _promptSaveSnapshot,
      const SingleActivator(LogicalKeyboardKey.keyS, meta: true):
          _promptSaveSnapshot,
      const SingleActivator(LogicalKeyboardKey.f5): () {
        if (total > 0) _resetAll();
      },
      const SingleActivator(LogicalKeyboardKey.keyR, control: true): () {
        if (total > 0) _resetAll();
      },
      const SingleActivator(LogicalKeyboardKey.keyR, meta: true): () {
        if (total > 0) _resetAll();
      },
      const SingleActivator(LogicalKeyboardKey.f6): () {
        if (total > 0) _copySummary();
      },
    };

    final body = isWide
        ? SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(flex: 6, child: denominationCard),
                const SizedBox(width: 16),
                Expanded(flex: 5, child: summaryAndTools),
              ],
            ),
          )
        : ListView(
            padding: const EdgeInsets.all(12),
            children: [
              summaryAndTools,
              const SizedBox(height: 12),
              denominationCard,
            ],
          );

    return CallbackShortcuts(
      bindings: shortcuts,
      child: body,
    );
  }

  Widget _buildChangeHelperCard(int countedCash) {
    final gu = widget.store.isGujarati;
    final billAmt = int.tryParse(_billAmountCtrl.text.trim()) ?? 0;
    final cashGiven = int.tryParse(_cashGivenCtrl.text.trim()) ?? 0;
    final diff = cashGiven - billAmt;
    final breakdown = diff > 0 ? _suggestChangeBreakdown(diff) : <MapEntry<int, int>>[];

    return Card(
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  AppStrings.t('Quick Change Calculator', 'છૂટા પૈસા ગણતરી', gu),
                  style: const TextStyle(
                      fontSize: 15, fontWeight: FontWeight.bold),
                ),
                if (countedCash > 0)
                  TextButton(
                    onPressed: () {
                      setState(() {
                        _cashGivenCtrl.text = countedCash.toString();
                      });
                    },
                    child: Text(AppStrings.t(
                        'Use Counted Cash', 'ગણેલી રકમ વાપરો', gu)),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _billAmountCtrl,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    decoration: InputDecoration(
                      labelText:
                          AppStrings.t('Bill Amount (₹)', 'બિલ રકમ (₹)', gu),
                      border: const OutlineInputBorder(),
                      isDense: true,
                    ),
                    onChanged: (_) => setState(() {}),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextField(
                    controller: _cashGivenCtrl,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    decoration: InputDecoration(
                      labelText: AppStrings.t(
                          'Cash Received (₹)', 'મળેલ રોકડ (₹)', gu),
                      border: const OutlineInputBorder(),
                      isDense: true,
                    ),
                    onChanged: (_) => setState(() {}),
                  ),
                ),
              ],
            ),
            if (billAmt > 0 || cashGiven > 0) ...[
              const SizedBox(height: 10),
              Text(
                diff >= 0
                    ? '${AppStrings.t('Return Change', 'પાછા આપવાના', gu)}: ${formatInr(diff)}'
                    : '${AppStrings.t('Short By', 'ઓછા પડે છે', gu)}: ${formatInr(-diff)}',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: diff >= 0 ? const Color(0xFF2D6A4F) : Colors.red,
                ),
              ),
              if (breakdown.isNotEmpty) ...[
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: breakdown
                      .map((e) => Chip(
                            label: Text('₹${e.key} × ${e.value}',
                                style: const TextStyle(
                                    fontSize: 12, fontWeight: FontWeight.w600)),
                            visualDensity: VisualDensity.compact,
                          ))
                      .toList(),
                ),
              ],
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildHistoryCard() {
    final gu = widget.store.isGujarati;
    final snaps = widget.store.cashSnapshots;
    return Card(
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              AppStrings.t('Saved Cash Counts', 'સેવ કરેલ ગણતરી', gu),
              style:
                  const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 6),
            if (snaps.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: Text(
                    AppStrings.t(
                        'No saved counts yet.', 'હજુ કોઈ ગણતરી સેવ નથી.', gu),
                    style:
                        const TextStyle(color: Colors.grey, fontSize: 12)),
              )
            else
              ...snaps.take(8).map((s) {
                final dt = DateFormat('dd MMM, hh:mm a').format(s.timestamp);
                return ListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  title: Text('${s.label} • ${formatInr(s.totalAmount)}',
                      style: const TextStyle(fontWeight: FontWeight.w600)),
                  subtitle: Text('$dt • ${s.totalNotesAndCoins} notes/coins',
                      style: const TextStyle(fontSize: 11)),
                  onTap: () => _loadSnapshot(s.counts),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete_outline, size: 18),
                    onPressed: () => widget.store.deleteCashSnapshot(s.id),
                  ),
                );
              }),
          ],
        ),
      ),
    );
  }
}

