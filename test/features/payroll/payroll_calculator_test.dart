import 'package:flutter_test/flutter_test.dart';
import 'package:pars_abzar/features/payroll/domain/payroll_calculator.dart';

PayrollInput input({
  int basic = 30000000,
  int seniority = 0,
  int housing = 0,
  int food = 0,
  int marriage = 0,
  int child = 0,
  int other = 0,
  int extraInsurable = 0,
  int taxExempt = 0,
  int days = 30,
  double overtime = 0,
  double night = 0,
  double friday = 0,
  PayrollShiftType shift = PayrollShiftType.none,
  int deductions = 0,
  int bonusDays = 365,
  int serviceDays = 365,
  int leaveDays = 0,
  int? benefitBasis,
  PayrollRules? rules,
}) =>
    PayrollInput(
      rules: rules ?? PayrollRules.year1405,
      daysInMonth: days,
      basicWage: basic,
      seniorityAllowance: seniority,
      housingAllowance: housing,
      foodAllowance: food,
      marriageAllowance: marriage,
      childAllowance: child,
      otherBenefits: other,
      additionalInsurablePay: extraInsurable,
      taxExemptBenefits: taxExempt,
      overtimeHours: overtime,
      nightHours: night,
      fridayHours: friday,
      shiftType: shift,
      otherDeductions: deductions,
      serviceDaysForBonus: bonusDays,
      totalServiceDays: serviceDays,
      unusedLeaveDays: leaveDays,
      endBenefitWageBasis: benefitBasis,
    );

