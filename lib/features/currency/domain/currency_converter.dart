class CurrencyInfo {
  const CurrencyInfo(this.code, this.name, this.symbol);
  final String code;
  final String name;
  final String symbol;
}

abstract final class CurrencyConverter {
  static const currencies = <CurrencyInfo>[
    CurrencyInfo('USD', 'دلار آمریکا', r'$'),
    CurrencyInfo('EUR', 'یورو', '€'),
    CurrencyInfo('GBP', 'پوند بریتانیا', '£'),
    CurrencyInfo('AED', 'درهم امارات', 'د.إ'),
    CurrencyInfo('TRY', 'لیر ترکیه', '₺'),
    CurrencyInfo('CNY', 'یوآن چین', '¥'),
    CurrencyInfo('CAD', 'دلار کانادا', r'C$'),
    CurrencyInfo('AUD', 'دلار استرالیا', r'A$'),
    CurrencyInfo('CHF', 'فرانک سوئیس', 'CHF'),
    CurrencyInfo('JPY', 'ین ژاپن', '¥'),
    CurrencyInfo('SAR', 'ریال سعودی', 'ر.س'),
    CurrencyInfo('IRR', 'ریال ایران', '﷼'),
  ];

  static double convert({
    required double amount,
    required String fromCode,
    required String toCode,
    required Map<String, double> ratesFromUsd,
  }) {
    if (!amount.isFinite || amount < 0) {
      throw ArgumentError('مبلغ باید عددی معتبر و غیرمنفی باشد.');
    }
    final fromRate = ratesFromUsd[fromCode];
    final toRate = ratesFromUsd[toCode];
    if (fromRate == null || toRate == null ||
        !fromRate.isFinite || !toRate.isFinite ||
        fromRate <= 0 || toRate <= 0) {
      throw ArgumentError('نرخ یکی از ارزهای انتخاب‌شده در دسترس نیست.');
    }
    final result = amount / fromRate * toRate;
    if (!result.isFinite) throw ArgumentError('نتیجه تبدیل خارج از محدوده محاسبه است.');
    return result;
  }

  static double? parseNumber(String input) {
    var normalized = input.trim();
    const persian = '۰۱۲۳۴۵۶۷۸۹';
    const arabicIndic = '٠١٢٣٤٥٦٧٨٩';
    normalized = normalized.replaceAllMapped(RegExp('[۰-۹٠-٩]'), (match) {
      final character = match.group(0)!;
      final index = persian.indexOf(character);
      return index >= 0 ? '$index' : '${arabicIndic.indexOf(character)}';
    });
    normalized = normalized.replaceAll('٬', '').replaceAll('٫', '.')
        .replaceAll('،', '.').replaceAll(',', '.');
    if (normalized.isEmpty) return null;
    final value = double.tryParse(normalized);
    return value != null && value.isFinite ? value : null;
  }

  static String formatAmount(double value) {
    if (!value.isFinite) return '—';
    final fixed = value.toStringAsFixed(value.abs() >= 1000 ? 2 : 4);
    final parts = fixed.split('.');
    final buffer = StringBuffer();
    for (var i = 0; i < parts.first.length; i++) {
      if (i > 0 && (parts.first.length - i) % 3 == 0) buffer.write('٬');
      buffer.write(parts.first[i]);
    }
    final fraction = parts.last.replaceFirst(RegExp(r'0+$'), '');
    return fraction.isEmpty ? buffer.toString() : '${buffer.toString()}٫$fraction';
  }
}
