import 'package:flutter/material.dart';

import '../domain/bolivian_department.dart';

class BolivianDepartmentField extends StatelessWidget {
  const BolivianDepartmentField({
    super.key,
    required this.value,
    required this.onChanged,
    this.validator,
  });

  final BolivianDepartment? value;
  final ValueChanged<BolivianDepartment?>? onChanged;
  final FormFieldValidator<BolivianDepartment>? validator;

  @override
  Widget build(BuildContext context) =>
      DropdownButtonFormField<BolivianDepartment>(
        initialValue: value,
        isExpanded: true,
        hint: const Text('Sin departamento'),
        decoration: const InputDecoration(
          labelText: 'Departamento',
          errorMaxLines: 3,
        ),
        items: [
          const DropdownMenuItem<BolivianDepartment>(
            child: Text('Sin departamento'),
          ),
          for (final department in BolivianDepartment.values)
            DropdownMenuItem(
              value: department,
              child: Text(_departmentLabel(department)),
            ),
        ],
        validator: validator,
        onChanged: onChanged,
      );
}

String _departmentLabel(BolivianDepartment department) => switch (department) {
  BolivianDepartment.beni => 'Beni',
  BolivianDepartment.chuquisaca => 'Chuquisaca',
  BolivianDepartment.cochabamba => 'Cochabamba',
  BolivianDepartment.laPaz => 'La Paz',
  BolivianDepartment.oruro => 'Oruro',
  BolivianDepartment.pando => 'Pando',
  BolivianDepartment.potosi => 'Potosí',
  BolivianDepartment.santaCruz => 'Santa Cruz',
  BolivianDepartment.tarija => 'Tarija',
};
