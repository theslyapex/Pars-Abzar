import 'package:flutter/services.dart';

abstract final class PersianDigits {
  static const _digits = <String>[
    '۰', '۱', '۲', '۳', '۴', '۵', '۶', '۷', '۸', '۹',
  ];

  static String convert(String input) => input.replaceAllMapped(
        RegExp(r'[0-9]'),
        (match) => _digits[int.parse(match.group(0)!)],
      );

  /// Normalizes Persian and Arabic-Indic digits for numeric parsing.
  static String toLatin(String input) {
    const persian = '۰۱۲۳۴۵۶۷۸۹';
    const arabicIndic = '٠١٢٣٤٥٦٧٨٩';
    return input.replaceAllMapped(RegExp('[۰-۹٠-٩]'), (match) {
      final character = match.group(0)!;
      final index = persian.indexOf(character);
      return index >= 0 ? '$index' : '${arabicIndic.indexOf(character)}';
    });
  }

  static TextInputFormatter get inputFormatter =>
      TextInputFormatter.withFunction((oldValue, newValue) {
        return newValue.copyWith(text: convert(newValue.text));
      });
}
