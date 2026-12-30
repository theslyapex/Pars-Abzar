enum PayrollTaxYear { year1405, year1406Draft }

enum PayrollShiftType {
  none,
  morningEvening,
  morningEveningNight,
  eveningNight,
}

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
    required this.dailyMinimumWage,
    required this.dailySeniority,
    required this.monthlyFoodAllowance,
    required this.monthlyHousingAllowance,
    required this.monthlyMarriageAllowance,
    required this.childAllowancePerChild,
  });

  final PayrollTaxYear year;
  final String title;
  final int taxExemption;
  final List<TaxBracket> brackets;
  final bool isFinal;
  final String note;
  final int dailyMinimumWage;
  final int dailySeniority;
  final int monthlyFoodAllowance;
  final int monthlyHousingAllowance;
  final int monthlyMarriageAllowance;
  final int childAllowancePerChild;

  int insuranceCeilingForDays(int days) => dailyMinimumWage * 7 * days;
  int minimumWageForDays(int days) => dailyMinimumWage * days;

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
    note: 'قواعد سال ۱۴۰۵ مصوب است. ارقام مزایای پایه بر اساس بخشنامه مزد و بیمه ۱۴۰۵ هستند و قابل ویرایش‌اند.',
    dailyMinimumWage: 554185,
    dailySeniority: 16667,
    monthlyFoodAllowance: 2200000,
    monthlyHousingAllowance: 3000000,
    monthlyMarriageAllowance: 500000,
    childAllowancePerChild: 1662555,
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
    note: 'سناریوی پیشنهادی ۱۴۰۶ است و تا تصویب و ابلاغ قانون بودجه ۱۴۰۶، قطعی نیست. ارقام مزایای کارگری همچنان بر اساس پارامترهای سال ۱۴۰۵ نمایش داده می‌شوند.',
    dailyMinimumWage: 554185,
    dailySeniority: 16667,
    monthlyFoodAllowance: 2200000,
    monthlyHousingAllowance: 900000,
    monthlyMarriageAllowance: 500000,
    childAllowancePerChild: 1662555,
  );

  static PayrollRules forYear(PayrollTaxYear year) =>
      year == PayrollTaxYear.year1405 ? year1405 : year1406Draft;
}

class PayrollInput {
  const PayrollInput({
    required this.rules,
    this.daysInMonth = 30,
    this.basicWage = 16625550,
    this.seniorityAllowance = 0,
    this.housingAllowance = 3000000,
    this.foodAllowance = 2200000,
    this.marriageAllowance = 0,
    this.childAllowance = 0,
    this.otherBenefits = 0,
    this.additionalInsurablePay = 0,
    this.taxExemptBenefits = 0,
    this.overtimeHours = 0,
    this.nightHours = 0,
    this.fridayHours = 0,
    this.shiftType = PayrollShiftType.none,
    this.otherDeductions = 0,
    this.serviceDaysForBonus = 365,
    this.totalServiceDays = 365,
    this.unusedLeaveDays = 0,
    this.endBenefitWageBasis,
  });

  final PayrollRules rules;
  final int daysInMonth;
  final int basicWage;
  final int seniorityAllowance;
  final int housingAllowance;
  final int foodAllowance;
  final int marriageAllowance;
  final int childAllowance;
  final int otherBenefits;
  final int additionalInsurablePay;
  final int taxExemptBenefits;
  final double overtimeHours;
  final double nightHours;
  final double fridayHours;
  final PayrollShiftType shiftType;
  final int otherDeductions;
  final int serviceDaysForBonus;
  final int totalServiceDays;
  final int unusedLeaveDays;
  final int? endBenefitWageBasis;
}

class PayrollResult {
  const PayrollResult({
    required this.grossPay,
    required this.basicWage,
    required this.seniorityAllowance,
    required this.housingAllowance,
    required this.foodAllowance,
    required this.marriageAllowance,
    required this.childAllowance,
    required this.otherBenefits,
    required this.taxExemptBenefits,
    required this.insurablePay,
    required this.taxableGross,
    required this.taxablePay,
    required this.employeeInsurance,
    required this.employerInsurance,
    required this.employerSocialInsurance,
    required this.unemploymentInsurance,
    required this.incomeTax,
    required this.otherDeductions,
    required this.netPay,
    required this.employerCost,
    required this.insuranceCeiling,
    required this.minimumWage,
    required this.hourlyWage,
    required this.overtimePay,
    required this.nightPremium,
    required this.fridayPremium,
    required this.shiftPremium,
    required this.annualBonus,
    required this.severance,
    required this.unusedLeavePay,
    required this.taxYear,
  });

