import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Finder profileField(String label) => find.byWidgetPredicate(
  (widget) => widget is TextField && widget.decoration?.labelText == label,
);

Future<void> enterProfileFields(
  WidgetTester tester,
  Map<String, String> values,
) async {
  for (final MapEntry(:key, :value) in values.entries) {
    final field = profileField(key);
    await tester.ensureVisible(field);
    await tester.enterText(field, value);
    await tester.pump();
  }
}

const requiredProfileFields = {
  'Nombre': 'Ana',
  'Primer apellido': 'Pérez',
  'Número celular': '+59171234567',
  'Dirección': 'Av. Central 12',
};

Future<DateTime> selectProfileBirthDate(WidgetTester tester) async {
  final field = profileField('Fecha de nacimiento');
  await tester.ensureVisible(field);
  await tester.tap(field);
  await tester.pumpAndSettle();
  final dialog = find.byType(DatePickerDialog);
  final today = tester.widget<DatePickerDialog>(dialog).lastDate;
  final calendar = find.byType(CalendarDatePicker);
  final localizations = MaterialLocalizations.of(tester.element(calendar));
  final yearPicker = find.byType(YearPicker);
  final year = find.descendant(
    of: yearPicker,
    matching: find.text(today.year.toString()),
  );
  await tester.scrollUntilVisible(
    year,
    130,
    scrollable: find.descendant(
      of: yearPicker,
      matching: find.byType(Scrollable),
    ),
  );
  await Scrollable.ensureVisible(tester.element(year), alignment: 0.7);
  await tester.pumpAndSettle();
  await tester.tap(year);
  await tester.pumpAndSettle();
  await tester.tap(find.descendant(of: calendar, matching: find.text('1')));
  await tester.pumpAndSettle();
  await tester.tap(
    find.descendant(
      of: dialog,
      matching: find.text(localizations.okButtonLabel),
    ),
  );
  await tester.pumpAndSettle();
  return DateTime.utc(today.year, today.month);
}
