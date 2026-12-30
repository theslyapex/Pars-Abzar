import 'package:flutter/material.dart';

import '../../../core/utils/persian_digits.dart';
import '../domain/compound_interest_calculator.dart';

class CompoundInterestPage extends StatefulWidget {
  const CompoundInterestPage({super.key});

  @override
  State<CompoundInterestPage> createState() => _CompoundInterestPageState();
}

class _CompoundInterestPageState extends State<CompoundInterestPage> {
  final _principalController = TextEditingController(text: '۱۰۰۰۰۰۰۰');
  final _contributionController = TextEditingController(text: '۱۰۰۰۰۰۰');
  final _rateController = TextEditingController(text: '۲۰');
  final _monthsController = TextEditingController(text: '۶۰');
  ContributionTiming _timing = ContributionTiming.endOfMonth;
  CompoundInterestResult? _result;
  String? _error;

  void _calculate() {
    final principal = CompoundInterestCalculator.parseNumber(_principalController.text);
    final contribution = CompoundInterestCalculator.parseNumber(_contributionController.text);
    final rate = CompoundInterestCalculator.parseNumber(_rateController.text);
    final monthsValue = CompoundInterestCalculator.parseNumber(_monthsController.text);

    if (principal == null ||
        contribution == null ||
        rate == null ||
        monthsValue == null ||
        monthsValue != monthsValue.roundToDouble()) {
      setState(() {
        _result = null;
        _error = 'لطفاً همه مقادیر را به‌درستی وارد کنید.';
      });
      return;
    }

    try {
      final result = CompoundInterestCalculator.calculate(
        initialPrincipal: principal,
        monthlyContribution: contribution,
        annualRatePercent: rate,
        months: monthsValue.toInt(),
        timing: _timing,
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
    _contributionController.dispose();
    _rateController.dispose();
    _monthsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final result = _result;
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('سود مرکب و سرمایه‌گذاری')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(
            'رشد سرمایه‌ات را محاسبه کن',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          const Text(
            'سرمایه اولیه و واریزهای ماهانه را وارد کن تا ارزش نهایی و سود انباشته را ببینی.',
          ),
          const SizedBox(height: 22),
          _field(_principalController, 'سرمایه اولیه (تومان)', 'مثلاً ۱۰٬۰۰۰٬۰۰۰'),
          const SizedBox(height: 14),
          _field(_contributionController, 'واریز ماهانه (تومان)', 'در صورت نداشتن واریز، صفر وارد کن'),
          const SizedBox(height: 14),
          _field(_rateController, 'نرخ سود سالانه (درصد)', 'مثلاً ۲۰', decimal: true),
          const SizedBox(height: 14),
          _field(_monthsController, 'مدت سرمایه‌گذاری (ماه)', 'مثلاً ۶۰'),
          const SizedBox(height: 18),
          Text('زمان واریز ماهانه', style: Theme.of(context).textTheme.titleSmall),
          const SizedBox(height: 8),
          SegmentedButton<ContributionTiming>(
            segments: const [
              ButtonSegment(
                value: ContributionTiming.endOfMonth,
                label: Text('پایان ماه'),
              ),
              ButtonSegment(
                value: ContributionTiming.beginningOfMonth,
                label: Text('ابتدای ماه'),
              ),
            ],
            selected: {_timing},
            onSelectionChanged: (selection) {
              setState(() {
                _timing = selection.first;
              });
            },
          ),
          const SizedBox(height: 8),
          Text(
            'فرض محاسبه: سود به‌صورت ماهانه و با نرخ اسمی سالانه تقسیم بر ۱۲ محاسبه می‌شود. واریز ابتدای ماه، یک دوره بیشتر سود می‌گیرد.',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
          ),
          const SizedBox(height: 18),
          FilledButton.icon(
            onPressed: _calculate,
            icon: const Icon(Icons.trending_up_rounded),
            label: const Text('محاسبه رشد سرمایه'),
          ),
          if (_error != null) ...[
            const SizedBox(height: 14),
            Text(_error!, style: TextStyle(color: colors.error)),
          ],
          if (result != null) ...[
            const SizedBox(height: 22),
            _summary(context, result),
            const SizedBox(height: 14),
            _growthTable(context, result),
          ],
          const SizedBox(height: 12),
          Text(
            'این محاسبه‌گر یک شبیه‌سازی ریاضی با نرخ ثابت است و بازده واقعی یا سود تضمین‌شده سرمایه‌گذاری را پیش‌بینی نمی‌کند. مالیات، کارمزد و نوسان نرخ در محاسبه لحاظ نشده‌اند.',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
          ),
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
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        border: const OutlineInputBorder(),
      ),
    );
  }

  Widget _summary(BuildContext context, CompoundInterestResult result) {
    final style = Theme.of(context).textTheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('نتیجه سرمایه‌گذاری', style: style.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 14),
          Text('ارزش نهایی سرمایه', style: style.bodyMedium),
          const SizedBox(height: 4),
          Text(
            '${_money(result.finalBalance)} تومان',
            style: style.headlineSmall?.copyWith(
              color: Theme.of(context).colorScheme.primary,
              fontWeight: FontWeight.bold,
            ),
          ),
          const Divider(height: 26),
          _resultLine('مجموع سرمایه‌گذاری شما', result.totalContributed),
          _resultLine('سود حاصل از سرمایه‌گذاری', result.totalInterest),
          _resultLine('نرخ مؤثر سالانه', null,
              suffix: '${PersianDigits.convert(result.effectiveAnnualRatePercent.toStringAsFixed(2))}٪'),
          _resultLine('مدت سرمایه‌گذاری', null,
              suffix: '${PersianDigits.convert(result.months.toString())} ماه'),
        ]),
      ),
    );
  }

  Widget _resultLine(String label, int? amount, {String? suffix}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(children: [
        Expanded(child: Text(label)),
        Text(amount == null ? suffix! : '${_money(amount)} تومان',
            style: const TextStyle(fontWeight: FontWeight.w600)),
      ]),
    );
  }

  Widget _growthTable(BuildContext context, CompoundInterestResult result) {
    return Card(
      child: ExpansionTile(
        title: const Text('جدول رشد سرمایه'),
        subtitle: Text('نمایش پایان هر سال و دوره نهایی'),
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: DataTable(
              columnSpacing: 20,
              columns: const [
                DataColumn(label: Text('ماه')),
                DataColumn(label: Text('ارزش سرمایه')),
                DataColumn(label: Text('مجموع واریزی')),
                DataColumn(label: Text('سود انباشته')),
              ],
              rows: result.snapshots.map((snapshot) => DataRow(cells: [
                DataCell(Text(PersianDigits.convert(snapshot.month.toString()))),
                DataCell(Text(_money(snapshot.balance))),
                DataCell(Text(_money(snapshot.totalContributed))),
                DataCell(Text(_money(snapshot.totalInterest))),
              ])).toList(),
            ),
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }

  String _money(int amount) =>
      PersianDigits.convert(CompoundInterestCalculator.formatAmount(amount));
}
