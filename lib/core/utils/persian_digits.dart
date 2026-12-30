import 'package:flutter/services.dart';

/// Converts ASCII digits in a string to Persian digits without changing
/// punctuation, signs, decimal separators, or non-numeric text.
abstract final class PersianDigits {
  static const _digits = <String>[
    '۰', '۱', '۲', '۳', '۴', '۵', '۶', '۷', '۸', '۹',
  ];

  static String convert(String input) {
    return input.replaceAllMapped(
      RegExp(r'[0-9]'),
      (match) => _digits[int.parse(match.group(0)!)],
    );
  }

  /// Converts digits as the user types while preserving the editing ranges.
  /// Persian and ASCII digits occupy one UTF-16 code unit each.
  static TextInputFormatter get inputFormatter {
    return TextInputFormatter.withFunction((oldValue, newValue) {
      return newValue.copyWith(text: convert(newValue.text));
    });
  }
}
