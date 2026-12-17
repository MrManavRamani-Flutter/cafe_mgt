import 'package:intl/intl.dart';

final _inCurrency =
    NumberFormat.currency(locale: 'en_IN', symbol: '₹', decimalDigits: 0);

String formatInr(num amount) {
  return _inCurrency.format(amount.round());
}

String amountToIndianWords(int number) {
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

