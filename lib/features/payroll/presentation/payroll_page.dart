import 'package:flutter/material.dart';

import '../../../core/utils/persian_digits.dart';
import '../domain/payroll_calculator.dart';

class PayrollPage extends StatefulWidget {
  const PayrollPage({super.key});

  @override
  State<PayrollPage> createState() => _PayrollPageState();
}

class _PayrollPageState extends State<PayrollPage> {
  final _gross = TextEditingController();
  final _insurable = TextEditingController();
  final _taxable = TextEditingController();
  final _ceiling = TextEditingController(text: '۱۱۶٬۳۷۸٬۸۵۰');
  final _deductions = TextEditingController(text: '۰');
  PayrollTaxYear _year = PayrollTaxYear.year1405;
  PayrollResult? _result;
  String? _error;

  void _calculate() {
    try {
      final result = PayrollCalculator.calculate(
        grossPay: PayrollCalculator.parseAmount(_gross.text),
        insurablePay: PayrollCalculator.parseAmount(_insurable.text),
        taxablePay: PayrollCalculator.parseAmount(_taxable.text),
        otherDeductions: PayrollCalculator.parseAmount(_deductions.text),
        insuranceCeiling: PayrollCalculator.parseAmount(_ceiling.text),
        rules: PayrollRules.forYear(_year),
      );
      setState(() {
        _result = result;
        _error = null;
      });
    } on ArgumentError catch (error) {
      setState(() {
        _result = null;
        _error = error.message?.toString() ?? 'اطلاعات واردشده معتبر نیست.';
      });
    }
  }

  @override
  void dispose() {
    _gross.dispose();
    _insurable.dispose();
    _taxable.dispose();
    _ceiling.dispose();
    _deductions.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final rules = PayrollRules.forYear(_year);
    final result = _result;
    return Scaffold(
      appBar: AppBar(title: const Text('مالیات و حقوق و دستمزد')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text('محاسبه حقوق خالص و هزینه کارفرما',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          const Text('مبالغ را به تومان وارد کن. مبنای مشمول مالیات و بیمه را جداگانه مشخص کن.'),
          const SizedBox(height: 18),
          DropdownButtonFormField<PayrollTaxYear>(
            value: _year,
            decoration: const InputDecoration(labelText: 'سال مالیاتی', border: OutlineInputBorder()),
            items: const [
              DropdownMenuItem(value: PayrollTaxYear.year1405, child: Text('۱۴۰۵، مصوب')),
              DropdownMenuItem(value: PayrollTaxYear.year1406Draft, child: Text('۱۴۰۶، لایحه پیشنهادی')),
            ],
            onChanged: (value) => setState(() {
              _year = value ?? PayrollTaxYear.year1405;
              _result = null;
            }),
          ),
          const SizedBox(height: 12),
          _field(_gross, 'حقوق و مزایای ناخالص ماهانه (تومان)', 'مثلاً ۶۰٬۰۰۰٬۰۰۰'),
          const SizedBox(height: 12),
          _field(_insurable, 'جمع اقلام مشمول بیمه (تومان)', 'مبنای محاسبه حق بیمه'),
          const SizedBox(height: 12),
          _field(_taxable, 'جمع اقلام مشمول مالیات (تومان)', 'مبنای محاسبه مالیات حقوق'),
          const SizedBox(height: 12),
          _field(_ceiling, 'سقف ماهانه دستمزد مشمول بیمه (تومان)', 'قابل ویرایش بر اساس بخشنامه سال'),
          const SizedBox(height: 12),
          _field(_deductions, 'سایر کسورات ماهانه (تومان)', 'اختیاری، پیش‌فرض صفر'),
          const SizedBox(height: 10),
          _notice(context, rules.note, rules.isFinal),
          const SizedBox(height: 10),
          const Text('نرخ‌های پیش‌فرض: ۷٪ سهم کارمند و ۲۰٪ سهم کارفرما به‌علاوه ۳٪ بیمه بیکاری (جمع هزینه کارفرما ۲۳٪). اقلام مشمول بیمه و مالیات باید مطابق حکم و فیش حقوقی و مقررات مربوط تعیین شوند. سقف پیش‌فرض بیمه بر مبنای ۳۰ روز سال ۱۴۰۵ است؛ برای ماه‌های ۲۹ یا ۳۱ روزه و سال‌های بعد آن را اصلاح کن.'),
          const SizedBox(height: 18),
          FilledButton.icon(
            onPressed: _calculate,
            icon: const Icon(Icons.calculate_rounded),
            label: const Text('محاسبه حقوق خالص'),
          ),
          if (_error != null) ...[
            const SizedBox(height: 12),
            Text(_error!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
          ],
          if (result != null) ...[
            const SizedBox(height: 18),
            _results(context, result),
          ],
          const SizedBox(height: 20),
          Text('توجه: این ابزار برآورد ماهانه است. مزایای خاص، معافیت‌های موردی، چندکارفرمایی، کسورات دیگر، کارکرد ناقص ماه و مقررات اختصاصی برخی گروه‌ها در این نسخه لحاظ نشده‌اند. برای کارکنان دارای چند کارفرما، اعضای هیئت علمی و قضات، یا مشاغل با نرخ و مبنای بیمه خاص، نتیجه ممکن است متفاوت باشد.',
              style: Theme.of(context).textTheme.bodySmall),
        ],
      ),
    );
  }

  Widget _field(TextEditingController controller, String label, String hint) {
    return TextField(
      controller: controller,
      keyboardType: TextInputType.number,
      inputFormatters: [PersianDigits.inputFormatter],
      decoration: InputDecoration(labelText: label, hintText: hint, suffixText: 'تومان', border: const OutlineInputBorder()),
    );
  }

  Widget _notice(BuildContext context, String message, bool finalRules) {
    final color = finalRules ? Theme.of(context).colorScheme.primary : Theme.of(context).colorScheme.tertiary;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: color.withValues(alpha: .09), borderRadius: BorderRadius.circular(12)),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Icon(finalRules ? Icons.verified_outlined : Icons.info_outline, color: color),
        const SizedBox(width: 8),
        Expanded(child: Text(message)),
      ]),
    );
  }

  Widget _results(BuildContext context, PayrollResult result) {
    final style = Theme.of(context).textTheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('خلاصه محاسبه', style: style.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          Text('حقوق خالص ماهانه', style: style.bodyMedium),
          Text('${_money(result.netPay)} تومان',
              style: style.headlineSmall?.copyWith(color: Theme.of(context).colorScheme.primary, fontWeight: FontWeight.bold)),
          const Divider(height: 26),
          _line('حقوق ناخالص', result.grossPay),
          _line('مبنای واقعی محاسبه بیمه', result.insuranceBase),
          _line('بیمه سهم کارمند (۷٪)', result.employeeInsurance),
          _line('مالیات حقوق', result.incomeTax),
          _line('سایر کسورات', result.otherDeductions),
          const Divider(),
          _line('بیمه سهم کارفرما (۲۳٪)', result.employerInsurance),
          _line('هزینه کل کارفرما', result.employerCost, bold: true),
        ]),
      ),
    );
  }

  Widget _line(String label, int amount, {bool bold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(children: [
        Expanded(child: Text(label, style: bold ? const TextStyle(fontWeight: FontWeight.bold) : null)),
        Text('${_money(amount)} تومان', style: bold ? const TextStyle(fontWeight: FontWeight.bold) : null),
      ]),
    );
  }

  String _money(int amount) => PersianDigits.convert(PayrollCalculator.formatAmount(amount));
}
