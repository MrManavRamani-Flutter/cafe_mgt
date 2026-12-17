import 'package:intl/intl.dart';

final _inCurrency =
    NumberFormat.currency(locale: 'en_IN', symbol: '₹', decimalDigits: 0);

String formatInr(num amount) {
  return _inCurrency.format(amount.round());
}

String amountToIndianWords(int number, {bool gujarati = false}) {
  if (gujarati) return _amountToGujaratiWords(number);
  if (number < 0) return 'Minus ${amountToIndianWords(-number)}';
  if (number == 0) return 'Zero Rupees Only';

  const ones = [
    '',
    'One',
    'Two',
    'Three',
    'Four',
    'Five',
    'Six',
    'Seven',
    'Eight',
    'Nine',
    'Ten',
    'Eleven',
    'Twelve',
    'Thirteen',
    'Fourteen',
    'Fifteen',
    'Sixteen',
    'Seventeen',
    'Eighteen',
    'Nineteen',
  ];

  const tens = [
    '',
    '',
    'Twenty',
    'Thirty',
    'Forty',
    'Fifty',
    'Sixty',
    'Seventy',
    'Eighty',
    'Ninety',
  ];

  String twoDigits(int n) {
    if (n < 20) return ones[n];
    final t = tens[n ~/ 10];
    final o = ones[n % 10];
    return o.isEmpty ? t : '$t $o';
  }

  String threeDigits(int n) {
    if (n < 100) return twoDigits(n);
    final h = '${ones[n ~/ 100]} Hundred';
    final rem = n % 100;
    return rem == 0 ? h : '$h ${twoDigits(rem)}';
  }

  final parts = <String>[];
  var rem = number;

  if (rem >= 10000000) {
    final crore = rem ~/ 10000000;
    parts.add('${amountToIndianWordsRaw(crore)} Crore');
    rem %= 10000000;
  }
  if (rem >= 100000) {
    final lakh = rem ~/ 100000;
    parts.add('${twoDigits(lakh)} Lakh');
    rem %= 100000;
  }
  if (rem >= 1000) {
    final thousand = rem ~/ 1000;
    parts.add('${twoDigits(thousand)} Thousand');
    rem %= 1000;
  }
  if (rem > 0) {
    parts.add(threeDigits(rem));
  }

  final text = parts.join(' ').trim();
  return '$text ${number == 1 ? 'Rupee' : 'Rupees'} Only';
}

String amountToIndianWordsRaw(int number) {
  if (number == 0) return '';
  final full = amountToIndianWords(number);
  return full
      .replaceAll(' Rupees Only', '')
      .replaceAll(' Rupee Only', '')
      .trim();
}

String _amountToGujaratiWords(int number) {
  if (number < 0) return 'માઈનસ ${_amountToGujaratiWords(-number)}';
  if (number == 0) return 'શૂન્ય રૂપિયા પૂરા';
  if (number > 999999999) return '${formatInr(number)} રૂપિયા પૂરા';

  const guOnes = [
    '', 'એક', 'બે', 'ત્રણ', 'ચાર', 'પાંચ', 'છ', 'સાત', 'આઠ', 'નવ',
    'દસ', 'અગિયાર', 'બાર', 'તેર', 'ચૌદ', 'પંદર', 'સોળ', 'સત્તર', 'અઢાર', 'ઓગણીસ',
    'વીસ', 'એકવીસ', 'બાવીસ', 'તેવીસ', 'ચોવીસ', 'પચ્ચીસ', 'છવ્વીસ', 'સત્તાવીસ', 'અઠ્ઠાવીસ', 'ઓગણત્રીસ',
    'ત્રીસ', 'એકત્રીસ', 'બત્રીસ', 'તેત્રીસ', 'ચોત્રીસ', 'પાંત્રીસ', 'છત્રીસ', 'સાડત્રીસ', 'આડત્રીસ', 'ઓગણચાલીસ',
    'ચાલીસ', 'એકતાલીસ', 'બેતાલીસ', 'તેતાલીસ', 'ચુંમાલીસ', 'પિસ્તાલીસ', 'છેતાલીસ', 'સુડતાલીસ', 'અડતાલીસ', 'ઓગણપચાસ',
    'પચાસ', 'એકાવન', 'બાવન', 'ત્રેપન', 'ચોપન', 'પંચાવન', 'છપ્પન', 'સત્તાવન', 'અઠ્ઠાવન', 'ઓગણસાઠ',
    'સાઠ', 'એકસઠ', 'બાસઠ', 'ત્રેસઠ', 'ચોસઠ', 'પાંસઠ', 'છાસઠ', 'સડસઠ', 'અડસઠ', 'ઓગણસિત્તેર',
    'સિત્તેર', 'એકોતેર', 'બોતેર', 'તોતેર', 'ચુમોતેર', 'પંચોતેર', 'છોતેર', 'સિત્યોતેર', 'ઇઠ્યોતેર', 'ઓગણએંસી',
    'એંસી', 'એક્યાસી', 'બ્યાસી', 'ત્યાસી', 'ચોર્યાસી', 'પંચાસી', 'છ્યાસી', 'સત્યાસી', 'અઠ્યાસી', 'નેવ્યાસી',
    'નેવું', 'એકાણું', 'બાણું', 'ત્રાણું', 'ચોરાણું', 'પંચાણું', 'છન્નું', 'સત્તાણું', 'અઠ્ઠાણું', 'નવ્વાણું',
  ];

  String threeDigits(int n) {
    final safe = n.clamp(0, 999);
    if (safe < 100) return guOnes[safe];
    final h = '${guOnes[safe ~/ 100]} સો';
    final rem = safe % 100;
    return rem == 0 ? h : '$h ${guOnes[rem]}';
  }

  final parts = <String>[];
  var rem = number;
  if (rem >= 10000000) {
    parts.add('${guOnes[(rem ~/ 10000000).clamp(0, 99)]} કરોડ');
    rem %= 10000000;
  }
  if (rem >= 100000) {
    parts.add('${guOnes[(rem ~/ 100000).clamp(0, 99)]} લાખ');
    rem %= 100000;
  }
  if (rem >= 1000) {
    parts.add('${guOnes[(rem ~/ 1000).clamp(0, 99)]} હજાર');
    rem %= 1000;
  }
  if (rem > 0) {
    parts.add(threeDigits(rem));
  }
  return '${parts.join(' ').trim()} રૂપિયા પૂરા';
}
