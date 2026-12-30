enum BmiCategory {
  underweight,
  normal,
  overweight,
  obesity,
}

class BmiResult {
  const BmiResult({
    required this.bmi,
    required this.category,
    required this.weightKg,
    required this.heightCm,
    required this.minimumHealthyWeightKg,
    required this.maximumHealthyWeightKg,
  });

  final double bmi;
  final BmiCategory category;
  final double weightKg;
  final double heightCm;
  final double minimumHealthyWeightKg;
  final double maximumHealthyWeightKg;

  String get categoryLabel => switch (category) {
        BmiCategory.underweight => 'کمبود وزن',
        BmiCategory.normal => 'وزن طبیعی',
        BmiCategory.overweight => 'اضافه‌وزن',
        BmiCategory.obesity => 'چاقی',
      };

  String get guidance => switch (category) {
        BmiCategory.underweight =>
          'شاخص توده بدنی شما پایین‌تر از محدوده طبیعی است. برای ارزیابی علت و برنامه افزایش وزن سالم با متخصص تغذیه مشورت کنید.',
        BmiCategory.normal =>
          'شاخص توده بدنی شما در محدوده طبیعی بزرگسالان قرار دارد. حفظ عادت‌های غذایی و فعالیت بدنی متعادل را ادامه دهید.',
        BmiCategory.overweight =>
          'شاخص توده بدنی شما در محدوده اضافه‌وزن است. تغییرات تدریجی در تغذیه و فعالیت بدنی می‌تواند مفید باشد.',
        BmiCategory.obesity =>
          'شاخص توده بدنی شما در محدوده چاقی قرار دارد. برای ارزیابی دقیق‌تر و دریافت برنامه متناسب با شرایط خود با متخصص سلامت مشورت کنید.',
      };
}

abstract final class BmiCalculator {
  /// Adult BMI calculation. Height is supplied in centimetres and weight in kg.
  static BmiResult calculate({
    required double weightKg,
    required double heightCm,
  }) {
    if (!weightKg.isFinite || weightKg < 1 || weightKg > 500) {
      throw ArgumentError('وزن باید بین ۱ تا ۵۰۰ کیلوگرم باشد.');
    }
    if (!heightCm.isFinite || heightCm < 50 || heightCm > 250) {
      throw ArgumentError('قد باید بین ۵۰ تا ۲۵۰ سانتی‌متر باشد.');
    }

    final heightMeters = heightCm / 100;
    final bmi = weightKg / (heightMeters * heightMeters);
    if (!bmi.isFinite) {
      throw ArgumentError('محاسبه با این مقادیر امکان‌پذیر نیست.');
    }

    final category = bmi < 18.5
        ? BmiCategory.underweight
        : bmi < 25
            ? BmiCategory.normal
            : bmi < 30
                ? BmiCategory.overweight
                : BmiCategory.obesity;

    return BmiResult(
      bmi: bmi,
      category: category,
      weightKg: weightKg,
      heightCm: heightCm,
      minimumHealthyWeightKg: 18.5 * heightMeters * heightMeters,
      maximumHealthyWeightKg: 24.9 * heightMeters * heightMeters,
    );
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
    normalized = normalized
        .replaceAll('٬', '')
        .replaceAll('٫', '.')
        .replaceAll(',', '.');
    if (normalized.isEmpty) return null;
    final value = double.tryParse(normalized);
    return value != null && value.isFinite ? value : null;
  }

  static String format(double value, {int decimals = 1}) =>
      value.toStringAsFixed(decimals);
}
