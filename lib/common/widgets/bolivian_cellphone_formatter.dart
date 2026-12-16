import 'package:flutter/services.dart';

class BolivianCellphoneFormatter extends TextInputFormatter {
  const BolivianCellphoneFormatter();

  static const prefix = '+591-';
  static final _mobileDigits = RegExp(r'^[567][0-9]{7}$');
  static final _separators = RegExp(r'[\s().-]');
  static final _input = RegExp(r'^(?:\+591)?[0-9]{0,8}$');

  static String? nationalDigits(String value) {
    final compact = value.replaceAll(_separators, '');
    if (!_input.hasMatch(compact)) return null;
    return compact.startsWith('+591') ? compact.substring(4) : compact;
  }

  static String formatDigits(String digits) => digits.length > 3
      ? '${digits.substring(0, 3)}-${digits.substring(3)}'
      : digits;

  static String? toInternational(String value) {
    final digits = nationalDigits(value);
    return digits != null && _mobileDigits.hasMatch(digits)
        ? '+591$digits'
        : null;
  }

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    if (!newValue.composing.isCollapsed) return newValue;

    final text = newValue.text;
    final digits = nationalDigits(text);
    if (digits == null) return oldValue;

    final offset = newValue.selection.extentOffset;
    final digitsBeforeCursor = offset < 0
        ? digits.length
        : (nationalDigits(text.substring(0, offset)) ?? '').length;
    final removingSeparator =
        oldValue.selection.isCollapsed &&
        digits.length > 3 &&
        oldValue.text == formatDigits(digits) &&
        text == digits;
    if (removingSeparator) {
      final backspace = offset < oldValue.selection.extentOffset;
      final deletedDigit = backspace ? 2 : 3;
      final remaining = digits.replaceRange(deletedDigit, deletedDigit + 1, '');
      return TextEditingValue(
        text: formatDigits(remaining),
        selection: TextSelection.collapsed(offset: 2 + (backspace ? 0 : 2)),
      );
    }

    return TextEditingValue(
      text: formatDigits(digits),
      selection: TextSelection.collapsed(
        offset: digitsBeforeCursor + (digitsBeforeCursor > 3 ? 1 : 0),
      ),
    );
  }
}
