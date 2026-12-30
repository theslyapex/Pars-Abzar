import 'package:flutter_test/flutter_test.dart';
import 'package:pars_abzar/features/payroll/domain/payroll_calculator.dart';

void main() {
  group('PayrollCalculator', () {
    test('1405 monthly progressive brackets apply marginal rates', () {
      expect(PayrollCalculator.calculateProgressiveTax(40000000, PayrollRules.year1405), 0);
      expect(PayrollCalculator.calculateProgressiveTax(80000000, PayrollRules.year1405), 4000000);
      expect(PayrollCalculator.calculateProgressiveTax(100000000, PayrollRules.year1405), 7000000);
      expect(PayrollCalculator.calculateProgressiveTax(150000000, PayrollRules.year1405), 19000000);
    });

    test('1406 proposal has a distinct exemption and marginal brackets', () {
      expect(PayrollCalculator.calculateProgressiveTax(70000000, PayrollRules.year1406Draft), 0);
      expect(PayrollCalculator.calculateProgressiveTax(100000000, PayrollRules.year1406Draft), 3000000);
      expect(PayrollCalculator.calculateProgressiveTax(200000000, PayrollRules.year1406Draft), 16000000);
      expect(PayrollRules.year1406Draft.isFinal, isFalse);
    });

    test('calculates employee and employer insurance with a ceiling', () {
      final result = PayrollCalculator.calculate(
        grossPay: 150000000,
        insurablePay: 130000000,
        taxablePay: 150000000,
        insuranceCeiling: 100000000,
        rules: PayrollRules.year1405,
      );
      expect(result.insuranceBase, 100000000);
      expect(result.employeeInsurance, 7000000);
      expect(result.employerInsurance, 23000000);
    });

    test('calculates net pay and employer cost separately', () {
      final result = PayrollCalculator.calculate(
        grossPay: 60000000,
        insurablePay: 50000000,
        taxablePay: 60000000,
        insuranceCeiling: 200000000,
        rules: PayrollRules.year1405,
      );
      expect(result.employeeInsurance, 3500000);
      expect(result.incomeTax, 2000000);
      expect(result.netPay, 54500000);
      expect(result.employerCost, 71500000);
    });

    test('parses Persian and Arabic-Indic digits and separators', () {
      expect(PayrollCalculator.parseAmount('۱۲٬۳۴۵٬۶۷۸'), 12345678);
      expect(PayrollCalculator.parseAmount('١٢,٣٤٥'), 12345);
      expect(PayrollCalculator.parseAmount(''), 0);
      expect(() => PayrollCalculator.parseAmount('-۱۲۳'), throwsArgumentError);
    });

    test('subtracts additional deductions from net pay', () {
      final result = PayrollCalculator.calculate(
        grossPay: 50000000,
        insurablePay: 40000000,
        taxablePay: 40000000,
        otherDeductions: 1000000,
        rules: PayrollRules.year1405,
      );
      expect(result.netPay, 46200000);
      expect(result.otherDeductions, 1000000);
    });

    test('rejects invalid and inconsistent amounts', () {
      expect(() => PayrollCalculator.calculate(grossPay: -1, insurablePay: 0, taxablePay: 0, rules: PayrollRules.year1405), throwsArgumentError);
      expect(() => PayrollCalculator.calculate(grossPay: 100, insurablePay: 101, taxablePay: 0, rules: PayrollRules.year1405), throwsArgumentError);
      expect(() => PayrollCalculator.calculate(grossPay: 100, insurablePay: 0, taxablePay: 101, rules: PayrollRules.year1405), throwsArgumentError);
    });
  });
}
