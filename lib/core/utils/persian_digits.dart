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

  static TextInputFormatter get inputFormatter {
    return TextInputFormatter.withFunction((oldValue, newValue) {
      final converted = convert(newValue.text);
      return newValue.copyWith(
        text: converted,
        selection: newValue.selection.copyWith(
          baseOffset: _convertedOffset(newValue.text, newValue.selection.baseOffset),
          extentOffset: _convertedOffset(newValue.text, newValue.selection.extentOffset),
        ),
        composing: TextRange.empty,
      );
    });
  }

  static int _convertedOffset(String source, int offset) {
    if (offset < 0) return offset;
    final safeOffset = offset > source.length ? source.length : offset;
    return source.substring(0, safeOffset).replaceAll(RegExp(r'[0-9]'), '0').length;
  }
}
