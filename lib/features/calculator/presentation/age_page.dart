import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/utils/persian_digits.dart';
import '../domain/age_calculator.dart';
import '../domain/solar_date.dart';

class AgePage extends StatefulWidget {
  const AgePage({super.key});

  @override
  State<AgePage> createState() => _AgePageState();
}

class _AgePageState extends State<AgePage> {
  final _birthDateController = TextEditingController();
  AgeResult? _result;
  String? _error;

  void _calculate() {
    final input = PersianDigits.toLatin(_birthDateController.text.trim())
        .replaceAll('-', '/')
        .replaceAll('.', '/');
    final match = RegExp(r'^(\d{1,4})/(\d{1,2})/(\d{1,2})$')
        .firstMatch(input);

    if (match == null) {
      setState(() {
        _result = null;
        _error = 'تاریخ را به شکل سال/ماه/روز وارد کنید.';
      });
      return;
    }

    final date = SolarDate(
      int.parse(match.group(1)!),
      int.parse(match.group(2)!),
      int.parse(match.group(3)!),
    );

    if (!date.isValid) {
      setState(() {
        _result = null;
        _error = 'تاریخ واردشده در تقویم شمسی معتبر نیست.';
      });
      return;
    }

    try {
      final result = AgeCalculator.calculate(
        birthDate: date,
        today: DateTime.now(),
      );
      setState(() {
        _result = result;
        _error = null;
      });
    } on ArgumentError catch (error) {
      setState(() {
        _result = null;
        _error = error.message?.toString() ?? 'محاسبه سن انجام نشد.';
      });
    }
  }

  @override
  void dispose() {
    _birthDateController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final result = _result;
    return Scaffold(
      appBar: AppBar(title: const Text('محاسبه سن دقیق')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(
            'سن و روزهای عمرت را دقیق محاسبه کن',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 8),
          Text(
            'تاریخ تولد شمسی را وارد کن. محاسبه کاملاً آفلاین انجام می‌شود.',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 24),
          TextField(
            controller: _birthDateController,
            keyboardType: TextInputType.datetime,
            inputFormatters: [PersianDigits.inputFormatter],
            decoration: const InputDecoration(
              labelText: 'تاریخ تولد شمسی',
              hintText: 'مثلاً ۱۳۸۳/۱۱/۱۴',
              helperText: 'قالب ورود: سال/ماه/روز',
              border: OutlineInputBorder(),
              prefixIcon: Icon(Icons.calendar_month_rounded),
            ),
            onSubmitted: (_) => _calculate(),
          ),
          const SizedBox(height: 14),
          FilledButton.icon(
            onPressed: _calculate,
            icon: const Icon(Icons.calculate_rounded),
            label: const Text('محاسبه سن'),
          ),
          if (_error != null) ...[
            const SizedBox(height: 16),
            Text(
              _error!,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ],
          if (result != null) ...[
            const SizedBox(height: 24),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    Text(
                      'سن دقیق',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      '${PersianDigits.convert(result.years.toString())} سال، '
                      '${PersianDigits.convert(result.months.toString())} ماه، '
                      '${PersianDigits.convert(result.days.toString())} روز',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            color: Theme.of(context).colorScheme.primary,
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    const Divider(height: 32),
                    Text(
                      'تعداد روزهای سپری‌شده از تولد',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      PersianDigits.convert(
                        result.totalDays.toString(),
                      ),
                      style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    const SizedBox(height: 4),
                    const Text('روز'),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
