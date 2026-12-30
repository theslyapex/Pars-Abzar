class UnitDefinition {
  const UnitDefinition({required this.id, required this.name, required this.symbol, this.toBaseFactor = 1});
  final String id;
  final String name;
  final String symbol;
  final double toBaseFactor;
}

class UnitCategory {
  const UnitCategory({required this.id, required this.name, required this.units, this.isTemperature = false});
  final String id;
  final String name;
  final List<UnitDefinition> units;
  final bool isTemperature;
  UnitDefinition unit(String id) => units.firstWhere((item) => item.id == id);
}

abstract final class UnitConverter {
  static const categories = <UnitCategory>[
    UnitCategory(id: 'length', name: 'طول و مسافت', units: [
      UnitDefinition(id: 'mm', name: 'میلی‌متر', symbol: 'mm', toBaseFactor: .001),
      UnitDefinition(id: 'cm', name: 'سانتی‌متر', symbol: 'cm', toBaseFactor: .01),
      UnitDefinition(id: 'm', name: 'متر', symbol: 'm'),
      UnitDefinition(id: 'km', name: 'کیلومتر', symbol: 'km', toBaseFactor: 1000),
      UnitDefinition(id: 'in', name: 'اینچ', symbol: 'in', toBaseFactor: .0254),
      UnitDefinition(id: 'ft', name: 'فوت', symbol: 'ft', toBaseFactor: .3048),
      UnitDefinition(id: 'yd', name: 'یارد', symbol: 'yd', toBaseFactor: .9144),
      UnitDefinition(id: 'mi', name: 'مایل', symbol: 'mi', toBaseFactor: 1609.344),
    ]),
    UnitCategory(id: 'mass', name: 'جرم و وزن', units: [
      UnitDefinition(id: 'mg', name: 'میلی‌گرم', symbol: 'mg', toBaseFactor: .001),
      UnitDefinition(id: 'g', name: 'گرم', symbol: 'g'),
      UnitDefinition(id: 'kg', name: 'کیلوگرم', symbol: 'kg', toBaseFactor: 1000),
      UnitDefinition(id: 't', name: 'تن', symbol: 't', toBaseFactor: 1000000),
      UnitDefinition(id: 'oz', name: 'اونس', symbol: 'oz', toBaseFactor: 28.349523125),
      UnitDefinition(id: 'lb', name: 'پوند', symbol: 'lb', toBaseFactor: 453.59237),
    ]),
    UnitCategory(id: 'volume', name: 'حجم', units: [
      UnitDefinition(id: 'ml', name: 'میلی‌لیتر', symbol: 'mL', toBaseFactor: .001),
      UnitDefinition(id: 'l', name: 'لیتر', symbol: 'L'),
      UnitDefinition(id: 'm3', name: 'متر مکعب', symbol: 'm³', toBaseFactor: 1000),
      UnitDefinition(id: 'gal_us', name: 'گالن آمریکایی', symbol: 'US gal', toBaseFactor: 3.785411784),
      UnitDefinition(id: 'cup_us', name: 'پیمانه آمریکایی', symbol: 'US cup', toBaseFactor: .2365882365),
    ]),
    UnitCategory(id: 'temperature', name: 'دما', isTemperature: true, units: [
      UnitDefinition(id: 'c', name: 'سلسیوس', symbol: '°C'),
      UnitDefinition(id: 'f', name: 'فارنهایت', symbol: '°F'),
      UnitDefinition(id: 'k', name: 'کلوین', symbol: 'K'),
    ]),
    UnitCategory(id: 'speed', name: 'سرعت', units: [
      UnitDefinition(id: 'mps', name: 'متر بر ثانیه', symbol: 'm/s'),
      UnitDefinition(id: 'kph', name: 'کیلومتر بر ساعت', symbol: 'km/h', toBaseFactor: 1 / 3.6),
      UnitDefinition(id: 'mph', name: 'مایل بر ساعت', symbol: 'mph', toBaseFactor: .44704),
      UnitDefinition(id: 'knot', name: 'گره دریایی', symbol: 'kn', toBaseFactor: .514444444444),
    ]),
  ];

  static UnitCategory category(String id) => categories.firstWhere((item) => item.id == id);

  static double convert({required double value, required String categoryId, required String fromUnitId, required String toUnitId}) {
    if (!value.isFinite) throw ArgumentError('مقدار باید یک عدد معتبر باشد.');
    final selectedCategory = category(categoryId);
    final from = selectedCategory.unit(fromUnitId);
    final to = selectedCategory.unit(toUnitId);

    if (selectedCategory.isTemperature) {
      if (from.id == 'k' && value < 0) throw ArgumentError('دما بر حسب کلوین نمی‌تواند منفی باشد.');
      final celsius = switch (from.id) {
        'c' => value,
        'f' => (value - 32) * 5 / 9,
        'k' => value - 273.15,
        _ => throw ArgumentError('واحد مبدأ دما معتبر نیست.'),
      };
      if (celsius < -273.15) throw ArgumentError('دما نمی‌تواند پایین‌تر از صفر مطلق باشد.');
      return switch (to.id) {
        'c' => celsius,
        'f' => celsius * 9 / 5 + 32,
        'k' => celsius + 273.15,
        _ => throw ArgumentError('واحد مقصد دما معتبر نیست.'),
      };
    }
    final converted = value * from.toBaseFactor / to.toBaseFactor;
    if (!converted.isFinite) throw ArgumentError('نتیجه تبدیل خارج از محدوده قابل محاسبه است.');
    return converted;
  }

  static double? parse(String input) {
    const persian = '۰۱۲۳۴۵۶۷۸۹';
    const arabicIndic = '٠١٢٣٤٥٦٧٨٩';
    final normalized = input.trim().replaceAllMapped(RegExp('[۰-۹٠-٩]'), (match) {
      final character = match.group(0)!;
      final index = persian.indexOf(character);
      return index >= 0 ? '$index' : '${arabicIndic.indexOf(character)}';
    }).replaceAll('٫', '.').replaceAll(',', '.');
    if (normalized.isEmpty) return null;
    final value = double.tryParse(normalized);
    return value != null && value.isFinite ? value : null;
  }

  static String format(double value) {
    if (!value.isFinite) return '—';
    final fixed = value.toStringAsFixed(12);
    final trimmed = fixed.replaceFirst(RegExp(r'\.0+$'), '').replaceFirst(RegExp(r'(\.\d*?)0+$'), r'$1');
    return trimmed == '-0' ? '0' : trimmed;
  }
}
