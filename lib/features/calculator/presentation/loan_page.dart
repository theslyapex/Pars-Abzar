import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/utils/persian_digits.dart';
import '../domain/loan_calculator.dart';

class LoanPage extends StatefulWidget {
  const LoanPage({super.key});

  @override
  State<LoanPage> createState() => _LoanPageState();
}

class _LoanPageState extends State<LoanPage> {
  final _principalController = TextEditingController();
  final _rateController = TextEditingController(text: '۱۸');
  final _monthsController = TextEditingController(text: '۱۲');
  final _feeController = TextEditingController(text: '۰');
  LoanResult? _result;
  String? _error;

  void _calculate() {
    final principal = LoanCalculator.parseNumber(_principalController.text);
    final rate = LoanCalculator.parseNumber(_rateController.text);
    final monthsValue = LoanCalculator.parseNumber(_monthsController.text);
    final fee = _feeController.text.trim().isEmpty
        ? 0.0
        : LoanCalculator.parseNumber(_feeController.text);
    if (principal == null || rate == null || monthsValue == null || fee == null ||
        monthsValue != monthsValue.roundToDouble()) {
      setState(() {
        _result = null;
        _error = 'لطفاً همه مقادیر را به‌درستی وارد کنید.';
      });
      return;
    }
    try {
      final result = LoanCalculator.calculate(
        principal: principal,
        annualRatePercent: rate,
        months: monthsValue.toInt(),
        feeAmount: fee,
      );
      setState(() {
        _result = result;
        _error = null;
      });
    } on ArgumentError catch (error) {
      setState(() {
        _result = null;
        _error = error.message?.toString() ?? 'محاسبه انجام نشد.';
      });
    }
  }

  @override
  void dispose() {
    _principalController.dispose();
    _rateController.dispose();
    _monthsController.dispose();
    _feeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final result = _result;
    return Scaffold(
      appBar: AppBar(title: const Text('محاسبه وام و تسهیلات')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text('اقساط و هزینه واقعی وام را محاسبه کن',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          const Text('محاسبه بر اساس اقساط مساوی و نرخ سود سالانه انجام می‌شود.'),
          const SizedBox(height: 22),
          _field(_principalController, 'مبلغ اصل وام (تومان)', 'مثلاً ۱۰۰٬۰۰۰٬۰۰۰'),
          const SizedBox(height: 14),
          _field(_rateController, 'نرخ سود سالانه (درصد)', 'مثلاً ۱۸',
              decimal: true),
          const SizedBox(height: 14),
          _field(_monthsController, 'مدت بازپرداخت (ماه)', 'مثلاً ۳۶'),
          const SizedBox(height: 14),
          _field(_feeController, 'کارمزد ثابت یک‌باره (تومان)', 'اختیاری، پیش‌فرض صفر'),
          const SizedBox(height: 8),
          Text('کارمزد جدا از اقساط محاسبه می‌شود و به مبلغ اصل وام اضافه نمی‌شود.',
              style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: 18),
          FilledButton.icon(
            onPressed: _calculate,
            icon: const Icon(Icons.calculate_rounded),
            label: const Text('محاسبه اقساط'),
          ),
          if (_error != null) ...[
            const SizedBox(height: 14),
            Text(_error!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
          ],
          if (result != null) ...[
            const SizedBox(height: 22),
            _summary(context, result),
            const SizedBox(height: 14),
            _installmentTable(context, result),
          ],
        ],
      ),
    );
  }

  Widget _field(TextEditingController controller, String label, String hint,
      {bool decimal = false}) {
    return TextField(
      controller: controller,
      keyboardType: TextInputType.numberWithOptions(decimal: decimal),
      inputFormatters: [PersianDigits.inputFormatter],
      decoration: InputDecoration(labelText: label, hintText: hint,
          border: const OutlineInputBorder(), suffixText: 'تومان' == label ? 'تومان' : null),
    );
  }

  Widget _summary(BuildContext context, LoanResult result) {
    final style = Theme.of(context).textTheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('نتیجه محاسبه', style: style.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 14),
          Text('قسط ماهانه', style: style.bodyMedium),
          const SizedBox(height: 4),
          Text('${_money(result.monthlyPayment)} تومان',
              style: style.headlineSmall?.copyWith(color: Theme.of(context).colorScheme.primary, fontWeight: FontWeight.bold)),
          const Divider(height: 26),
          _resultLine('اصل وام', result.principal),
          _resultLine('مجموع سود', result.totalInterest),
          _resultLine('مجموع اقساط', result.totalRepayment),
          _resultLine('کارمزد یک‌باره', result.feeAmount),
          const Divider(),
          _resultLine('کل هزینه پرداختی', result.totalCost, emphasize: true),
        ]),
      ),
    );
  }

  Widget _resultLine(String label, int amount, {bool emphasize = false}) {
    final textStyle = emphasize ? const TextStyle(fontWeight: FontWeight.bold) : null;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(children: [
        Expanded(child: Text(label, style: textStyle)),
        Text('${_money(amount)} تومان', style: textStyle),
      ]),
    );
  }

  Widget _installmentTable(BuildContext context, LoanResult result) {
    return Card(
      child: ExpansionTile(
        title: const Text('جدول کامل اقساط'),
        subtitle: Text('${PersianDigits.convert(result.months.toString())} قسط'),
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: DataTable(
              columnSpacing: 18,
              columns: const [
                DataColumn(label: Text('قسط')),
                DataColumn(label: Text('مبلغ قسط')),
                DataColumn(label: Text('اصل')),
                DataColumn(label: Text('سود')),
                DataColumn(label: Text('مانده')),
              ],
              rows: result.installments.map((item) => DataRow(cells: [
                DataCell(Text(PersianDigits.convert(item.number.toString()))),
                DataCell(Text(_money(item.payment))),
                DataCell(Text(_money(item.principal))),
                DataCell(Text(_money(item.interest))),
                DataCell(Text(_money(item.remainingBalance))),
              ])).toList(),
            ),
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }

  String _money(int amount) => PersianDigits.convert(LoanCalculator.formatAmount(amount));
}
