/// Formats numbers with Indian comma separators (e.g. 125450 -> ₹1,25,450)
/// safely across any valid finite range without overflow.
String formatInr(num amount) {
  if (amount.isNaN || amount.isInfinite) return '₹0';
  final rounded = amount.round();
  final negative = rounded < 0;
  final digits = rounded.abs().toString();
  if (digits.length <= 3) {
    return '${negative ? '-' : ''}₹$digits';
  }
  final last3 = digits.substring(digits.length - 3);
  final rest = digits.substring(0, digits.length - 3);
  final buffer = StringBuffer();
  for (int i = 0; i < rest.length; i++) {
    buffer.write(rest[i]);
    final remaining = rest.length - 1 - i;
    if (remaining > 0 && remaining % 2 == 0) {
      buffer.write(',');
    }
  }
  return '${negative ? '-' : ''}₹${buffer.toString()},$last3';
}

/// Converts any integer up to 99,99,99,999+ into Indian Cheque Words safely
/// without ever throwing RangeError or StackOverflow.
String amountToIndianWords(int number) {
  if (number < 0) return 'Minus ${amountToIndianWords(-number)}';
  if (number == 0) return 'Zero Rupees Only';
  if (number > 999999999) {
    return '${formatInr(number)} (Exceeds 99 Crore Cheque Limit)';
  }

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
    final safe = n.clamp(0, 99);
    if (safe < 20) return ones[safe];
    final t = tens[safe ~/ 10];
    final o = ones[safe % 10];
    return o.isEmpty ? t : '$t $o';
  }

  String threeDigits(int n) {
    final safe = n.clamp(0, 999);
    if (safe < 100) return twoDigits(safe);
    final h = '${ones[safe ~/ 100]} Hundred';
    final rem = safe % 100;
    return rem == 0 ? h : '$h ${twoDigits(rem)}';
  }

  final parts = <String>[];
  var rem = number;

  if (rem >= 10000000) {
    final crore = rem ~/ 10000000;
    parts.add('${twoDigits(crore)} Crore');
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

/// Suggests exact minimum Indian rupee notes/coins for any non-negative change.
List<MapEntry<int, int>> suggestChangeBreakdown(int changeAmount) {
  if (changeAmount <= 0) return const [];
  const denoms = [500, 200, 100, 50, 20, 10, 5, 2, 1];
  final result = <MapEntry<int, int>>[];
  var rem = changeAmount.clamp(0, 100000000);
  for (final d in denoms) {
    if (rem >= d) {
      final qty = rem ~/ d;
      result.add(MapEntry(d, qty));
      rem %= d;
    }
  }
  return result;
}

