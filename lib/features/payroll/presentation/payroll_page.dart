import 'package:flutter/material.dart';

import '../../../core/utils/persian_digits.dart';
import '../domain/payroll_calculator.dart';

class PayrollPage extends StatefulWidget {
  const PayrollPage({super.key});

  @override
  State<PayrollPage> createState() => _PayrollPageState();
}

class _PayrollPageState extends State<PayrollPage> {
  final _days = TextEditingController(text: '۳۰');
  final _basic = TextEditingController(text: '۱۶٬۶۲۵٬۵۵۰');
  final _seniority = TextEditingController(text: '۰');
  final _housing = TextEditingController(text: '۳٬۰۰۰٬۰۰۰');
  final _food = TextEditingController(text: '۲٬۲۰۰٬۰۰۰');
  bool _isMarried = false;
  bool _childAllowanceEligible = false;
  final _childrenCount = TextEditingController(text: '۰');
  final _otherBenefits = TextEditingController(text: '۰');
  final _additionalInsurable = TextEditingController(text: '۰');
  final _taxExempt = TextEditingController(text: '۰');
  final _overtimeHours = TextEditingController(text: '۰');
  final _nightHours = TextEditingController(text: '۰');
  final _fridayHours = TextEditingController(text: '۰');
  final _deductions = TextEditingController(text: '۰');
  final _bonusDays = TextEditingController(text: '۳۶۵');
  final _serviceDays = TextEditingController(text: '۳۶۵');
  final _leaveDays = TextEditingController(text: '۰');
  final _benefitBasis = TextEditingController();

  PayrollTaxYear _year = PayrollTaxYear.year1405;
  PayrollShiftType _shiftType = PayrollShiftType.none;
  PayrollResult? _result;
  String? _error;

  final List<TextEditingController> _controllers = [];

  @override
  void initState() {
    super.initState();
    _controllers.addAll([
      _days, _basic, _seniority, _housing, _food, _childrenCount,
      _otherBenefits, _additionalInsurable, _taxExempt, _overtimeHours,
      _nightHours, _fridayHours, _deductions, _bonusDays, _serviceDays, _leaveDays, _benefitBasis,
    ]);
  }

