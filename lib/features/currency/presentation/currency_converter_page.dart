import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/utils/persian_digits.dart';
import '../data/currency_rate_service.dart';
import '../domain/currency_converter.dart';

enum _RateMode { online, manual }

class CurrencyConverterPage extends StatefulWidget {
  const CurrencyConverterPage({super.key});
  @override
  State<CurrencyConverterPage> createState() => _CurrencyConverterPageState();
}

class _CurrencyConverterPageState extends State<CurrencyConverterPage> {
  final _amount = TextEditingController(text: '۱');
  final _manualRate = TextEditingController();
  final _service = CurrencyRateService();
  String _from = 'USD';
  String _to = 'EUR';
  _RateMode _mode = _RateMode.online;
  CurrencyRates? _rates;
  double? _result;
  String? _error;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _loadRates();
  }

  Future<void> _loadRates({bool force = false}) async {
    setState(() { _loading = true; _error = null; });
    try {
      final value = await _service.getRates(forceRefresh: force);
      if (!mounted) return;
      setState(() { _rates = value; _loading = false; });
      _calculate();
    } on Object {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = 'دریافت نرخ ارز ممکن نشد. اینترنت را بررسی کن یا از نرخ دستی استفاده کن.';
      });
    }
  }

  void _calculate() {
    final amount = CurrencyConverter.parseNumber(_amount.text);
    if (amount == null) {
      setState(() { _result = null; _error = 'مبلغ واردشده معتبر نیست.'; });
      return;
    }
    try {
      double value;
      if (_mode == _RateMode.manual) {
        final rate = CurrencyConverter.parseNumber(_manualRate.text);
        if (rate == null || rate <= 0) {
          throw ArgumentError('نرخ دستی باید عددی بزرگ‌تر از صفر باشد.');
        }
        value = amount * rate;
      } else {
        final rates = _rates;
        if (rates == null) throw ArgumentError('نرخ آنلاین در دسترس نیست. از نرخ دستی استفاده کن.');
        value = CurrencyConverter.convert(
          amount: amount, fromCode: _from, toCode: _to, ratesFromUsd: rates.rates);
      }
      setState(() { _result = value; _error = null; });
    } on ArgumentError catch (error) {
      setState(() { _result = null; _error = error.message?.toString() ?? 'تبدیل انجام نشد.'; });
    }
  }

  void _swap() {
    setState(() {
      final old = _from; _from = _to; _to = old;
      _result = null; _manualRate.clear();
    });
    if (_mode == _RateMode.online) _calculate();
  }

  @override
  void dispose() {
    _amount.dispose(); _manualRate.dispose(); _service.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final result = _result;
    return Scaffold(
      appBar: AppBar(
        title: const Text('تبدیل ارز'),
        actions: [
          IconButton(
            tooltip: 'به‌روزرسانی نرخ‌ها',
            onPressed: _loading ? null : () => _loadRates(force: true),
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text('تبدیل ارزهای پرکاربرد',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          const Text('تبدیل با نرخ مرجع روزانه یا وارد کردن نرخ دلخواه.'),
          const SizedBox(height: 18),
          SegmentedButton<_RateMode>(
            segments: const [
              ButtonSegment(value: _RateMode.online, label: Text('نرخ آنلاین / ذخیره‌شده')),
              ButtonSegment(value: _RateMode.manual, label: Text('نرخ دستی')),
            ],
            selected: {_mode},
            onSelectionChanged: (value) {
              setState(() { _mode = value.first; _result = null; _error = null; });
              if (_mode == _RateMode.online) _calculate();
            },
          ),
          const SizedBox(height: 18),
          TextField(
            controller: _amount,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [PersianDigits.inputFormatter],
            decoration: const InputDecoration(labelText: 'مقدار برای تبدیل', border: OutlineInputBorder()),
            onChanged: (_) => _calculate(),
          ),
          const SizedBox(height: 14),
          Row(children: [
            Expanded(child: _dropdown('از ارز', _from, (value) {
              setState(() { _from = value!; _result = null; });
              if (_mode == _RateMode.online) _calculate();
            })),
            IconButton.filledTonal(onPressed: _swap, tooltip: 'جابه‌جایی ارزها',
              icon: const Icon(Icons.swap_horiz_rounded)),
            Expanded(child: _dropdown('به ارز', _to, (value) {
              setState(() { _to = value!; _result = null; });
              if (_mode == _RateMode.online) _calculate();
            })),
          ]),
          if (_mode == _RateMode.manual) ...[
            const SizedBox(height: 14),
            TextField(
              controller: _manualRate,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: [PersianDigits.inputFormatter],
              decoration: const InputDecoration(
                labelText: 'نرخ دستی',
                hintText: '۱ واحد ارز مبدأ چند واحد ارز مقصد است؟',
                border: OutlineInputBorder()),
              onChanged: (_) => _calculate(),
            ),
            const SizedBox(height: 6),
            Text('مثلاً اگر هر ۱ دلار برابر ۶۰٬۰۰۰ تومان است، عدد ۶۰۰۰۰ را وارد کن.',
              style: Theme.of(context).textTheme.bodySmall),
          ],
          const SizedBox(height: 18),
          FilledButton.icon(onPressed: _calculate,
            icon: const Icon(Icons.currency_exchange_rounded), label: const Text('تبدیل')),
          if (_loading && _mode == _RateMode.online) ...[
            const SizedBox(height: 14), const LinearProgressIndicator(),
            const SizedBox(height: 6), const Text('در حال دریافت نرخ ارز…'),
          ],
          if (_error != null) ...[
            const SizedBox(height: 14),
            Text(_error!, style: TextStyle(color: colors.error)),
          ],
          if (result != null) ...[
            const SizedBox(height: 22),
            Card(child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('نتیجه تبدیل'),
                const SizedBox(height: 8),
                Text('${_format(result)} ${_currency(_to).symbol}',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: colors.primary, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Text('${_format(CurrencyConverter.parseNumber(_amount.text) ?? 0)} ${_currency(_from).symbol} = ${_format(result)} ${_currency(_to).symbol}'),
                if (_mode == _RateMode.online && _rates != null) ...[
                  const Divider(height: 24),
                  Text(_rates!.isStale
                    ? 'نرخ ذخیره‌شده قدیمی است. برای دریافت نرخ جدید، به‌روزرسانی را بزن.'
                    : "آخرین به‌روزرسانی: ${PersianDigits.convert(DateFormat('yyyy/MM/dd – HH:mm').format(_rates!.lastUpdated.toLocal()))}",
                    style: Theme.of(context).textTheme.bodySmall),
                ],
                if (_mode == _RateMode.manual)
                  Text('نرخ دستی: ۱ ${_currency(_from).code} = ${_manualRate.text} ${_currency(_to).code}'),
              ]),
            )),
          ],
          const SizedBox(height: 16),
          Text(
            'نرخ‌های آنلاین از ExchangeRate-API دریافت می‌شوند و معمولاً روزانه به‌روزرسانی می‌شوند. این نرخ‌ها مرجع‌اند و لزوماً با نرخ بازار آزاد ایران، صرافی یا قیمت خریدوفروش اسکناس یکسان نیستند. نرخ ریال ایران (IRR) نیز نرخ مرجع ارائه‌دهنده است، نه نرخ بازار آزاد یا نرخ تومان.',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant)),
          const SizedBox(height: 8),
          InkWell(
            onTap: () => launchUrl(Uri.parse('https://www.exchangerate-api.com')),
            child: const Text('منبع نرخ‌ها: ExchangeRate-API',
              style: TextStyle(decoration: TextDecoration.underline))),
          const SizedBox(height: 4),
          Text('در حالت آفلاین، آخرین نرخ ذخیره‌شده قابل استفاده است؛ در صورت نبود داده ذخیره‌شده، نرخ دستی را انتخاب کن.',
            style: Theme.of(context).textTheme.bodySmall),
        ],
      ),
    );
  }

  Widget _dropdown(String label, String selected, ValueChanged<String?> onChanged) {
    return DropdownButtonFormField<String>(
      value: selected, isExpanded: true,
      decoration: InputDecoration(labelText: label, border: const OutlineInputBorder()),
      items: CurrencyConverter.currencies.map((currency) => DropdownMenuItem(
        value: currency.code,
        child: Text('${currency.code} • ${currency.name}', overflow: TextOverflow.ellipsis),
      )).toList(),
      onChanged: onChanged,
    );
  }

  CurrencyInfo _currency(String code) =>
      CurrencyConverter.currencies.firstWhere((item) => item.code == code);

  String _format(double value) =>
      PersianDigits.convert(CurrencyConverter.formatAmount(value));
}