void main() {
  group('PayrollCalculator detailed payslip', () {
    test('1405 monthly tax brackets use marginal rates', () {
      expect(PayrollCalculator.calculateProgressiveTax(40000000, PayrollRules.year1405), 0);
      expect(PayrollCalculator.calculateProgressiveTax(80000000, PayrollRules.year1405), 4000000);
      expect(PayrollCalculator.calculateProgressiveTax(100000000, PayrollRules.year1405), 7000000);
      expect(PayrollCalculator.calculateProgressiveTax(150000000, PayrollRules.year1405), 19000000);
    });

    test('1406 proposed brackets remain marked as draft', () {
      expect(PayrollCalculator.calculateProgressiveTax(70000000, PayrollRules.year1406Draft), 0);
      expect(PayrollCalculator.calculateProgressiveTax(100000000, PayrollRules.year1406Draft), 3000000);
      expect(PayrollCalculator.calculateProgressiveTax(200000000, PayrollRules.year1406Draft), 16000000);
      expect(PayrollRules.year1406Draft.isFinal, isFalse);
    });

    test('adds fixed wage components into gross pay', () {
      final result = PayrollCalculator.calculateDetailed(input(
        basic: 30000000,
        seniority: 1000000,
        housing: 900000,
        food: 2200000,
        marriage: 500000,
        child: 1600000,
        other: 800000,
      ));
      expect(result.grossPay, 37000000);
      expect(result.basicWage, 30000000);
      expect(result.seniorityAllowance, 1000000);
    });

    test('1405 statutory wage parameters include updated housing allowance', () {
      expect(PayrollRules.year1405.dailyMinimumWage, 554185);
      expect(PayrollRules.year1405.monthlyFoodAllowance, 2200000);
      expect(PayrollRules.year1405.monthlyHousingAllowance, 3000000);
      expect(PayrollRules.year1405.monthlyMarriageAllowance, 500000);
      expect(PayrollRules.year1405.childAllowancePerChild, 1662555);
    });

    test('insurance ceiling scales with actual payroll days', () {
      expect(PayrollRules.year1405.insuranceCeilingForDays(30), 116378850);
      expect(PayrollRules.year1405.insuranceCeilingForDays(31), 120258145);
      expect(PayrollRules.year1405.minimumWageForDays(31), 17179735);
    });

    test('employee and employer insurance are calculated separately', () {
      final result = PayrollCalculator.calculateDetailed(input(basic: 100000000));
      expect(result.insurablePay, 100000000);
      expect(result.employeeInsurance, 7000000);
      expect(result.employerSocialInsurance, 20000000);
      expect(result.unemploymentInsurance, 3000000);
      expect(result.employerInsurance, 23000000);
    });

    test('insurance base is capped at seven times daily minimum wage', () {
      final result = PayrollCalculator.calculateDetailed(input(basic: 150000000));
      expect(result.insuranceCeiling, 116378850);
      expect(result.employeeInsurance, (116378850 * .07).round());
    });

    test('two sevenths of employee insurance are deducted from taxable base', () {
      final result = PayrollCalculator.calculateDetailed(input(
        basic: 50000000,
        taxExempt: 1000000,
      ));
      expect(result.grossPay, 51000000);
      expect(result.taxableGross, 50000000);
      expect(result.taxablePay, 50000000 - (3500000 * 2 / 7).round());
    });

    test('overtime is calculated at 1.4 times hourly wage', () {
      final result = PayrollCalculator.calculateDetailed(input(basic: 30000000, overtime: 2));
      final expectedHourly = (30000000 / 30 / 7.33).round();
      expect(result.hourlyWage, expectedHourly);
      expect(result.overtimePay, (expectedHourly * 1.4 * 2).round());
    });

    test('work-related premiums are included in the insurable base', () {
      final result = PayrollCalculator.calculateDetailed(input(
        basic: 30000000,
        overtime: 1,
        night: 1,
        friday: 1,
        shift: PayrollShiftType.morningEvening,
      ));
      expect(result.insurablePay, 30000000 + result.overtimePay + result.nightPremium + result.fridayPremium + result.shiftPremium);
    });

    test('hourly wage basis uses the standard 30-day divisor', () {
      final result30 = PayrollCalculator.calculateDetailed(input(basic: 30000000, days: 30));
      final result31 = PayrollCalculator.calculateDetailed(input(basic: 30000000, days: 31));
      expect(result31.hourlyWage, result30.hourlyWage);
    });

    test('non-shift night premium is 35 percent', () {
      final result = PayrollCalculator.calculateDetailed(input(basic: 30000000, night: 3));
      expect(result.nightPremium, (result.hourlyWage * .35 * 3).round());
    });

    test('Friday premium is 40 percent', () {
      final result = PayrollCalculator.calculateDetailed(input(basic: 30000000, friday: 4));
      expect(result.fridayPremium, (result.hourlyWage * .4 * 4).round());
    });

    test('shift premium follows Labour Law shift categories', () {
      final wage = 30000000;
      expect(PayrollCalculator.calculateDetailed(input(basic: wage, shift: PayrollShiftType.morningEvening)).shiftPremium, 3000000);
      expect(PayrollCalculator.calculateDetailed(input(basic: wage, shift: PayrollShiftType.morningEveningNight)).shiftPremium, 4500000);
      expect(PayrollCalculator.calculateDetailed(input(basic: wage, shift: PayrollShiftType.eveningNight)).shiftPremium, 6750000);
    });

    test('annual bonus is capped at 90 days of minimum daily wage', () {
      final result = PayrollCalculator.calculateDetailed(input(basic: 60000000));
      expect(result.annualBonus, 554185 * 90);
    });

    test('annual bonus is prorated for service shorter than one year', () {
      final result = PayrollCalculator.calculateDetailed(input(basic: 60000000, bonusDays: 182));
      expect(result.annualBonus, ((554185 * 90) * 182 / 365).round());
    });

    test('explicit end-benefit wage basis overrides basic wage', () {
      final result = PayrollCalculator.calculateDetailed(input(
        basic: 30000000,
        benefitBasis: 45000000,
        serviceDays: 365,
      ));
      expect(result.severance, 45000000);
    });

    test('severance is calculated at one monthly wage per year of service', () {
      final result = PayrollCalculator.calculateDetailed(input(basic: 60000000, serviceDays: 730));
      expect(result.severance, 120000000);
    });

    test('unused leave payout uses daily wage basis', () {
      final result = PayrollCalculator.calculateDetailed(input(basic: 60000000, leaveDays: 10));
      expect(result.unusedLeavePay, 20000000);
    });

    test('other deductions reduce net pay but not gross pay', () {
      final result = PayrollCalculator.calculateDetailed(input(
        basic: 50000000,
        deductions: 1000000,
      ));
      expect(result.grossPay, 50000000);
      expect(result.otherDeductions, 1000000);
      expect(result.netPay, 50000000 - result.employeeInsurance - result.incomeTax - 1000000);
    });

    test('parses Persian and Arabic-Indic amounts', () {
      expect(PayrollCalculator.parseAmount('۱۲٬۳۴۵٬۶۷۸'), 12345678);
      expect(PayrollCalculator.parseAmount('١٢,٣٤٥'), 12345);
      expect(PayrollCalculator.parseAmount(''), 0);
    });

    test('parses decimal hours in Persian and Latin digits', () {
      expect(PayrollCalculator.parseHours('۱۲٫۵'), 12.5);
      expect(PayrollCalculator.parseHours('2.25'), 2.25);
      expect(PayrollCalculator.parseHours(''), 0);
    });

    test('rejects negative values and invalid day counts', () {
      expect(() => PayrollCalculator.calculateDetailed(input(basic: -1)), throwsArgumentError);
      expect(() => PayrollCalculator.calculateDetailed(input(days: 32)), throwsArgumentError);
      expect(() => PayrollCalculator.calculateDetailed(input(overtime: -1)), throwsArgumentError);
      expect(() => PayrollCalculator.parseAmount('-۱۲۳'), throwsArgumentError);
      expect(() => PayrollCalculator.parseHours('abc'), throwsArgumentError);
    });

    test('rejects tax-exempt benefits above gross pay and deductions above net pay', () {
      expect(() => PayrollCalculator.calculateDetailed(input(basic: 100, taxExempt: 101)), throwsArgumentError);
      expect(() => PayrollCalculator.calculateDetailed(input(basic: 100, deductions: 100)), throwsArgumentError);
    });
  });
}
