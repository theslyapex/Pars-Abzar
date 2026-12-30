import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/utils/persian_digits.dart';
import '../domain/bmi_calculator.dart';

class BmiPage extends StatefulWidget {
  const BmiPage({super.key});

  @override
  State<BmiPage> createState() => _BmiPageState();
}

class _BmiPageState extends State<BmiPage> {
  final _weightController = TextEditingController();
  final _heightController = TextEditingController();
  BmiResult? _result;
  String? _error;

  void _calculate() {
    final weight = BmiCalculator.parseNumber(_weightController.text);
    final height = BmiCalculator.parseNumber(_heightController.text);
    if (weight == null || height == null) {
      setState(() {
        _result = null;
        _error = 'لطفاً وزن و قد را با عدد معتبر وارد کنید.';
      });
      return;
    }
    try {
      final result = BmiCalculator.calculate(weightKg: weight, heightCm: height);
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
    _weightController.dispose();
    _heightController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final result = _result;
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('محاسبه شاخص توده بدنی')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text('شاخص توده بدنی (BMI)',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          const Text('وزن و قد خود را وارد کنید تا شاخص توده بدنی و محدوده وزن سالم محاسبه شود.'),
          const SizedBox(height: 22),
          _numberField(_weightController, 'وزن (کیلوگرم)', 'مثلاً ۷۵'),
          const SizedBox(height: 14),
          _numberField(_heightController, 'قد (سانتی‌متر)', 'مثلاً ۱۷۵'),
          const SizedBox(height: 18),
          FilledButton.icon(
            onPressed: _calculate,
            icon: const Icon(Icons.monitor_weight_outlined),
            label: const Text('محاسبه BMI'),
          ),
          if (_error != null) ...[
            const SizedBox(height: 14),
            Text(_error!, style: TextStyle(color: colors.error)),
          ],
          if (result != null) ...[
            const SizedBox(height: 22),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    Text('شاخص توده بدنی شما', style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 8),
                    Text(
                      PersianDigits.convert(BmiCalculator.format(result.bmi)),
                      style: Theme.of(context).textTheme.displaySmall?.copyWith(
                            color: colors.primary,
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      decoration: BoxDecoration(
                        color: colors.primaryContainer,
                        borderRadius: BorderRadius.circular(30),
                      ),
                      child: Text(result.categoryLabel,
                          style: TextStyle(color: colors.onPrimaryContainer, fontWeight: FontWeight.bold)),
                    ),
                    const SizedBox(height: 14),
                    Text(result.guidance, textAlign: TextAlign.center),
                    const Divider(height: 28),
                    _rangeLine(
                      'محدوده وزن سالم برای قد شما',
                      '${_decimal(result.minimumHealthyWeightKg)} تا ${_decimal(result.maximumHealthyWeightKg)} کیلوگرم',
                    ),
                  ],
                ),
              ),
            ),
          ],
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('رده‌بندی BMI بزرگسالان',
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold)),
                const SizedBox(height: 10),
                _categoryLine('کمبود وزن', 'کمتر از ۱۸٫۵'),
                _categoryLine('وزن طبیعی', '۱۸٫۵ تا کمتر از ۲۵'),
                _categoryLine('اضافه‌وزن', '۲۵ تا کمتر از ۳۰'),
                _categoryLine('چاقی', '۳۰ و بیشتر'),
              ]),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'این شاخص یک ابزار غربالگری عمومی برای بزرگسالان است، نه تشخیص پزشکی. برای کودکان و نوجوانان، بارداری و ورزشکاران حرفه‌ای معیارهای دیگری لازم است. BMI تفاوت عضله و چربی را نشان نمی‌دهد.',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
          ),
        ],
      ),
    );
  }

  Widget _numberField(TextEditingController controller, String label, String hint) {
    return TextField(
      controller: controller,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      inputFormatters: [PersianDigits.inputFormatter],
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        border: const OutlineInputBorder(),
      ),
    );
  }

  Widget _rangeLine(String label, String value) => Column(
        children: [
          Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
          const SizedBox(height: 5),
          Text(value, textAlign: TextAlign.center),
        ],
      );

  Widget _categoryLine(String label, String range) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(children: [
          Expanded(child: Text(label)),
          Text(range),
        ]),
      );

  String _decimal(double value) =>
      PersianDigits.convert(BmiCalculator.format(value, decimals: 1));
}
