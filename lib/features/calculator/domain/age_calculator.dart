import 'solar_date.dart';

class AgeResult {
  const AgeResult({
    required this.years,
    required this.months,
    required this.days,
    required this.totalDays,
  });

  final int years;
  final int months;
  final int days;
  final int totalDays;
}

abstract final class AgeCalculator {
  /// Calculates completed years, months, days, and elapsed days.
  ///
  /// Both dates are compared in the Solar Hijri calendar. [today] is
  /// injectable so the calculation can be tested deterministically.
  static AgeResult calculate({
    required SolarDate birthDate,
    required DateTime today,
  }) {
    if (!birthDate.isValid) {
      throw ArgumentError('تاریخ تولد شمسی معتبر نیست.');
    }

    final todayDate = DateTime(today.year, today.month, today.day);
    final birthGregorian = birthDate.toGregorian();
    final birthUtc = DateTime.utc(
      birthGregorian.year,
      birthGregorian.month,
      birthGregorian.day,
    );
    final todayUtc = DateTime.utc(
      todayDate.year,
      todayDate.month,
      todayDate.day,
    );
    if (birthUtc.isAfter(todayUtc)) {
      throw ArgumentError('تاریخ تولد نمی‌تواند در آینده باشد.');
    }

    final currentSolarDate = SolarDate.fromGregorian(todayDate);
    var years = currentSolarDate.year - birthDate.year;
    var months = currentSolarDate.month - birthDate.month;
    var days = currentSolarDate.day - birthDate.day;

    if (days < 0) {
      months -= 1;
      final previousMonth = currentSolarDate.month == 1
          ? 12
          : currentSolarDate.month - 1;
      final previousYear = currentSolarDate.month == 1
          ? currentSolarDate.year - 1
          : currentSolarDate.year;
      days += SolarDate.daysInMonth(previousYear, previousMonth);
    }

    if (months < 0) {
      years -= 1;
      months += 12;
    }

    return AgeResult(
      years: years,
      months: months,
      days: days,
      totalDays: todayUtc.difference(birthUtc).inDays,
    );
  }
}
