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
    UnitCategory(id: 'area', name: 'مساحت', units: [
      UnitDefinition(id: 'mm2', name: 'میلی‌متر مربع', symbol: 'mm²', toBaseFactor: 0.000001),
      UnitDefinition(id: 'cm2', name: 'سانتی‌متر مربع', symbol: 'cm²', toBaseFactor: 0.0001),
      UnitDefinition(id: 'm2', name: 'متر مربع', symbol: 'm²'),
      UnitDefinition(id: 'km2', name: 'کیلومتر مربع', symbol: 'km²', toBaseFactor: 1000000),
      UnitDefinition(id: 'hectare', name: 'هکتار', symbol: 'ha', toBaseFactor: 10000),
      UnitDefinition(id: 'acre', name: 'ایکِر', symbol: 'acre', toBaseFactor: 4046.8564224),
      UnitDefinition(id: 'ft2', name: 'فوت مربع', symbol: 'ft²', toBaseFactor: 0.09290304),
    ]),
    UnitCategory(id: 'pressure', name: 'فشار', units: [
      UnitDefinition(id: 'pa', name: 'پاسکال', symbol: 'Pa'),
      UnitDefinition(id: 'kpa', name: 'کیلوپاسکال', symbol: 'kPa', toBaseFactor: 1000),
      UnitDefinition(id: 'mpa', name: 'مگاپاسکال', symbol: 'MPa', toBaseFactor: 1000000),
      UnitDefinition(id: 'bar', name: 'بار', symbol: 'bar', toBaseFactor: 100000),
      UnitDefinition(id: 'atm', name: 'اتمسفر استاندارد', symbol: 'atm', toBaseFactor: 101325),
      UnitDefinition(id: 'psi', name: 'پوند بر اینچ مربع', symbol: 'psi', toBaseFactor: 6894.757293168),
      UnitDefinition(id: 'mmhg', name: 'میلی‌متر جیوه', symbol: 'mmHg', toBaseFactor: 133.322387415),
    ]),
    UnitCategory(id: 'time', name: 'زمان', units: [
      UnitDefinition(id: 'ms', name: 'میلی‌ثانیه', symbol: 'ms', toBaseFactor: 0.001),
      UnitDefinition(id: 's', name: 'ثانیه', symbol: 's'),
      UnitDefinition(id: 'min', name: 'دقیقه', symbol: 'min', toBaseFactor: 60),
      UnitDefinition(id: 'h', name: 'ساعت', symbol: 'h', toBaseFactor: 3600),
      UnitDefinition(id: 'day', name: 'روز', symbol: 'd', toBaseFactor: 86400),
      UnitDefinition(id: 'week', name: 'هفته', symbol: 'wk', toBaseFactor: 604800),
    ]),
    UnitCategory(id: 'energy', name: 'انرژی', units: [
      UnitDefinition(id: 'j', name: 'ژول', symbol: 'J'),
      UnitDefinition(id: 'mj', name: 'میلی‌ژول', symbol: 'mJ', toBaseFactor: 0.001),
      UnitDefinition(id: 'kj', name: 'کیلوژول', symbol: 'kJ', toBaseFactor: 1000),
      UnitDefinition(id: 'cal', name: 'کالری', symbol: 'cal', toBaseFactor: 4.184),
      UnitDefinition(id: 'kcal', name: 'کیلوکالری', symbol: 'kcal', toBaseFactor: 4184),
      UnitDefinition(id: 'wh', name: 'وات‌ساعت', symbol: 'Wh', toBaseFactor: 3600),
      UnitDefinition(id: 'kwh', name: 'کیلووات‌ساعت', symbol: 'kWh', toBaseFactor: 3600000),
      UnitDefinition(id: 'ev', name: 'الکترون‌ولت', symbol: 'eV', toBaseFactor: 1.602176634e-19),
    ]),
    UnitCategory(id: 'power', name: 'توان', units: [
      UnitDefinition(id: 'w', name: 'وات', symbol: 'W'),
      UnitDefinition(id: 'mw', name: 'میلی‌وات', symbol: 'mW', toBaseFactor: 0.001),
      UnitDefinition(id: 'kw', name: 'کیلووات', symbol: 'kW', toBaseFactor: 1000),
      UnitDefinition(id: 'megaw', name: 'مگاوات', symbol: 'MW', toBaseFactor: 1000000),
      UnitDefinition(id: 'hp', name: 'اسب بخار مکانیکی', symbol: 'hp', toBaseFactor: 745.699871582),
    ]),
    UnitCategory(id: 'force', name: 'نیرو', units: [
      UnitDefinition(id: 'n', name: 'نیوتن', symbol: 'N'),
      UnitDefinition(id: 'mn', name: 'میلی‌نیوتن', symbol: 'mN', toBaseFactor: 0.001),
      UnitDefinition(id: 'kn', name: 'کیلونیوتن', symbol: 'kN', toBaseFactor: 1000),
      UnitDefinition(id: 'kgf', name: 'کیلوگرم‌نیرو', symbol: 'kgf', toBaseFactor: 9.80665),
      UnitDefinition(id: 'lbf', name: 'پوند-نیرو', symbol: 'lbf', toBaseFactor: 4.4482216152605),
    ]),
    UnitCategory(id: 'density', name: 'چگالی', units: [
      UnitDefinition(id: 'kgm3', name: 'کیلوگرم بر متر مکعب', symbol: 'kg/m³'),
      UnitDefinition(id: 'gcm3', name: 'گرم بر سانتی‌متر مکعب', symbol: 'g/cm³', toBaseFactor: 1000),
      UnitDefinition(id: 'gml', name: 'گرم بر میلی‌لیتر', symbol: 'g/mL', toBaseFactor: 1000),
      UnitDefinition(id: 'kgl', name: 'کیلوگرم بر لیتر', symbol: 'kg/L', toBaseFactor: 1000),
      UnitDefinition(id: 'gl', name: 'گرم بر لیتر', symbol: 'g/L', toBaseFactor: 1),
      UnitDefinition(id: 'lbft3', name: 'پوند بر فوت مکعب', symbol: 'lb/ft³', toBaseFactor: 16.01846337),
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
    if (value != 0 && (value.abs() < 0.00000001 || value.abs() >= 1000000000000)) {
      return value.toString();
    }
    final fixed = value.toStringAsFixed(12);
    final trimmed = fixed.replaceFirst(RegExp(r'\.0+$'), '').replaceFirst(RegExp(r'(\.\d*?)0+$'), r'$1');
    return trimmed == '-0' ? '0' : trimmed;
  }
}
