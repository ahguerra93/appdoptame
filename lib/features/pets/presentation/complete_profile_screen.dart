import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../app_colors.dart';
import '../../../app_text_styles.dart';
import '../../../common/app_dimens.dart';
import '../../../common/widgets/app_wordmark.dart';
import '../../../common/widgets/date_picker_form_field.dart';
import '../../../common/widgets/bolivian_department_field.dart';
import '../../../config/routing/router.dart';
import '../../../di/di.dart';
import '../../auth/presentation/cubit/session_cubit.dart';
import '../domain/bolivian_department.dart';
import '../domain/personal_profile.dart';
import 'bolivian_cellphone_formatter.dart';
import 'cubit/complete_profile_cubit.dart';

class CompleteProfileScreen extends StatelessWidget {
  const CompleteProfileScreen({super.key, required String this.petId})
    : _onShelterContinue = null;

  const CompleteProfileScreen.shelter({
    super.key,
    required VoidCallback onContinue,
  }) : petId = null,
       _onShelterContinue = onContinue;

  final VoidCallback? _onShelterContinue;
  final String? petId;

  static String? _accountId(SessionCubit cubit) => switch (cubit.state) {
    SessionSignedIn(:final account, signingOut: false) => account.id,
    _ => null,
  };

  @override
  Widget build(BuildContext context) {
    final accountId = context.select(_accountId);
    if (accountId == null) return const SizedBox.shrink();

    final scope = (accountId: accountId, petId: petId);
    return BlocProvider(
      key: ValueKey(scope),
      create: (_) => getIt<CompleteProfileCubit>(param1: scope)..load(),
      child: _CompleteProfilePage(
        scope: scope,
        onShelterContinue: _onShelterContinue,
      ),
    );
  }
}

class _CompleteProfilePage extends StatelessWidget {
  const _CompleteProfilePage({
    required this.scope,
    required this.onShelterContinue,
  });

  final CompleteProfileScope scope;
  final VoidCallback? onShelterContinue;

  void _onSaved(BuildContext context, CompleteProfileState state) {
    if (state is! CompleteProfileReady ||
        state.status != ProfileSaveStatus.saved ||
        CompleteProfileScreen._accountId(context.read<SessionCubit>()) !=
            scope.accountId) {
      return;
    }

    if (scope.petId case final petId?) {
      context.pushNamed(
        AppRoutes.idVerificationName,
        pathParameters: {AppRoutes.petId: petId},
        queryParameters: {AppRoutes.adoptionRequestId: state.requestId!},
      );
    } else {
      onShelterContinue!();
    }
  }