  void _calculate() {
    try {
      final rules = PayrollRules.forYear(_year);
      final input = PayrollInput(
        rules: rules,
        daysInMonth: PayrollCalculator.parseAmount(_days.text),
        basicWage: PayrollCalculator.parseAmount(_basic.text),
        seniorityAllowance: PayrollCalculator.parseAmount(_seniority.text),
        housingAllowance: PayrollCalculator.parseAmount(_housing.text),
        foodAllowance: PayrollCalculator.parseAmount(_food.text),
        marriageAllowance: _isMarried ? rules.monthlyMarriageAllowance : 0,
        childAllowance: _childAllowanceEligible
            ? PayrollCalculator.parseAmount(_childrenCount.text) * rules.childAllowancePerChild
            : 0,
        otherBenefits: PayrollCalculator.parseAmount(_otherBenefits.text),
        additionalInsurablePay: PayrollCalculator.parseAmount(_additionalInsurable.text),
        taxExemptBenefits: PayrollCalculator.parseAmount(_taxExempt.text),
        overtimeHours: PayrollCalculator.parseHours(_overtimeHours.text),
        nightHours: PayrollCalculator.parseHours(_nightHours.text),
        fridayHours: PayrollCalculator.parseHours(_fridayHours.text),
        shiftType: _shiftType,
        otherDeductions: PayrollCalculator.parseAmount(_deductions.text),
        serviceDaysForBonus: PayrollCalculator.parseAmount(_bonusDays.text),
        totalServiceDays: PayrollCalculator.parseAmount(_serviceDays.text),
        unusedLeaveDays: PayrollCalculator.parseAmount(_leaveDays.text),
        endBenefitWageBasis: _benefitBasis.text.trim().isEmpty
            ? null
            : PayrollCalculator.parseAmount(_benefitBasis.text),
      );
      final result = PayrollCalculator.calculateDetailed(input);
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
    for (final controller in _controllers) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final rules = PayrollRules.forYear(_year);
    final result = _result;
    return Scaffold(
      appBar: AppBar(title: const Text('مالیات و فیش حقوقی')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
        children: [
          Text('محاسبه جزئی حقوق و دستمزد',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 6),
          const Text('مبالغ را به تومان وارد کن. محاسبه بیمه، مالیات، اضافه‌کاری و مزایای پایان خدمت جداگانه انجام می‌شود.'),
          const SizedBox(height: 14),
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
          _section(
            'حقوق پایه و مزایای ثابت',
            'مبنای محاسبه مزد، بیمه و مزایای قانونی',
            [
              const Text('هر قلم را فقط یک بار وارد کن: مزایای غیرمشمول بیمه را در فیلد «سایر مزایا» و مزایای مشمول بیمه را در فیلد بعدی وارد کن. اگر بخشی از همین مبالغ معاف از مالیات است، مبلغ آن بخش را جداگانه در فیلد معافیت بنویس.'),
              _field(_days, 'روزهای کارکرد ماه', '۳۰', money: false, suffix: 'روز'),
              _field(_basic, 'حقوق پایه ماهانه', '۱۶٬۶۲۵٬۵۵۰'),
              _field(_seniority, 'پایه سنوات ماهانه', '۰'),
              _field(_housing, 'کمک‌هزینه مسکن', '۳٬۰۰۰٬۰۰۰'),
              _field(_food, 'بن و کمک‌هزینه اقلام مصرفی', '۲٬۲۰۰٬۰۰۰'),
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                value: _isMarried,
                title: const Text('کارگر متأهل است'),
                subtitle: Text('حق تأهل ماهانه: ${PayrollCalculator.formatAmount(rules.monthlyMarriageAllowance)} تومان'),
                onChanged: (value) => setState(() { _isMarried = value ?? false; _result = null; }),
              ),
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                value: _childAllowanceEligible,
                title: const Text('شرایط قانونی دریافت حق اولاد احراز شده است'),
                subtitle: const Text('از جمله ۷۲۰ روز سابقه پرداخت بیمه و شرایط سنی یا تحصیلی فرزند'),
                onChanged: (value) => setState(() { _childAllowanceEligible = value ?? false; _result = null; }),
              ),
              _field(_childrenCount, 'تعداد فرزندان واجد شرایط', '۰', money: false, suffix: 'فرزند'),
              _field(_otherBenefits, 'سایر مزایا (غیرمشمول بیمه)', '۰'),
              _field(_additionalInsurable, 'سایر مزایای مشمول بیمه', '۰'),
              _field(_taxExempt, 'بخش معاف از مالیات از اقلام فوق', 'مبلغی از مزایای واردشده، نه مبلغ اضافه'),
            ],
          ),
          _section(
            'اضافه‌کاری و فوق‌العاده‌ها',
            'بر اساس مزد ماهانه پایه و سنوات، تقسیم بر ۳۰ و ۷٫۳۳',
            [
              _field(_overtimeHours, 'ساعت اضافه‌کاری', '۰', money: false, decimal: true),
              _field(_nightHours, 'ساعت شب‌کاری غیرنوبتی', '۰', money: false, decimal: true),
              _field(_fridayHours, 'ساعت جمعه‌کاری', '۰', money: false, decimal: true),
              DropdownButtonFormField<PayrollShiftType>(
                value: _shiftType,
                decoration: const InputDecoration(labelText: 'نوع نوبت‌کاری', border: OutlineInputBorder()),
                items: const [
                  DropdownMenuItem(value: PayrollShiftType.none, child: Text('بدون نوبت‌کاری')),
                  DropdownMenuItem(value: PayrollShiftType.morningEvening, child: Text('صبح و عصر، ۱۰٪')),
                  DropdownMenuItem(value: PayrollShiftType.morningEveningNight, child: Text('صبح، عصر و شب، ۱۵٪')),
                  DropdownMenuItem(value: PayrollShiftType.eveningNight, child: Text('صبح و شب یا عصر و شب، ۲۲٫۵٪')),
                ],
                onChanged: (value) => setState(() {
                  _shiftType = value ?? PayrollShiftType.none;
                  _result = null;
                }),
              ),
            ],
          ),
          _section(
            'کسورات و مزایای پایان کار',
            'این مبالغ جدا از حقوق خالص ماهانه نمایش داده می‌شوند',
            [
              _field(_deductions, 'سایر کسورات مجاز', '۰'),
              _field(_bonusDays, 'روزهای کارکرد برای عیدی امسال', '۳۶۵', money: false, suffix: 'روز'),
              _field(_serviceDays, 'کل روزهای سابقه برای سنوات', '۳۶۵', money: false, suffix: 'روز'),
              _field(_leaveDays, 'روزهای مرخصی استفاده‌نشده', '۰', money: false, suffix: 'روز'),
              _field(_benefitBasis, 'مزد ماهانه مبنای عیدی، سنوات و مرخصی', 'خالی بماند تا از حقوق پایه و سنوات استفاده شود'),
            ],
          ),
          const SizedBox(height: 12),
          _notice(context, rules.note, rules.isFinal),
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: _calculate,
            icon: const Icon(Icons.calculate_rounded),
            label: const Text('محاسبه فیش حقوقی'),
          ),
          if (_error != null) ...[
            const SizedBox(height: 12),
            Text(_error!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
          ],
          if (result != null) ...[
            const SizedBox(height: 18),
            _results(context, result),
          ],
          const SizedBox(height: 16),
          Text(
            'مبنای پیش‌فرض مزایا برای سال ۱۴۰۵ است. حق تأهل و حق اولاد بر اساس گزینه‌های وضعیت تأهل و احراز شرایط قانونی محاسبه می‌شوند؛ سایر اقلام قابل ویرایش‌اند. مبلغ مسکن پیش‌فرض بر اساس تصویب‌نامه ۹۲۳۴ مورخ ۱۴۰۵/۰۲/۱۵ و مبلغ ماهانه ۳ میلیون تومان تنظیم شده است. عیدی، سنوات و مانده مرخصی برآورد جداگانه‌اند و در خالص ماهانه وارد نشده‌اند. برای اختلاف‌های کارگاهی، طرح طبقه‌بندی، مشاغل خاص و وضعیت‌های استخدامی ویژه، مبنای قانونی اختصاصی باید بررسی شود.',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }

  Widget _section(String title, String subtitle, List<Widget> children) {
    return Card(
      margin: const EdgeInsets.only(top: 10),
      clipBehavior: Clip.antiAlias,
      child: ExpansionTile(
        initiallyExpanded: title == 'حقوق پایه و مزایای ثابت',
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text(subtitle),
        childrenPadding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
        children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0) const SizedBox(height: 10),
            children[i],
          ],
        ],
      ),
    );
  }

