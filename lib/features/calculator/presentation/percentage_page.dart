import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/utils/persian_digits.dart';
import '../domain/percentage_calculator.dart';

class PercentagePage extends StatefulWidget {
  const PercentagePage({super.key});

  @override
  State<PercentagePage> createState() => _PercentagePageState();
}

class _PercentagePageState extends State<PercentagePage> {
  final _percentageController = TextEditingController();
  final _numberController = TextEditingController();

  double? get _result {
    final percentage = PercentageCalculator.parse(_percentageController.text);
    final number = PercentageCalculator.parse(_numberController.text);
    if (percentage == null || number == null) return null;
    return PercentageCalculator.calculate(
      percentage: percentage,
      number: number,
    );
  }

  @override
  void dispose() {
    _percentageController.dispose();
    _numberController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final result = _result;
    return Scaffold(
      appBar: AppBar(title: const Text('درصدگیر')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(
            'محاسبه درصدی از یک عدد',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 8),
          Text(
            'درصد و عدد موردنظر را وارد کنید تا نتیجه فوراً محاسبه شود.',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 24),
          _numberField(
            controller: _percentageController,
            label: 'درصد',
            hint: 'مثلاً ۱۵',
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 16),
          _numberField(
            controller: _numberController,
            label: 'عدد',
            hint: 'مثلاً ۲۰۰۰۰',
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 24),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('نتیجه', style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 10),
                  Text(
                    result == null
                        ? 'برای دیدن نتیجه، هر دو مقدار معتبر را وارد کنید.'
                        : PersianDigits.convert(
                            PercentageCalculator.format(result),
                          ),
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                          color: Theme.of(context).colorScheme.primary,
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: TextButton.icon(
              onPressed: () {
                _percentageController.clear();
                _numberController.clear();
                setState(() {});
              },
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('پاک کردن مقادیر'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _numberField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required ValueChanged<String> onChanged,
  }) {
    return TextField(
      controller: controller,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      inputFormatters: [PersianDigits.inputFormatter],
      onChanged: onChanged,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        border: const OutlineInputBorder(),
      ),
    );
  }
}
