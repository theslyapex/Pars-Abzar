import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../core/utils/persian_digits.dart';
import '../domain/unit_converter.dart';

class UnitConverterPage extends StatefulWidget {
  const UnitConverterPage({super.key});
  @override
  State<UnitConverterPage> createState() => _UnitConverterPageState();
}

class _UnitConverterPageState extends State<UnitConverterPage> {
  final _valueController = TextEditingController(text: '۱');
  String _categoryId = 'length';
  String _fromUnitId = 'm';
  String _toUnitId = 'km';
  UnitCategory get _category => UnitConverter.category(_categoryId);

  double? get _result {
    final value = UnitConverter.parse(_valueController.text);
    if (value == null) return null;
    try {
      return UnitConverter.convert(value: value, categoryId: _categoryId, fromUnitId: _fromUnitId, toUnitId: _toUnitId);
    } on ArgumentError {
      return null;
    }
  }

  @override
  void dispose() {
    _valueController.dispose();
    super.dispose();
  }

  void _changeCategory(String? id) {
    if (id == null) return;
    final next = UnitConverter.category(id);
    setState(() {
      _categoryId = id;
      _fromUnitId = next.units.first.id;
      _toUnitId = next.units.length > 1 ? next.units[1].id : next.units.first.id;
    });
  }

  void _swapUnits() => setState(() {
    final previous = _fromUnitId;
    _fromUnitId = _toUnitId;
    _toUnitId = previous;
  });

  @override
  Widget build(BuildContext context) {
    final category = _category;
    final result = _result;
    final from = category.unit(_fromUnitId);
    final to = category.unit(_toUnitId);
    return Scaffold(
      appBar: AppBar(title: const Text('تبدیل واحد')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text('تبدیل سریع و دقیق واحدها', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Text('تمام محاسبات به‌صورت آفلاین روی دستگاه انجام می‌شوند.', style: Theme.of(context).textTheme.bodyMedium),
          const SizedBox(height: 24),
          DropdownButtonFormField<String>(
            value: _categoryId,
            decoration: const InputDecoration(labelText: 'دسته‌بندی', border: OutlineInputBorder()),
            items: UnitConverter.categories.map((item) => DropdownMenuItem(value: item.id, child: Text(item.name))).toList(),
            onChanged: _changeCategory,
          ),
          const SizedBox(height: 18),
          TextField(
            controller: _valueController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true),
            inputFormatters: [PersianDigits.inputFormatter],
            onChanged: (_) => setState(() {}),
            decoration: const InputDecoration(labelText: 'مقدار', hintText: 'عدد را وارد کنید', border: OutlineInputBorder()),
          ),
          const SizedBox(height: 18),
          DropdownButtonFormField<String>(
            value: _fromUnitId,
            decoration: const InputDecoration(labelText: 'تبدیل از', border: OutlineInputBorder()),
            items: category.units.map((item) => DropdownMenuItem(value: item.id, child: Text('\${item.name} (\${item.symbol})'))).toList(),
            onChanged: (value) { if (value != null) setState(() => _fromUnitId = value); },
          ),
          Align(
            alignment: Alignment.center,
            child: IconButton.filledTonal(onPressed: _swapUnits, tooltip: 'جابه‌جایی واحدها', icon: const Icon(Icons.swap_vert_rounded)),
          ),
          DropdownButtonFormField<String>(
            value: _toUnitId,
            decoration: const InputDecoration(labelText: 'تبدیل به', border: OutlineInputBorder()),
            items: category.units.map((item) => DropdownMenuItem(value: item.id, child: Text('\${item.name} (\${item.symbol})'))).toList(),
            onChanged: (value) { if (value != null) setState(() => _toUnitId = value); },
          ),
          const SizedBox(height: 22),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('نتیجه تبدیل', style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 12),
                  Text(
                    result == null ? 'یک مقدار معتبر وارد کنید.' : PersianDigits.convert(UnitConverter.format(result)),
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(color: Theme.of(context).colorScheme.primary, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 6),
                  Text('\${from.symbol}  ←  \${to.symbol}', style: Theme.of(context).textTheme.bodySmall),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: TextButton.icon(
              onPressed: () { _valueController.clear(); setState(() {}); },
              icon: const Icon(Icons.clear_rounded),
              label: const Text('پاک کردن مقدار'),
            ),
          ),
        ],
      ),
    );
  }
}
