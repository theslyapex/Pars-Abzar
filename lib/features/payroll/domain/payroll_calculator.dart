enum PayrollTaxYear { year1405, year1406Draft }

class TaxBracket {
  const TaxBracket({required this.upperBound, required this.rate});
  final int? upperBound;
  final double rate;
}

class PayrollRules {
  const PayrollRules({
    required this.year,
    required this.title,
    required this.taxExemption,
    required this.brackets,
    required this.isFinal,
    required this.note,
  });

  final PayrollTaxYear year;
  final String title;
  final int taxExemption;
  final List<TaxBracket> brackets;
  final bool isFinal;
  final String note;

  static const year1405 = PayrollRules(
    year: PayrollTaxYear.year1405,
    title: '۱۴۰۵',
    taxExemption: 40000000,
    brackets: [
      TaxBracket(upperBound: 80000000, rate: .10),
      TaxBracket(upperBound: 100000000, rate: .15),
      TaxBracket(upperBound: 120000000, rate: .20),
      TaxBracket(upperBound: 140000000, rate: .25),
      TaxBracket(upperBound: null, rate: .30),
    ],
    isFinal: true,
    note: 'بر اساس احکام مالیاتی قانون بودجه ۱۴۰۵؛ معافیت ماهانه ۴۰ میلیون تومان.',
  );

  static const year1406Draft = PayrollRules(
    year: PayrollTaxYear.year1406Draft,
    title: '۱۴۰۶ (پیشنهادی)',
    taxExemption: 70000000,
    brackets: [
      TaxBracket(upperBound: 140000000, rate: .10),
      TaxBracket(upperBound: 200000000, rate: .15),
      TaxBracket(upperBound: 250000000, rate: .20),
      TaxBracket(upperBound: 300000000, rate: .25),
      TaxBracket(upperBound: null, rate: .30),
    ],
    isFinal: false,
    note: 'این ارقام از لایحه بودجه ۱۴۰۶ گزارش شده‌اند و تا تصویب و ابلاغ نهایی، قطعی نیستند.',
  );

  static PayrollRules forYear(PayrollTaxYear year) =>
      year == PayrollTaxYear.year1405 ? year1405 : year1406Draft;
}

class PayrollResult {
  const PayrollResult({
    required this.grossPay,
    required this.insurablePay,
    required this.taxablePay,
    required this.employeeInsurance,
    required this.employerInsurance,
    required this.incomeTax,
    required this.otherDeductions,
    required this.netPay,
    required this.employerCost,
    required this.insuranceBase,
    required this.taxYear,
  });

  final int grossPay;
  final int insurablePay;
  final int taxablePay;
  final int employeeInsurance;
  final int employerInsurance;
  final int incomeTax;
  final int otherDeductions;
  final int netPay;
  final int employerCost;
  final int insuranceBase;
  final PayrollRules taxYear;
}

abstract final class PayrollCalculator {
  static const employeeInsuranceRate = .07;
  static const employerInsuranceRate = .23;

  /// Monthly amounts are whole toman. Taxable and insurable bases are entered
  /// separately because exemptions and insurance treatment differ by pay item.
  static PayrollResult calculate({
    required int grossPay,
    required int insurablePay,
    required int taxablePay,
    int otherDeductions = 0,
    required PayrollRules rules,
    int? insuranceCeiling,
  }) {
    if (grossPay < 0 || insurablePay < 0 || taxablePay < 0 || otherDeductions < 0) {
      throw ArgumentError('مبالغ حقوق نمی‌توانند منفی باشند.');
    }
    if (grossPay > 1000000000000 ||
        insurablePay > 1000000000000 ||
        taxablePay > 1000000000000 || otherDeductions > 1000000000000) {
      throw ArgumentError('مبلغ واردشده از محدوده مجاز بیشتر است.');
    }
    if (insurablePay > grossPay || taxablePay > grossPay || otherDeductions > grossPay) {
      throw ArgumentError('مبنای بیمه و مالیات نباید از دریافتی ناخالص بیشتر باشد.');
    }
    if (insuranceCeiling != null && insuranceCeiling < 0) {
      throw ArgumentError('سقف مشمول بیمه نمی‌تواند منفی باشد.');
    }

    final insuranceBase = insuranceCeiling == null
        ? insurablePay
        : (insurablePay < insuranceCeiling ? insurablePay : insuranceCeiling);
    final employeeInsurance = (insuranceBase * employeeInsuranceRate).round();
    final employerInsurance = (insuranceBase * employerInsuranceRate).round();
    final incomeTax = calculateProgressiveTax(taxablePay, rules);
    final netPay = grossPay - employeeInsurance - incomeTax - otherDeductions;
    if (netPay < 0) {
      throw ArgumentError('مجموع کسورات از حقوق ناخالص بیشتر است.');
    }

    return PayrollResult(
      grossPay: grossPay,
      insurablePay: insurablePay,
      taxablePay: taxablePay,
      employeeInsurance: employeeInsurance,
      employerInsurance: employerInsurance,
      incomeTax: incomeTax,
      otherDeductions: otherDeductions,
      netPay: netPay,
      employerCost: grossPay + employerInsurance,
      insuranceBase: insuranceBase,
      taxYear: rules,
    );
  }

  static int calculateProgressiveTax(int taxablePay, PayrollRules rules) {
    if (taxablePay <= rules.taxExemption) return 0;
    var lowerBound = rules.taxExemption;
    var remaining = taxablePay;
    var tax = 0.0;

    for (final bracket in rules.brackets) {
      final upperBound = bracket.upperBound;
      final taxableInBand = upperBound == null
          ? remaining - lowerBound
          : (remaining < upperBound ? remaining : upperBound) - lowerBound;
      if (taxableInBand > 0) tax += taxableInBand * bracket.rate;
      if (upperBound == null || remaining <= upperBound) break;
      lowerBound = upperBound;
    }
    return tax.round();
  }

  static int parseAmount(String input) {
    var normalized = input.trim();
    const persian = '۰۱۲۳۴۵۶۷۸۹';
    const arabicIndic = '٠١٢٣٤٥٦٧٨٩';
    normalized = normalized.replaceAllMapped(RegExp('[۰-۹٠-٩]'), (match) {
      final char = match.group(0)!;
      final index = persian.indexOf(char);
      return index >= 0 ? '$index' : '${arabicIndic.indexOf(char)}';
    });
    normalized = normalized.replaceAll('٬', '').replaceAll(',', '').replaceAll('،', '').replaceAll(' ', '');
    if (normalized.isEmpty) return 0;
    if (RegExp(r'[^0-9]').hasMatch(normalized)) {
      throw ArgumentError('مبلغ را فقط با رقم وارد کنید.');
    }
    final value = int.tryParse(normalized);
    if (value == null) throw ArgumentError('عدد واردشده معتبر نیست.');
    return value;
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
