import 'package:appdoptame/features/pets/presentation/bolivian_cellphone_formatter.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const formatter = BolivianCellphoneFormatter();

  TextEditingValue value(String text, [int? offset]) => TextEditingValue(
    text: text,
    selection: TextSelection.collapsed(offset: offset ?? text.length),
  );

  test('groups the editable digits after the third digit', () {
    expect(
      formatter.formatEditUpdate(value('712'), value('7123')),
      value('712-3'),
    );
    expect(
      formatter.formatEditUpdate(value(''), value(' +591 (712)-34567 ')),
      value('712-34567'),
    );
    expect(
      formatter.formatEditUpdate(value(''), value('71234567')),
      value('712-34567'),
    );
    expect(
      formatter.formatEditUpdate(value('712-34567'), value('+14155552671')),
      value('712-34567'),
    );
  });

  test('backspace across the separator removes the preceding digit', () {
    expect(
      formatter.formatEditUpdate(value('712-34567', 4), value('71234567', 3)),
      value('713-4567', 2),
    );
  });

  test('saves E.164 for all mobile prefixes and rejects invalid numbers', () {
    for (final prefix in ['5', '6', '7']) {
      expect(
        BolivianCellphoneFormatter.toInternational('${prefix}12-34567'),
        '+591${prefix}1234567',
      );
    }
    for (final invalid in ['212-34567', '712-3456', '712-345678', 'abc']) {
      expect(BolivianCellphoneFormatter.toInternational(invalid), isNull);
    }
  });
}
