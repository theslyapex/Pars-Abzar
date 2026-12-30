class LoanInstallment {
  const LoanInstallment({
    required this.number,
    required this.payment,
    required this.principal,
    required this.interest,
    required this.remainingBalance,
  });

  final int number;
  final int payment;
  final int principal;
  final int interest;
  final int remainingBalance;
}

class LoanResult {
  const LoanResult({
    required this.principal,
    required this.annualRatePercent,
    required this.months,
    required this.monthlyPayment,
    required this.totalPrincipal,
    required this.totalInterest,
    required this.totalRepayment,
    required this.feeAmount,
    required this.totalCost,
    required this.installments,
  });

  final int principal;
  final double annualRatePercent;
  final int months;
  final int monthlyPayment;
  final int totalPrincipal;
  final int totalInterest;
  final int totalRepayment;
  final int feeAmount;
  final int totalCost;
  final List<LoanInstallment> installments;
}

abstract final class LoanCalculator {
  /// Calculates a fixed-payment amortizing loan. All monetary values are in
  /// whole toman. A one-time fee is kept separate from the installment plan.
  static LoanResult calculate({
    required double principal,
    required double annualRatePercent,
    required int months,
    double feeAmount = 0,
  }) {
    if (!principal.isFinite || principal <= 0 || principal > 1e15) {
      throw ArgumentError('مبلغ وام باید عددی بزرگ‌تر از صفر و در محدوده مجاز باشد.');
    }
    if (!annualRatePercent.isFinite ||
        annualRatePercent < 0 ||
        annualRatePercent > 1000) {
      throw ArgumentError('نرخ سود سالانه باید بین صفر تا ۱۰۰۰ درصد باشد.');
    }
    if (months < 1 || months > 600) {
      throw ArgumentError('مدت بازپرداخت باید بین ۱ تا ۶۰۰ ماه باشد.');
    }
    if (!feeAmount.isFinite || feeAmount < 0 || feeAmount > 1e15) {
      throw ArgumentError('کارمزد باید عددی معتبر و غیرمنفی باشد.');
    }

    final amount = principal.round();
    final fee = feeAmount.round();
    if (amount < 1) {
      throw ArgumentError('مبلغ وام پس از گرد کردن باید حداقل یک تومان باشد.');
    }
    final monthlyRate = annualRatePercent / 1200;
    final factor = monthlyRate == 0
        ? 1.0
        : _pow(1 + monthlyRate, months);
    final rawPayment = monthlyRate == 0
        ? amount / months
        : amount * monthlyRate * factor / (factor - 1);

    if (!rawPayment.isFinite || rawPayment > 1e15) {
      throw ArgumentError('مقادیر واردشده نتیجه‌ای خارج از محدوده محاسبه ایجاد می‌کنند.');
    }

    final regularPayment = rawPayment.round();
    var balance = amount;
    var totalInterest = 0;
    var totalRepayment = 0;
    final installments = <LoanInstallment>[];

    for (var index = 1; index <= months; index++) {
      final interest = (balance * monthlyRate).round();
      final isLast = index == months;
      final principalPaid = isLast
          ? balance
          : (regularPayment - interest).clamp(0, balance).toInt();
      final payment = principalPaid + interest;
      balance -= principalPaid;
      totalInterest += interest;
      totalRepayment += payment;
      installments.add(LoanInstallment(
        number: index,
        payment: payment,
        principal: principalPaid,
        interest: interest,
        remainingBalance: balance,
      ));
    }

    return LoanResult(
      principal: amount,
      annualRatePercent: annualRatePercent,
      months: months,
      monthlyPayment: regularPayment,
      totalPrincipal: amount,
      totalInterest: totalInterest,
      totalRepayment: totalRepayment,
      feeAmount: fee,
      totalCost: totalRepayment + fee,
      installments: List.unmodifiable(installments),
    );
  }

  static double _pow(double base, int exponent) {
    var result = 1.0;
    for (var i = 0; i < exponent; i++) {
      result *= base;
    }
    return result;
  }

  static double? parseNumber(String input) {
    var normalized = input.trim();
    const persian = '۰۱۲۳۴۵۶۷۸۹';
    const arabicIndic = '٠١٢٣٤٥٦٧٨٩';
    normalized = normalized.replaceAllMapped(RegExp('[۰-۹٠-٩]'), (match) {
      final char = match.group(0)!;
      final index = persian.indexOf(char);
      return index >= 0 ? '$index' : '${arabicIndic.indexOf(char)}';
    });
    normalized = normalized
        .replaceAll('٬', '')
        .replaceAll('،', '.')
        .replaceAll('٫', '.')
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
