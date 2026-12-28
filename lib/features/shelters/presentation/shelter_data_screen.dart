import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../common/app_dimens.dart';
import '../../../common/domain/bolivian_department.dart';
import '../../../common/widgets/bolivian_cellphone_formatter.dart';
import '../../../common/widgets/bolivian_department_field.dart';
import '../../../common/widgets/onboarding_step_screen.dart';
import '../../../config/routing/router.dart';
import '../../../di/di.dart';
import '../../auth/presentation/cubit/session_cubit.dart';
import '../domain/shelter_registration.dart';
import '../domain/shelter_registration_readiness.dart';
import 'cubit/shelter_data_cubit.dart';
import 'shelter_approval_screen.dart';

class ShelterDataScreen extends StatelessWidget {
  const ShelterDataScreen({super.key, this.shelterId});

  final String? shelterId;

  static String? _accountId(SessionCubit cubit) => switch (cubit.state) {
    SessionSignedIn(:final account, signingOut: false) => account.id,
    _ => null,
  };

  @override
  Widget build(BuildContext context) {
    final accountId = context.select(_accountId);
    if (accountId == null) return const SizedBox.shrink();
    return BlocProvider(
      key: ValueKey((accountId, shelterId)),
      create: (_) => getIt<ShelterDataCubit>(param1: accountId, param2: shelterId)..load(),
      child: _ShelterDataPage(accountId: accountId),
    );
  }
}

class _ShelterDataPage extends StatelessWidget {
  const _ShelterDataPage({required this.accountId});

  final String accountId;

  void _onSaved(BuildContext context, ShelterDataState state) {
    final shelterId = state.registration?.id;
    if (state.status == ShelterDataStatus.saved &&
        shelterId != null &&
        ModalRoute.isCurrentOf(context) == true &&
        ShelterDataScreen._accountId(context.read<SessionCubit>()) == accountId) {
      context.pushReplacementNamed(
        state.registrationComplete ? AppRoutes.shelterApprovalName : AppRoutes.shelterPhotosName,
        extra: state.registrationComplete ? ShelterApprovalOrigin.registrationCompleted : null,
        queryParameters: {AppRoutes.shelterRegistrationId: shelterId},
      );
    }
  }

  @override
  Widget build(BuildContext context) => BlocConsumer<ShelterDataCubit, ShelterDataState>(
    listener: _onSaved,
    builder: (context, state) => PopScope(
      canPop: !state.busy,
      child: OnboardingStepScreen(
        title: 'Datos del refugio',
        description: 'Agrega los datos de contacto y la dirección de tu refugio.',
        canGoBack: !state.busy,
        children: switch (state.status) {
          ShelterDataStatus.loading => const [
            Center(child: CircularProgressIndicator(semanticsLabel: 'Cargando datos del refugio')),
          ],
          ShelterDataStatus.loadFailed => [
            const Text('No pudimos cargar los datos del refugio.'),
            OutlinedButton(onPressed: context.read<ShelterDataCubit>().load, child: const Text('Reintentar')),
          ],
          _ => [_ShelterDataForm(key: ValueKey(state.registration?.id), accountId: accountId, state: state)],
        },
      ),
    ),
  );
}

enum _Field { name, phone, email, address, city }

class _ShelterDataForm extends StatefulWidget {
  const _ShelterDataForm({super.key, required this.accountId, required this.state});

  final String accountId;
  final ShelterDataState state;

  @override
  State<_ShelterDataForm> createState() => _ShelterDataFormState();
}

class _ShelterDataFormState extends State<_ShelterDataForm> {
  static final _emailPattern = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');

  final _form = GlobalKey<FormState>();
  late final Map<_Field, TextEditingController> _controllers;
  BolivianDepartment? _department;
  String? _legacyPhone;
  bool _replacingPhone = false;

  ShelterDataCubit get _cubit => context.read<ShelterDataCubit>();
  bool get _rejected => widget.state.registration?.status == ShelterRegistrationStatus.rejected;
  bool get _editable => !widget.state.busy && !widget.state.retrying;
  bool get _keepingLegacyPhone => _legacyPhone != null && !_replacingPhone;

  @override
  void initState() {
    super.initState();
    final details = widget.state.registration?.details;
    final phone = details?.phone;
    final mobile = phone == null ? null : BolivianCellphoneFormatter.toInternational(phone);
    _legacyPhone = mobile == null ? phone : null;
    _department = details?.department;
    final values = {
      _Field.name: details?.name,
      _Field.phone: mobile == null ? phone : BolivianCellphoneFormatter.formatDigits(mobile.substring(4)),
      _Field.email: details?.contactEmail,
      _Field.address: details?.address,
      _Field.city: details?.city,
    };
    _controllers = values.map((field, text) => MapEntry(field, TextEditingController(text: text)));
  }

