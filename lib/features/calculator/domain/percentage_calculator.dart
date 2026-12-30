abstract final class PercentageCalculator {
  /// Returns [percentage] percent of [number].
  static double calculate({
    required double percentage,
    required double number,
  }) {
    if (!percentage.isFinite || !number.isFinite) {
      throw ArgumentError('مقادیر باید عدد معتبر باشند.');
    }
    return number * percentage / 100;
  }

  /// Parses Persian, Arabic-Indic, and ASCII decimal numbers.
  static double? parse(String input) {
    const persian = '۰۱۲۳۴۵۶۷۸۹';
    const arabicIndic = '٠١٢٣٤٥٦٧٨٩';
    final normalized = input.trim().replaceAllMapped(
      RegExp('[۰-۹٠-٩]'),
      (match) {
        final character = match.group(0)!;
        final index = persian.indexOf(character);
        return index >= 0 ? '$index' : '${arabicIndic.indexOf(character)}';
      },
    ).replaceAll('٫', '.').replaceAll(',', '.');
    if (normalized.isEmpty) return null;
    final value = double.tryParse(normalized);
    return value != null && value.isFinite ? value : null;
  }

  static String format(double value) {
    if (!value.isFinite) return '—';
    final fixed = value.toStringAsFixed(6);
    final trimmed = fixed
        .replaceFirst(RegExp(r'\.0+$'), '')
        .replaceFirst(RegExp(r'(\.\d*?)0+$'), r'$1');
    return trimmed == '-0' ? '0' : trimmed;
  }
}
