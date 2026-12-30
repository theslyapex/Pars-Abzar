enum ContributionTiming { beginningOfMonth, endOfMonth }

class InvestmentSnapshot {
  const InvestmentSnapshot({
    required this.month,
    required this.balance,
    required this.totalContributed,
    required this.totalInterest,
  });

  final int month;
  final int balance;
  final int totalContributed;
  final int totalInterest;
}

class CompoundInterestResult {
  const CompoundInterestResult({
    required this.initialPrincipal,
    required this.monthlyContribution,
    required this.annualRatePercent,
    required this.months,
    required this.timing,
    required this.finalBalance,
    required this.totalContributed,
    required this.totalInterest,
    required this.effectiveAnnualRatePercent,
    required this.snapshots,
  });

  final int initialPrincipal;
  final int monthlyContribution;
  final double annualRatePercent;
  final int months;
  final ContributionTiming timing;
  final int finalBalance;
  final int totalContributed;
  final int totalInterest;
  final double effectiveAnnualRatePercent;
  final List<InvestmentSnapshot> snapshots;
}

abstract final class CompoundInterestCalculator {
  /// Monthly compounding with a nominal annual rate divided by 12.
  /// Monthly deposits are made either at the start or end of each month.
  /// All monetary values are rounded to whole toman at each monthly period.
  static CompoundInterestResult calculate({
    required double initialPrincipal,
    required double monthlyContribution,
    required double annualRatePercent,
    required int months,
    ContributionTiming timing = ContributionTiming.endOfMonth,
  }) {
    if (!initialPrincipal.isFinite ||
        initialPrincipal < 0 ||
        initialPrincipal > 1e15) {
      throw ArgumentError('سرمایه اولیه باید بین صفر تا ۱٬۰۰۰٬۰۰۰٬۰۰۰٬۰۰۰٬۰۰۰ تومان باشد.');
    }
    if (!monthlyContribution.isFinite ||
        monthlyContribution < 0 ||
        monthlyContribution > 1e15) {
      throw ArgumentError('واریز ماهانه باید عددی معتبر و غیرمنفی باشد.');
    }
    if (initialPrincipal.round() == 0 && monthlyContribution.round() == 0) {
      throw ArgumentError('سرمایه اولیه و واریز ماهانه نمی‌توانند هر دو صفر باشند.');
    }
    if (!annualRatePercent.isFinite ||
        annualRatePercent < 0 ||
        annualRatePercent > 1000) {
      throw ArgumentError('نرخ سود سالانه باید بین صفر تا ۱۰۰۰ درصد باشد.');
    }
    if (months < 1 || months > 960) {
      throw ArgumentError('مدت سرمایه‌گذاری باید بین ۱ تا ۹۶۰ ماه باشد.');
    }

    final initial = initialPrincipal.round();
    final contribution = monthlyContribution.round();
    final totalContributed = initial + contribution * months;
    if (totalContributed > 9e15) {
      throw ArgumentError('مجموع واریزی‌ها از محدوده قابل محاسبه خارج شده است.');
    }
    final monthlyRate = annualRatePercent / 1200;
    final effectiveAnnualRate =
        (monthlyRate == 0 ? 0.0 : _pow(1 + monthlyRate, 12) - 1) * 100;

    var balance = initial;
    var totalInterest = 0;
    final snapshots = <InvestmentSnapshot>[];

    for (var month = 1; month <= months; month++) {
      if (timing == ContributionTiming.beginningOfMonth) {
        balance += contribution;
      }

      final rawInterest = balance * monthlyRate;
      if (!rawInterest.isFinite || rawInterest < 0 || rawInterest > 9e15) {
        throw ArgumentError('سود دوره از محدوده قابل محاسبه خارج شده است.');
      }
      final interest = rawInterest.round();
      if (interest < 0 || interest > 9e15 || balance + interest > 9e15) {
        throw ArgumentError('مبلغ نهایی از محدوده قابل محاسبه خارج شده است.');
      }
      balance += interest;
      totalInterest += interest;

      if (timing == ContributionTiming.endOfMonth) {
        balance += contribution;
      }
      if (balance > 9e15) {
        throw ArgumentError('مبلغ نهایی از محدوده قابل محاسبه خارج شده است.');
      }

      if (!balance.isFinite || balance > 9e15 || totalInterest > 9e15) {
        throw ArgumentError('مبلغ نهایی از محدوده قابل محاسبه خارج شده است.');
      }

      if (month % 12 == 0 || month == months) {
        snapshots.add(InvestmentSnapshot(
          month: month,
          balance: balance,
          totalContributed: initial + contribution * month,
          totalInterest: totalInterest,
        ));
      }
    }

    return CompoundInterestResult(
      initialPrincipal: initial,
      monthlyContribution: contribution,
      annualRatePercent: annualRatePercent,
      months: months,
      timing: timing,
      finalBalance: balance,
      totalContributed: totalContributed,
      totalInterest: totalInterest,
      effectiveAnnualRatePercent: effectiveAnnualRate,
      snapshots: List.unmodifiable(snapshots),
    );
  }

  static double _pow(double base, int exponent) {
    var result = 1.0;
    for (var i = 0; i < exponent; i++) {
      result *= base;
      if (!result.isFinite) return double.infinity;
    }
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
    normalized = normalized
        .replaceAll('٬', '')
        .replaceAll('٫', '.')
        .replaceAll('،', '.')
        .replaceAll(',', '.');
    if (normalized.isEmpty) return null;
    final value = double.tryParse(normalized);
    return value != null && value.isFinite ? value : null;
  }

  static String formatAmount(int value) {
    final digits = value.toString();
    final buffer = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      if (i > 0 && (digits.length - i) % 3 == 0) buffer.write('٬');
      buffer.write(digits[i]);
    }
    return buffer.toString();
  }
}