  Widget _buildContent(BuildContext context, CompleteProfileState state) =>
      switch (state) {
        CompleteProfileLoading() => const Center(
          child: CircularProgressIndicator(
            semanticsLabel: 'Cargando tus datos',
          ),
        ),
        CompleteProfileLoadFailed() => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppDimens.space8,
          children: [
            const Text('No pudimos cargar tus datos.'),
            OutlinedButton(
              onPressed: context.read<CompleteProfileCubit>().load,
              child: const Text('Reintentar'),
            ),
          ],
        ),
        CompleteProfileReady() => _ProfileForm(
          profile: state.profile,
          status: state.status,
          isAdoption: scope.petId != null,
        ),
      };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: theme.scaffoldBackgroundColor,
        scrolledUnderElevation: 0,
        centerTitle: true,
        title: const FittedBox(
          fit: BoxFit.scaleDown,
          child: AppWordmark(fontSize: 20),
        ),
        leading: Padding(
          padding: const EdgeInsetsDirectional.only(start: AppDimens.space8),
          child: IconButton.filled(
            tooltip: 'Volver',
            style: IconButton.styleFrom(
              backgroundColor: scheme.surface,
              foregroundColor: scheme.onSurface,
            ),
            onPressed: () => context.pop(),
            icon: const BackButtonIcon(),
          ),
        ),
      ),
      body: SafeArea(
        top: false,
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(
                horizontal: AppDimens.space24,
                vertical: AppDimens.space32,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: AppDimens.space24,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: AppDimens.space16,
                    children: [
                      Semantics(
                        header: true,
                        child: Text(
                          'Completa tus datos',
                          style: AppTextStyles.greeting.copyWith(
                            fontSize: 40,
                            color: scheme.onSurface,
                          ),
                        ),
                      ),
                      Text(
                        scope.petId != null
                            ? 'Ingresa la información para estar más cerca de tu huellita.'
                            : 'Completa tus datos como representante del refugio.',
                        style: theme.textTheme.titleMedium,
                      ),
                    ],
                  ),
                  BlocConsumer<CompleteProfileCubit, CompleteProfileState>(
                    listener: _onSaved,
                    builder: _buildContent,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

enum _ProfileField {
  firstName,
  firstSurname,
  secondSurname,
  phone,
  address,
  city,
}

class _ProfileForm extends StatefulWidget {
  const _ProfileForm({
    required this.profile,
    required this.status,
    required this.isAdoption,
  });

  final PersonalProfile profile;
  final ProfileSaveStatus status;
  final bool isAdoption;

  @override
  State<_ProfileForm> createState() => _ProfileFormState();
}

class _ProfileFormState extends State<_ProfileForm> {
  final _formKey = GlobalKey<FormState>();
  late final Map<_ProfileField, TextEditingController> _controllers;
  String? _legacyPhone;
  DateTime? _birthDate;
  BolivianDepartment? _department;
  bool _replacingPhone = false;
  bool _homeVisitConsented = false;

  bool get _keepingLegacyPhone => _legacyPhone != null && !_replacingPhone;
  bool get _saving => widget.status == ProfileSaveStatus.saving;

  @override
  void initState() {
    super.initState();
    final profile = widget.profile;
    _birthDate = profile.birthDate;
    _department = profile.department;
    final phone = profile.phone;
    final bolivianPhone = phone == null
        ? null
        : BolivianCellphoneFormatter.toInternational(phone);
    _legacyPhone = bolivianPhone == null ? phone : null;
    final values = {
      _ProfileField.firstName: profile.firstName,
      _ProfileField.firstSurname: profile.firstSurname,
      _ProfileField.secondSurname: profile.secondSurname,
      _ProfileField.phone: bolivianPhone == null
          ? phone
          : BolivianCellphoneFormatter.formatDigits(bolivianPhone.substring(4)),
      _ProfileField.address: profile.address,
      _ProfileField.city: profile.city,
    };
    _controllers = values.map(
      (field, text) => MapEntry(field, TextEditingController(text: text)),
    );
  }

  @override
  void didUpdateWidget(_ProfileForm oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.status == ProfileSaveStatus.saved && _replacingPhone) {
      _legacyPhone = null;
      _replacingPhone = false;
    }
  }

  @override
  void dispose() {
    for (final controller in _controllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  static String? _optionalText(String? value) {
    final trimmed = value?.trim();
    return trimmed == null || trimmed.isEmpty ? null : trimmed;
  }

  static String? _requiredText(String? value) =>
      _optionalText(value) == null ? 'Completa este campo.' : null;

  String? _validatePhone(String? value) {
    if (_keepingLegacyPhone) return null;
    if (_requiredText(value) case final error?) return error;
    return BolivianCellphoneFormatter.toInternational(value!) == null
        ? 'Ingresa un celular boliviano de 8 dígitos que empiece con 5, 6 o 7.'
        : null;
  }

  String? _validateCity(String? value) =>
      _department != null && _optionalText(value) == null
      ? 'Ingresa la ciudad o deja ambos campos vacíos.'
      : null;

  String? _validateDepartment(BolivianDepartment? value) =>
      value == null && _text(_ProfileField.city).isNotEmpty
      ? 'Selecciona el departamento o deja ambos campos vacíos.'
      : null;

  void _togglePhoneReplacement() {
    setState(() {
      _replacingPhone = !_replacingPhone;
      _controllers[_ProfileField.phone]!.text = _replacingPhone
          ? ''
          : _legacyPhone!;
    });
  }

  String _text(_ProfileField field) => _controllers[field]!.text.trim();

  void _submit() {
    if (_saving || !_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    context.read<CompleteProfileCubit>().save(
      PersonalProfile(
        firstName: _text(_ProfileField.firstName),
        firstSurname: _text(_ProfileField.firstSurname),
        secondSurname: _optionalText(_text(_ProfileField.secondSurname)),
        phone: _keepingLegacyPhone
            ? _legacyPhone
            : BolivianCellphoneFormatter.toInternational(
                _text(_ProfileField.phone),
              ),
        birthDate: _birthDate,
        address: _text(_ProfileField.address),
        city: _optionalText(_text(_ProfileField.city)),
        department: _department,
      ),
      homeVisitConsented: _homeVisitConsented,
    );
  }

  Widget _field(
    _ProfileField field,
    String label, {
    String? hint,
    IconData? icon,
    TextInputType? keyboardType,
    List<TextInputFormatter>? inputFormatters,
    String? prefix,
    bool readOnly = false,
    TextCapitalization capitalization = TextCapitalization.none,
    FormFieldValidator<String>? validator,
  }) => TextFormField(
    controller: _controllers[field],
    readOnly: _saving || readOnly,
    inputFormatters: inputFormatters,
    decoration: InputDecoration(
      labelText: label,
      hintText: hint,
      prefixIcon: icon == null ? null : Icon(icon),
      prefixText: prefix,
      floatingLabelBehavior: prefix == null
          ? null
          : FloatingLabelBehavior.always,
      errorMaxLines: 3,
    ),
    keyboardType: keyboardType,
    textCapitalization: capitalization,
    validator: validator,
  );

  Widget _buildPhoneField() => _field(
    _ProfileField.phone,
    'Número celular',
    hint: _keepingLegacyPhone ? null : '712-34567',
    prefix: _keepingLegacyPhone ? null : BolivianCellphoneFormatter.prefix,
    icon: Icons.phone_android_rounded,
    keyboardType: TextInputType.phone,
    readOnly: _keepingLegacyPhone,
    inputFormatters: _keepingLegacyPhone
        ? null
        : const [BolivianCellphoneFormatter()],
    validator: _validatePhone,
  );

  Widget _buildBirthDateField() {
    final year = _birthDate?.year ?? 1900;
    return DatePickerFormField(
      label: 'Fecha de nacimiento',
      value: _birthDate,
      firstDate: DateTime(year < 1900 ? year : 1900),
      lastDate: DateUtils.dateOnly(DateTime.now()),
      initialDatePickerMode: DatePickerMode.year,
      enabled: !_saving,
      onChanged: (date) => setState(
        () => _birthDate = DateTime.utc(date.year, date.month, date.day),
      ),
      validator: (value) => value == null ? 'Completa este campo.' : null,
    );
  }

  Widget _buildDepartmentField() => BolivianDepartmentField(
    value: _department,
    validator: _validateDepartment,
    onChanged: _saving ? null : (value) => setState(() => _department = value),
  );

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final legalStyle = TextStyle(
      color: theme.brightness == Brightness.dark
          ? theme.colorScheme.primary
          : AppColors.favoritesBlue,
      decoration: TextDecoration.underline,
      fontWeight: FontWeight.w700,
    );
    final error = switch (widget.status) {
      ProfileSaveStatus.profileFailed =>
        'No pudimos guardar tus datos. Inténtalo de nuevo.',
      ProfileSaveStatus.adoptionFailed => 'Guardamos tus datos, pero no pudimos abrir tu solicitud. Inténtalo de nuevo.',
      _ => null,
    };

    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppDimens.space16,
        children: [
          _field(
            _ProfileField.firstName,
            'Nombre',
            icon: Icons.person_rounded,
            capitalization: TextCapitalization.words,
            validator: _requiredText,
          ),
          _field(
            _ProfileField.firstSurname,
            'Primer apellido',
            icon: Icons.person_rounded,
            capitalization: TextCapitalization.words,
            validator: _requiredText,
          ),
          _field(
            _ProfileField.secondSurname,
            'Segundo apellido',
            icon: Icons.person_rounded,
            capitalization: TextCapitalization.words,
          ),
          _buildPhoneField(),
          if (_legacyPhone != null)
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton(
                onPressed: _saving ? null : _togglePhoneReplacement,
                child: Text(
                  _keepingLegacyPhone ? 'Cambiar número' : 'Cancelar cambio',
                ),
              ),
            ),
          _buildBirthDateField(),
          _field(
            _ProfileField.address,
            'Dirección',
            icon: Icons.location_on_rounded,
            keyboardType: TextInputType.streetAddress,
            capitalization: TextCapitalization.sentences,
            validator: _requiredText,
          ),
          _buildDepartmentField(),
          _field(
            _ProfileField.city,
            'Ciudad',
            capitalization: TextCapitalization.words,
            validator: _validateCity,
          ),
          if (widget.isAdoption)
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              value: _homeVisitConsented,
              onChanged: _saving
                  ? null
                  : (value) => setState(() => _homeVisitConsented = value!),
              title: const Text(
                'Estoy de acuerdo con que el refugio visite mi domicilio '
                'para confirmar mi información.',
              ),
            ),
          Text.rich(
            TextSpan(
              text: 'Acepto la ',
              children: [
                TextSpan(text: 'Política de privacidad', style: legalStyle),
                const TextSpan(text: ' y '),
                TextSpan(text: 'Condiciones', style: legalStyle),
                const TextSpan(text: ' de Appdóptame.'),
              ],
            ),
            style: theme.textTheme.bodyLarge,
          ),
          if (error != null)
            Semantics(
              liveRegion: true,
              child: Text(
                error,
                style: TextStyle(color: theme.colorScheme.error),
              ),
            ),
          FilledButton(
            onPressed: _saving ? null : _submit,
            child: Text(switch (widget.status) {
              ProfileSaveStatus.saving => 'Guardando…',
              ProfileSaveStatus.profileFailed ||
              ProfileSaveStatus.adoptionFailed => 'Reintentar',
              _ => 'Guardar',
            }),
          ),
        ],
      ),
    );
  }
}
