import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

class DatePickerFormField extends StatefulWidget {
  const DatePickerFormField({
    super.key,
    required this.label,
    required this.value,
    required this.firstDate,
    required this.lastDate,
    required this.onChanged,
    this.validator,
    this.enabled = true,
    this.initialDatePickerMode = DatePickerMode.day,
  });

  final String label;
  final DateTime? value;
  final DateTime firstDate;
  final DateTime lastDate;
  final ValueChanged<DateTime> onChanged;
  final FormFieldValidator<DateTime>? validator;
  final bool enabled;
  final DatePickerMode initialDatePickerMode;

  @override
  State<DatePickerFormField> createState() => _DatePickerFormFieldState();
}

class _DatePickerFormFieldState extends State<DatePickerFormField> {
  static String _display(DateTime? date) {
    if (date == null) return '';
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    final year = date.year.toString().padLeft(4, '0');
    return '$day/$month/$year';
  }

  Future<void> _pick() async {
    FocusScope.of(context).unfocus();
    final value = widget.value;
    // The stored UTC date represents a calendar day, so reuse its date parts.
    final day = value == null
        ? null
        : DateTime(value.year, value.month, value.day);
    final initialDate =
        day != null &&
            !day.isBefore(widget.firstDate) &&
            !day.isAfter(widget.lastDate)
        ? day
        : null;
    final picked = await showDatePicker(
      context: context,
      firstDate: widget.firstDate,
      lastDate: widget.lastDate,
      initialDate: initialDate,
      initialDatePickerMode: widget.initialDatePickerMode,
      initialEntryMode: DatePickerEntryMode.calendarOnly,
      builder: (context, child) => Localizations.override(
        context: context,
        locale: const Locale('es', 'BO'),
        delegates: GlobalMaterialLocalizations.delegates,
        child: child,
      ),
    );
    if (mounted && widget.enabled && picked != null) {
      widget.onChanged(picked);
    }
  }

  @override
  Widget build(BuildContext context) => TextFormField(
    key: ValueKey(widget.value),
    initialValue: _display(widget.value),
    readOnly: true,
    showCursor: false,
    enableInteractiveSelection: false,
    enabled: widget.enabled,
    onTap: _pick,
    decoration: InputDecoration(
      labelText: widget.label,
      hintText: 'DD/MM/AAAA',
      suffixIcon: const Icon(Icons.calendar_today_outlined),
      errorMaxLines: 3,
    ),
    validator: (_) => widget.validator?.call(widget.value),
  );
}