  Widget _field(
    TextEditingController controller,
    String label,
    String hint, {
    bool money = true,
    bool decimal = false,
    String? suffix,
  }) {
    return TextField(
      controller: controller,
      keyboardType: decimal
          ? const TextInputType.numberWithOptions(decimal: true)
          : TextInputType.number,
      inputFormatters: money || !decimal ? [PersianDigits.inputFormatter] : const [],
      onChanged: (_) {
        if (_result != null) setState(() => _result = null);
      },
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        suffixText: suffix ?? (money ? 'تومان' : (decimal ? 'ساعت' : null)),
        border: const OutlineInputBorder(),
        isDense: true,
      ),
    );
  }

  Widget _notice(BuildContext context, String message, bool finalRules) {
    final color = finalRules
        ? Theme.of(context).colorScheme.primary
        : Theme.of(context).colorScheme.tertiary;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: .09),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Icon(finalRules ? Icons.verified_outlined : Icons.info_outline, color: color),
        const SizedBox(width: 8),
        Expanded(child: Text(message)),
      ]),
    );
  }

  Widget _results(BuildContext context, PayrollResult result) {
    final style = Theme.of(context).textTheme;
    final belowMinimum = result.basicWage < result.minimumWage;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('خلاصه فیش حقوقی', style: style.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Text('حقوق خالص ماهانه', style: style.bodyMedium),
          Text('${_money(result.netPay)} تومان',
              style: style.headlineSmall?.copyWith(
                color: Theme.of(context).colorScheme.primary,
                fontWeight: FontWeight.bold,
              )),
          const Divider(height: 26),
          _line('حقوق پایه', result.basicWage),
          _line('حداقل مزد پایه متناسب با روزهای ماه', result.minimumWage),
          _line('پایه سنوات', result.seniorityAllowance),
          _line('کمک‌هزینه مسکن', result.housingAllowance),
          _line('بن و اقلام مصرفی', result.foodAllowance),
          _line('حق تأهل', result.marriageAllowance),
          _line('حق اولاد', result.childAllowance),
          _line('سایر مزایا', result.otherBenefits),
          _line('از اقلام فوق، معاف از مالیات', result.taxExemptBenefits),
          _line('اضافه‌کاری با ضریب ۱٫۴', result.overtimePay),
          _line('فوق‌العاده شب‌کاری ۳۵٪', result.nightPremium),
          _line('فوق‌العاده جمعه‌کاری ۴۰٪', result.fridayPremium),
          _line('فوق‌العاده نوبت‌کاری', result.shiftPremium),
          _line('جمع ناخالص', result.grossPay, bold: true),
          const Divider(),
          _line('مبنای مشمول بیمه با فوق‌العاده‌های کارکرد', result.insurablePay),
          _line('سقف بیمه متناسب با روزهای ماه', result.insuranceCeiling),
          _line('بیمه سهم کارمند ۷٪', result.employeeInsurance),
          _line('جمع درآمد مشمول مالیات پیش از کسور', result.taxableGross),
          _line('درآمد مشمول مالیات پس از کسر ۲/۷ بیمه', result.taxablePay),
          _line('مالیات حقوق', result.incomeTax),
          _line('سایر کسورات', result.otherDeductions),
          const Divider(),
          _line('حقوق خالص قابل پرداخت', result.netPay, bold: true),
          const Divider(),
          _line('بیمه سهم کارفرما ۲۰٪', result.employerSocialInsurance),
          _line('بیمه بیکاری سهم کارفرما ۳٪', result.unemploymentInsurance),
          _line('جمع سهم بیمه کارفرما ۲۳٪', result.employerInsurance),
          _line('هزینه ماهانه کارفرما', result.employerCost, bold: true),
          const Divider(),
          Text('برآورد مزایای سالانه و پایان خدمت', style: style.titleSmall?.copyWith(fontWeight: FontWeight.bold)),
          _line('عیدی متناسب با کارکرد', result.annualBonus),
          _line('سنوات پایان کار', result.severance),
          _line('بازخرید مرخصی استفاده‌نشده', result.unusedLeavePay),
          if (belowMinimum)
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Text(
                'هشدار: حقوق پایه واردشده از حداقل مزد متناسب با روزهای ماه کمتر است. وضعیت کارکرد، قرارداد و مقررات مربوط را بررسی کن.',
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ),
          const SizedBox(height: 8),
          Text(
            'توجه: جمعه‌کاری و اضافه‌کاری هم‌زمان فقط در صورت انطباق واقعی ساعت‌ها با مقررات محاسبه شوند. شب‌کاری این محاسبه برای کارکنان غیرنوبتی است. مبنای مزد ساعتی در این نسخه حقوق پایه به‌علاوه پایه سنوات است.',
            style: style.bodySmall,
          ),
        ]),
      ),
    );
  }

  Widget _line(String label, int amount, {bool bold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(children: [
        Expanded(child: Text(label, style: bold ? const TextStyle(fontWeight: FontWeight.bold) : null)),
        Text('${_money(amount)} تومان',
            style: bold ? const TextStyle(fontWeight: FontWeight.bold) : null),
      ]),
    );
  }

  String _money(int amount) =>
      PersianDigits.convert(PayrollCalculator.formatAmount(amount));
}
