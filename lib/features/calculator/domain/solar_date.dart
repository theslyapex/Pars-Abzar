/// A date in the Solar Hijri (Jalali) calendar.
///
/// Conversion uses the arithmetic calendar algorithm by Borkowski,
/// with supported years limited to the algorithm's published break table.
class SolarDate {
  const SolarDate(this.year, this.month, this.day);

  final int year;
  final int month;
  final int day;

  static const _breaks = <int>[
    -61, 9, 38, 199, 426, 686, 756, 818, 1111, 1181, 1210, 1635,
    2060, 2097, 2192, 2262, 2324, 2394, 2456, 3178,
  ];

  static int _div(int a, int b) => a ~/ b;
  static int _mod(int a, int b) => a - (a ~/ b) * b;

  static int daysInMonth(int year, int month) {
    if (month < 1 || month > 12) {
      throw ArgumentError.value(month, 'month', 'ماه باید بین ۱ تا ۱۲ باشد.');
    }
    if (month <= 6) return 31;
    if (month <= 11) return 30;
    return isLeapYear(year) ? 30 : 29;
  }

  static bool isLeapYear(int year) => _jalCal(year).leap == 0;

  bool get isValid =>
      year >= _breaks.first &&
      year < _breaks.last &&
      month >= 1 &&
      month <= 12 &&
      day >= 1 &&
      day <= daysInMonth(year, month);

  DateTime toGregorian() {
    if (!isValid) {
      throw ArgumentError('تاریخ شمسی معتبر نیست.');
    }
    final calendar = _jalCal(year);
    final firstDay = _gregorianToDayNumber(
      calendar.gregorianYear,
      3,
      calendar.marchDay,
    );
    final offset = (month - 1) * 31 -
        _div(month, 7) * (month - 7) +
        day -
        1;
    return _dayNumberToGregorian(firstDay + offset);
  }

  static SolarDate fromGregorian(DateTime date) {
    final dayNumber = _gregorianToDayNumber(date.year, date.month, date.day);
    final gregorianYear = _dayNumberToGregorian(dayNumber).year;
    var solarYear = gregorianYear - 621;
    final calendar = _jalCal(solarYear);
    final firstDay = _gregorianToDayNumber(
      gregorianYear,
      3,
      calendar.marchDay,
    );
    var offset = dayNumber - firstDay;

    if (offset >= 0) {
      if (offset <= 185) {
        final month = 1 + _div(offset, 31);
        return SolarDate(solarYear, month, _mod(offset, 31) + 1);
      }
      offset -= 186;
    } else {
      solarYear -= 1;
      offset += 179;
      if (_jalCal(solarYear).leap == 1) offset += 1;
    }

    final month = 7 + _div(offset, 30);
    return SolarDate(solarYear, month, _mod(offset, 30) + 1);
  }

  static _JalaliCalendar _jalCal(int year) {
    if (year < _breaks.first || year >= _breaks.last) {
      throw RangeError('سال خارج از محدوده تقویم پشتیبانی‌شده است.');
    }

    final gregorianYear = year + 621;
    var leapJ = -14;
    var previousBreak = _breaks.first;
    var jump = 0;

    for (var index = 1; index < _breaks.length; index++) {
      final currentBreak = _breaks[index];
      jump = currentBreak - previousBreak;
      if (year < currentBreak) break;
      leapJ += _div(jump, 33) * 8 + _div(_mod(jump, 33), 4);
      previousBreak = currentBreak;
    }

    var n = year - previousBreak;
    leapJ += _div(n, 33) * 8 + _div(_mod(n, 33) + 3, 4);
    if (_mod(jump, 33) == 4 && jump - n == 4) leapJ += 1;

    final leapG = _div(gregorianYear, 4) -
        _div((_div(gregorianYear, 100) + 1) * 3, 4) -
        150;
    final marchDay = 20 + leapJ - leapG;

    if (jump - n < 6) {
      n = n - jump + _div(jump + 4, 33) * 33;
    }
    var leap = _mod(_mod(n + 1, 33) - 1, 4);
    if (leap == -1) leap = 4;

    return _JalaliCalendar(gregorianYear, marchDay, leap);
  }

  static int _gregorianToDayNumber(int year, int month, int day) {
    var result = _div(
          (year + _div(month - 8, 6) + 100100) * 1461,
          4,
        ) +
        _div(153 * _mod(month + 9, 12) + 2, 5) +
        day -
        34840408;
    result -= _div(
      _div(year + 100100 + _div(month - 8, 6), 100) * 3,
      4,
    );
    return result + 752;
  }

  static DateTime _dayNumberToGregorian(int dayNumber) {
    var value = 4 * dayNumber + 139361631;
    value +=
        _div(_div(4 * dayNumber + 183187720, 146097) * 3, 4) * 4 -
            3908;
    final index = _div(_mod(value, 1461), 4) * 5 + 308;
    final day = _div(_mod(index, 153), 5) + 1;
    final month = _mod(_div(index, 153), 12) + 1;
    final year = _div(value, 1461) - 100100 + _div(8 - month, 6);
    return DateTime(year, month, day);
  }

  @override
  String toString() =>
      '$year/${month.toString().padLeft(2, '0')}/${day.toString().padLeft(2, '0')}';
}

class _JalaliCalendar {
  const _JalaliCalendar(this.gregorianYear, this.marchDay, this.leap);

  final int gregorianYear;
  final int marchDay;
  final int leap;
}
