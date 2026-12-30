import 'package:flutter_test/flutter_test.dart';
import 'package:pars_abzar/features/calculator/domain/loan_calculator.dart';

void main() {
  group('LoanCalculator', () {
    test('calculates zero-interest installments', () {
      final result = LoanCalculator.calculate(principal: 12000000, annualRatePercent: 0, months: 12);
      expect(result.monthlyPayment, 1000000);
      expect(result.totalInterest, 0);
      expect(result.totalRepayment, 12000000);
      expect(result.installments.last.remainingBalance, 0);
    });

    test('calculates a conventional amortizing loan', () {
      final result = LoanCalculator.calculate(principal: 100000000, annualRatePercent: 18, months: 12);
      expect(result.monthlyPayment, closeTo(9168000, 10000));
      expect(result.installments.length, 12);
      expect(result.totalInterest, greaterThan(0));
      expect(result.totalRepayment, result.principal + result.totalInterest);
    });

    test('final installment clears the remaining balance exactly', () {
      final result = LoanCalculator.calculate(principal: 75000000, annualRatePercent: 23, months: 37);
      expect(result.installments.last.remainingBalance, 0);
      expect(result.installments.last.principal,
          result.installments[result.installments.length - 2].remainingBalance);
      expect(result.installments.fold<int>(0, (sum, item) => sum + item.principal), 75000000);
    });

    test('keeps one-time fee separate from installments', () {
      final result = LoanCalculator.calculate(principal: 50000000, annualRatePercent: 12, months: 24, feeAmount: 500000);
      expect(result.feeAmount, 500000);
      expect(result.totalCost, result.totalRepayment + 500000);
      expect(result.totalPrincipal, 50000000);
    });

    test('parses Persian and Arabic-Indic values', () {
      expect(LoanCalculator.parseNumber('۱۲٫۵'), 12.5);
      expect(LoanCalculator.parseNumber('١٢,٥'), 12.5);
      expect(LoanCalculator.parseNumber('۱٬۲۰۰٬۰۰۰'), 1200000);
    });

    test('rejects invalid loan inputs', () {
      expect(() => LoanCalculator.calculate(principal: 0, annualRatePercent: 18, months: 12), throwsArgumentError);
      expect(() => LoanCalculator.calculate(principal: 1000, annualRatePercent: -1, months: 12), throwsArgumentError);
      expect(() => LoanCalculator.calculate(principal: 1000, annualRatePercent: 18, months: 0), throwsArgumentError);
      expect(() => LoanCalculator.calculate(principal: 1000, annualRatePercent: 18, months: 601), throwsArgumentError);
      expect(() => LoanCalculator.calculate(principal: 1000, annualRatePercent: 18, months: 12, feeAmount: -1), throwsArgumentError);
      expect(() => LoanCalculator.calculate(principal: double.infinity, annualRatePercent: 18, months: 12), throwsArgumentError);
    });
  });
}
