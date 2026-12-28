import '../domain/bolivian_department.dart';

const _departmentKeys = {
  BolivianDepartment.beni: 'beni',
  BolivianDepartment.chuquisaca: 'chuquisaca',
  BolivianDepartment.cochabamba: 'cochabamba',
  BolivianDepartment.laPaz: 'la_paz',
  BolivianDepartment.oruro: 'oruro',
  BolivianDepartment.pando: 'pando',
  BolivianDepartment.potosi: 'potosi',
  BolivianDepartment.santaCruz: 'santa_cruz',
  BolivianDepartment.tarija: 'tarija',
};

BolivianDepartment? parseBolivianDepartment(String? value) {
  if (value == null) return null;
  return _departmentKeys.entries
      .firstWhere(
        (entry) => entry.value == value,
        orElse: () =>
            throw const FormatException('Invalid Bolivian department'),
      )
      .key;
}

String? bolivianDepartmentWireName(BolivianDepartment? department) =>
    _departmentKeys[department];
