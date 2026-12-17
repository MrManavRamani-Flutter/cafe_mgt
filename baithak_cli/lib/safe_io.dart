import 'dart:io';

/// Safe terminal width (works even when stdout has no TTY, e.g. pipes/tests).
int getSafeTerminalWidth() {
  try {
    if (stdout.hasTerminal) {
      final cols = stdout.terminalColumns;
      if (cols < 44) return 44;
      if (cols > 120) return 120;
      return cols;
    }
  } catch (_) {}
  return 80;
}

/// Truncates and pads [text] safely without ever throwing RangeError.
String fitText(String text, int width, {bool alignRight = false}) {
  if (width <= 0) return '';
  final clean = text.replaceAll('\n', ' ').replaceAll('\r', '');
  if (clean.length > width) {
    if (width <= 3) return clean.substring(0, width);
    return '${clean.substring(0, width - 3)}...';
  }
  return alignRight ? clean.padLeft(width) : clean.padRight(width);
}

/// Word-wraps [text] safely to fit inside [maxWidth] (never throws RangeError).
List<String> wrapText(String text, int maxWidth) {
  final width = maxWidth < 20 ? 20 : maxWidth;
  final lines = <String>[];
  for (final rawLine in text.split('\n')) {
    final trimmed = rawLine.trimRight();
    if (trimmed.isEmpty) {
      lines.add('');
      continue;
    }
    var remaining = trimmed;
    while (remaining.length > width) {
      var splitAt = remaining.lastIndexOf(' ', width);
      if (splitAt <= 0) splitAt = width;
      lines.add(remaining.substring(0, splitAt).trimRight());
      remaining = remaining.substring(splitAt).trimLeft();
    }
    if (remaining.isNotEmpty) {
      lines.add(remaining);
    }
  }
  return lines;
}

void printDivider([String char = '-']) {
  final w = getSafeTerminalWidth();
  stdout.writeln(char * w);
}

void printHeader(String title) {
  final w = getSafeTerminalWidth();
  stdout.writeln();
  stdout.writeln('=' * w);
  stdout.writeln('  ${fitText(title, w - 4)}');
  stdout.writeln('=' * w);
}

/// Reads an integer safely within [min]..[max]. Returns null if user enters 'q' or EOF.
int? readIntInRange(
  String prompt, {
  required int min,
  required int max,
  int? defaultValue,
  bool allowBack = true,
}) {
  while (true) {
    stdout.write(prompt);
    final line = stdin.readLineSync();
    if (line == null) return null; // EOF
    final trimmed = line.trim();
    if (trimmed.isEmpty && defaultValue != null) {
      return defaultValue.clamp(min, max);
    }
    if (allowBack &&
        (trimmed.toLowerCase() == 'q' || trimmed.toLowerCase() == 'b')) {
      return null;
    }
    final parsed = int.tryParse(trimmed);
    if (parsed == null) {
      stdout.writeln(
          'Invalid number. Enter a whole number between $min and $max${allowBack ? ' (or b to back)' : ''}.');
      continue;
    }
    if (parsed < min || parsed > max) {
      stdout.writeln('Out of range! Please enter between $min and $max.');
      continue;
    }
    return parsed;
  }
}

/// Reads a double safely within [min]..[max]. Returns null if user enters 'b'/'q' or EOF.
double? readDoubleInRange(
  String prompt, {
  required double min,
  required double max,
  double? defaultValue,
  bool allowBack = true,
}) {
  while (true) {
    stdout.write(prompt);
    final line = stdin.readLineSync();
    if (line == null) return null;
    final trimmed = line.trim();
    if (trimmed.isEmpty && defaultValue != null) {
      return defaultValue.clamp(min, max).toDouble();
    }
    if (allowBack &&
        (trimmed.toLowerCase() == 'q' || trimmed.toLowerCase() == 'b')) {
      return null;
    }
    final parsed = double.tryParse(trimmed);
    if (parsed == null || parsed.isNaN || parsed.isInfinite) {
      stdout.writeln(
          'Invalid amount. Enter a number between ${min.toStringAsFixed(0)} and ${max.toStringAsFixed(0)}.');
      continue;
    }
    if (parsed < min || parsed > max) {
      stdout.writeln(
          'Out of range! Enter between ${min.toStringAsFixed(0)} and ${max.toStringAsFixed(0)}.');
      continue;
    }
    return parsed;
  }
}

String readTextSafe(String prompt, {int maxLength = 80, String defaultValue = ''}) {
  stdout.write(prompt);
  final line = stdin.readLineSync();
  if (line == null) return defaultValue;
  final clean = line.trim();
  if (clean.isEmpty) return defaultValue;
  return clean.length > maxLength ? clean.substring(0, maxLength) : clean;
}