  final int grossPay;
  final int basicWage;
  final int seniorityAllowance;
  final int housingAllowance;
  final int foodAllowance;
  final int marriageAllowance;
  final int childAllowance;
  final int otherBenefits;
  final int taxExemptBenefits;
  final int insurablePay;
  final int taxableGross;
  final int taxablePay;
  final int employeeInsurance;
  final int employerInsurance;
  final int employerSocialInsurance;
  final int unemploymentInsurance;
  final int incomeTax;
  final int otherDeductions;
  final int netPay;
  final int employerCost;
  final int insuranceCeiling;
  final int minimumWage;
  final int hourlyWage;
  final int overtimePay;
  final int nightPremium;
  final int fridayPremium;
  final int shiftPremium;
  final int annualBonus;
  final int severance;
  final int unusedLeavePay;
  final PayrollRules taxYear;
}

abstract final class PayrollCalculator {
  static const employeeInsuranceRate = .07;
  static const employerSocialInsuranceRate = .20;
  static const unemploymentInsuranceRate = .03;
  static const employerInsuranceRate = employerSocialInsuranceRate + unemploymentInsuranceRate;
  static const monthlyHoursFactor = 7.33;

  static double shiftRate(PayrollShiftType type) => switch (type) {
        PayrollShiftType.none => 0,
        PayrollShiftType.morningEvening => .10,
        PayrollShiftType.morningEveningNight => .15,
        PayrollShiftType.eveningNight => .225,
      };