  @override
  void dispose() {
    for (final controller in _controllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  String _text(_Field field) => _controllers[field]!.text.trim();

  static String? _optionalText(String? value) {
    final trimmed = value?.trim();
    return trimmed == null || trimmed.isEmpty ? null : trimmed;
  }

  static String? _requiredText(String? value) => _optionalText(value) == null ? 'Completa este campo.' : null;

  String? _validatePhone(String? value) {
    if (_keepingLegacyPhone) return null;
    if (_requiredText(value) case final error?) return error;
    return BolivianCellphoneFormatter.toInternational(value!) == null
        ? 'Ingresa un celular boliviano de 8 dígitos que empiece con 5, 6 o 7.'
        : null;
  }

  static String? _validateEmail(String? value) {
    final email = _optionalText(value);
    return email == null || _emailPattern.hasMatch(email) ? null : 'Ingresa un correo electrónico válido.';
  }

  void _togglePhoneReplacement() {
    setState(() {
      _replacingPhone = !_replacingPhone;
      _controllers[_Field.phone]!.text = _replacingPhone ? '' : _legacyPhone!;
    });
  }

  void _submit() {
    if (!_editable || !_form.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    _cubit.submit(
      ShelterRegistrationDetails(
        name: _text(_Field.name),
        phone: _keepingLegacyPhone ? _legacyPhone! : BolivianCellphoneFormatter.toInternational(_text(_Field.phone))!,
        contactEmail: _optionalText(_text(_Field.email)),
        address: _text(_Field.address),
        city: _text(_Field.city),
        department: _department,
      ),
    );
  }

  Widget _field(
    _Field field,
    String label, {
    IconData? icon,
    String? hint,
    String? prefix,
    bool readOnly = false,
    TextInputType? keyboard,
    List<TextInputFormatter>? formatters,
    FormFieldValidator<String>? validator,
  }) => TextFormField(
    controller: _controllers[field],
    enabled: _editable,
    readOnly: readOnly,
    keyboardType: keyboard,
    inputFormatters: formatters,
    validator: validator,
    decoration: InputDecoration(
      labelText: label,
      hintText: hint,
      prefixText: prefix,
      errorMaxLines: 3,
      prefixIcon: icon == null ? null : Icon(icon),
      floatingLabelBehavior: prefix == null ? null : FloatingLabelBehavior.always,
    ),
  );

  String _actionLabel() {
    final status = widget.state.status;
    if (status == ShelterDataStatus.resumeSubmission) return 'Continuar';
    if (widget.state.retrying || status == ShelterDataStatus.saveFailed) {
      return 'Reintentar';
    }
    return _rejected ? 'Guardar y reenviar' : 'Continuar';
  }

  String? _progressLabel() => switch (widget.state.status) {
    ShelterDataStatus.savingDetails => 'Guardando datos…',
    ShelterDataStatus.savingPhotos => 'Guardando fotos…',
    ShelterDataStatus.removingPhoto => 'Quitando foto…',
    _ => null,
  };

  String? _errorLabel() => switch (widget.state.status) {
    ShelterDataStatus.saveFailed => 'No pudimos guardar los datos del refugio. Intenta de nuevo.',
    ShelterDataStatus.photosFailed =>
      'No pudimos confirmar que se guardaron todas las fotos. Reintenta para continuar.',
    ShelterDataStatus.photoLimitReached => 'El refugio admite hasta cinco fotos. Quita una foto para continuar.',
    ShelterDataStatus.removalFailed => 'No pudimos terminar de quitar la foto. Intenta de nuevo.',
    _ => null,
  };

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final state = widget.state;
    return Form(
      key: _form,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppDimens.space16,
        children: [
          if ((_rejected ? state.registration?.rejectionReason : null) case final String reason)
            Text(reason, style: TextStyle(color: colors.error)),
          _field(_Field.name, 'Nombre del refugio', icon: Icons.home_rounded, validator: _requiredText),
          _field(
            _Field.phone,
            'Número celular',
            icon: Icons.phone_android_rounded,
            hint: _keepingLegacyPhone ? null : 'XXX-XXXX',
            prefix: _keepingLegacyPhone ? null : BolivianCellphoneFormatter.prefix,
            keyboard: TextInputType.phone,
            readOnly: _keepingLegacyPhone,
            formatters: _keepingLegacyPhone ? null : const [BolivianCellphoneFormatter()],
            validator: _validatePhone,
          ),
          if (_legacyPhone != null)
            TextButton(
              onPressed: _editable ? _togglePhoneReplacement : null,
              child: Text(_replacingPhone ? 'Mantener número guardado' : 'Cambiar número celular'),
            ),
          _field(
            _Field.email,
            'Correo de contacto (opcional)',
            icon: Icons.email_outlined,
            keyboard: TextInputType.emailAddress,
            validator: _validateEmail,
          ),
          _field(_Field.address, 'Dirección', icon: Icons.location_on_outlined, validator: _requiredText),
          BolivianDepartmentField(
            value: _department,
            onChanged: _editable ? (value) => setState(() => _department = value) : null,
          ),
          _field(_Field.city, 'Ciudad', validator: _requiredText),
          if (_progressLabel() case final progress?) ...[
            const LinearProgressIndicator(),
            Semantics(liveRegion: true, child: Text(progress)),
          ],
          if (_errorLabel() case final error?)
            Semantics(
              liveRegion: true,
              child: Text(error, style: TextStyle(color: colors.error)),
            ),
          FilledButton(
            onPressed: state.busy
                ? null
                : state.retrying
                ? _cubit.retry
                : _submit,
            child: Text(_actionLabel()),
          ),
        ],
      ),
    );
  }
}