  static PayrollResult calculateDetailed(PayrollInput input) {
    final values = [
      input.basicWage,
      input.seniorityAllowance,
      input.housingAllowance,
      input.foodAllowance,
      input.marriageAllowance,
      input.childAllowance,
      input.otherBenefits,
      input.additionalInsurablePay,
      input.taxExemptBenefits,
      input.otherDeductions,
    ];
    if (values.any((value) => value < 0)) {
      throw ArgumentError('مبالغ حقوق و مزایا نمی‌توانند منفی باشند.');
    }
    if (values.any((value) => value > 1000000000000)) {
      throw ArgumentError('مبلغ واردشده از محدوده مجاز بیشتر است.');
    }
    if (input.daysInMonth < 1 || input.daysInMonth > 31) {
      throw ArgumentError('روزهای کارکرد ماه باید بین ۱ تا ۳۱ باشد.');
    }
    if (input.serviceDaysForBonus < 0 || input.serviceDaysForBonus > 366 ||
        input.totalServiceDays < 0 || input.totalServiceDays > 36500 ||
        input.unusedLeaveDays < 0 || input.unusedLeaveDays > 366) {
      throw ArgumentError('روزهای سابقه، عیدی یا مرخصی معتبر نیست.');
    }
    final hours = [input.overtimeHours, input.nightHours, input.fridayHours];
    if (hours.any((value) => !value.isFinite || value < 0 || value > 744)) {
      throw ArgumentError('تعداد ساعت واردشده معتبر نیست.');
    }

    final wageBasis = input.basicWage + input.seniorityAllowance;
    final hourlyWage = (wageBasis / 30 / monthlyHoursFactor).round();
    final overtimePay = (hourlyWage * 1.4 * input.overtimeHours).round();
    final nightPremium = (hourlyWage * .35 * input.nightHours).round();
    final fridayPremium = (hourlyWage * .4 * input.fridayHours).round();
    final shiftPremium = (wageBasis * shiftRate(input.shiftType)).round();

    final grossPay = input.basicWage +
        input.seniorityAllowance +
        input.housingAllowance +
        input.foodAllowance +
        input.marriageAllowance +
        input.childAllowance +
        input.otherBenefits +
        input.additionalInsurablePay +
        input.taxExemptBenefits +
        overtimePay +
        nightPremium +
        fridayPremium +
        shiftPremium;

    if (input.taxExemptBenefits > grossPay) {
      throw ArgumentError('مزایای معاف از مالیات نمی‌تواند از کل دریافتی بیشتر باشد.');
    }

    final insurablePay = input.basicWage +
        input.seniorityAllowance +
        input.housingAllowance +
        input.foodAllowance +
        input.marriageAllowance +
        input.additionalInsurablePay +
        overtimePay +
        nightPremium +
        fridayPremium +
        shiftPremium;
    final insuranceCeiling = input.rules.insuranceCeilingForDays(input.daysInMonth);
    final insuranceBase = insurablePay < insuranceCeiling ? insurablePay : insuranceCeiling;
    final employeeInsurance = (insuranceBase * employeeInsuranceRate).round();
    final employerSocialInsurance = (insuranceBase * employerSocialInsuranceRate).round();
    final unemploymentInsurance = (insuranceBase * unemploymentInsuranceRate).round();
    final employerInsurance = employerSocialInsurance + unemploymentInsurance;

    // Under the tax circular, 2/7 of the employee's Social Security share
    // is deductible from salary income for tax calculation.
    final insuranceTaxDeduction = (employeeInsurance * 2 / 7).round();
    final taxableGross = grossPay - input.taxExemptBenefits;
    final taxablePay = (taxableGross - insuranceTaxDeduction).clamp(0, 1000000000000).toInt();
    final incomeTax = calculateProgressiveTax(taxablePay, input.rules);

    final netPay = grossPay - employeeInsurance - incomeTax - input.otherDeductions;
    if (netPay < 0) {
      throw ArgumentError('مجموع کسورات از حقوق ناخالص بیشتر است.');
    }

    final benefitWageBasis = input.endBenefitWageBasis ?? wageBasis;
    if (benefitWageBasis < 0 || benefitWageBasis > 1000000000000) {
      throw ArgumentError('مزد مبنای مزایای پایان کار معتبر نیست.');
    }
    final dailyWage = benefitWageBasis / 30;
    final annualBonusCap = input.rules.dailyMinimumWage * 90;
    final fullYearBonus = (dailyWage * 60).round().clamp(0, annualBonusCap).toInt();
    final annualBonus = (fullYearBonus * input.serviceDaysForBonus / 365).round();
    final severance = (benefitWageBasis * input.totalServiceDays / 365).round();
    final unusedLeavePay = (dailyWage * input.unusedLeaveDays).round();

    return PayrollResult(
      grossPay: grossPay,
      basicWage: input.basicWage,
      seniorityAllowance: input.seniorityAllowance,
      housingAllowance: input.housingAllowance,
      foodAllowance: input.foodAllowance,
      marriageAllowance: input.marriageAllowance,
      childAllowance: input.childAllowance,
      otherBenefits: input.otherBenefits + input.additionalInsurablePay,
      taxExemptBenefits: input.taxExemptBenefits,
      insurablePay: insurablePay,
      taxableGross: taxableGross,
      taxablePay: taxablePay,
      employeeInsurance: employeeInsurance,
      employerInsurance: employerInsurance,
      employerSocialInsurance: employerSocialInsurance,
      unemploymentInsurance: unemploymentInsurance,
      incomeTax: incomeTax,
      otherDeductions: input.otherDeductions,
      netPay: netPay,
      employerCost: grossPay + employerInsurance,
      insuranceCeiling: insuranceCeiling,
      minimumWage: input.rules.minimumWageForDays(input.daysInMonth),
      hourlyWage: hourlyWage,
      overtimePay: overtimePay,
      nightPremium: nightPremium,
      fridayPremium: fridayPremium,
      shiftPremium: shiftPremium,
      annualBonus: annualBonus,
      severance: severance,
      unusedLeavePay: unusedLeavePay,
      taxYear: input.rules,
    );
  }

  static int calculateProgressiveTax(int taxablePay, PayrollRules rules) {
    if (taxablePay <= rules.taxExemption) return 0;
    var lowerBound = rules.taxExemption;
    var tax = 0.0;

    for (final bracket in rules.brackets) {
      final upperBound = bracket.upperBound;
      final taxableInBand = upperBound == null
          ? taxablePay - lowerBound
          : (taxablePay < upperBound ? taxablePay : upperBound) - lowerBound;
      if (taxableInBand > 0) tax += taxableInBand * bracket.rate;
      if (upperBound == null || taxablePay <= upperBound) break;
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

  static double parseHours(String input) {
    var normalized = input.trim();
    const persian = '۰۱۲۳۴۵۶۷۸۹';
    const arabicIndic = '٠١٢٣٤٥٦٧٨٩';
    normalized = normalized.replaceAllMapped(RegExp('[۰-۹٠-٩]'), (match) {
      final char = match.group(0)!;
      final index = persian.indexOf(char);
      return index >= 0 ? '$index' : '${arabicIndic.indexOf(char)}';
    });
    normalized = normalized.replaceAll(',', '.').replaceAll('٫', '.').replaceAll(' ', '');
    if (normalized.isEmpty) return 0;
    final value = double.tryParse(normalized);
    if (value == null) throw ArgumentError('تعداد ساعت معتبر نیست.');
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
