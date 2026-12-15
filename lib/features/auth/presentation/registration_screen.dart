import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../common/app_dimens.dart';
import '../../../config/routing/router.dart';
import '../../../di/di.dart';
import 'cubit/registration_cubit.dart';

class RegistrationScreen extends StatelessWidget {
  const RegistrationScreen({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => getIt<RegistrationCubit>(),
    child: const _RegistrationForm(),
  );
}

class _RegistrationForm extends StatefulWidget {
  const _RegistrationForm();

  @override
  State<_RegistrationForm> createState() => _RegistrationFormState();
}

class _RegistrationFormState extends State<_RegistrationForm> {
  static final _emailPattern = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _showPassword = false;

  String? _validateEmail(String? value) =>
      _emailPattern.hasMatch(value?.trim() ?? '')
      ? null
      : 'Ingresa un correo electrónico válido.';

  String? _validatePassword(String? value) =>
      (value?.characters.length ?? 0) < 8 ? 'Usa al menos 8 caracteres.' : null;

  void _togglePassword() => setState(() => _showPassword = !_showPassword);

  void _returnToLogin() => context.go(AppRoutes.login);

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    context.read<RegistrationCubit>().submit(_email.text, _password.text);
  }

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final state = context.watch<RegistrationCubit>().state;
    final busy =
        state is RegistrationSubmitting || state is RegistrationAwaitingSession;

    return PopScope(
      canPop: !busy,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Crear cuenta'),
          automaticallyImplyLeading: false,
          leading: busy ? null : BackButton(onPressed: _returnToLogin),
        ),
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(AppDimens.space24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 480),
                child: state is RegistrationEmailConfirmation
                    ? _EmailConfirmation(onReturn: _returnToLogin)
                    : Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          spacing: AppDimens.space16,
                          children: [
                            TextFormField(
                              controller: _email,
                              enabled: !busy,
                              validator: _validateEmail,
                              keyboardType: TextInputType.emailAddress,
                              textInputAction: TextInputAction.next,
                              autofillHints: const [AutofillHints.email],
                              decoration: const InputDecoration(
                                labelText: 'Correo electrónico',
                                prefixIcon: Icon(Icons.mail_outline_rounded),
                              ),
                            ),
                            TextFormField(
                              controller: _password,
                              enabled: !busy,
                              validator: _validatePassword,
                              obscureText: !_showPassword,
                              autocorrect: false,
                              enableSuggestions: false,
                              textInputAction: TextInputAction.done,
                              onFieldSubmitted: busy ? null : (_) => _submit(),
                              autofillHints: const [AutofillHints.newPassword],
                              decoration: InputDecoration(
                                labelText: 'Contraseña',
                                helperText: 'Mín. 8 caracteres',
                                prefixIcon: const Icon(
                                  Icons.lock_outline_rounded,
                                ),
                                suffixIcon: IconButton(
                                  tooltip: _showPassword
                                      ? 'Ocultar contraseña'
                                      : 'Mostrar contraseña',
                                  onPressed: busy ? null : _togglePassword,
                                  icon: Icon(
                                    _showPassword
                                        ? Icons.visibility_off_outlined
                                        : Icons.visibility_outlined,
                                  ),
                                ),
                              ),
                            ),
                            if (state case RegistrationFailed(:final message))
                              Semantics(
                                liveRegion: true,
                                child: Text(
                                  message,
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    color: theme.colorScheme.error,
                                  ),
                                ),
                              ),
                            FilledButton(
                              onPressed: busy ? null : _submit,
                              child: Text(
                                busy ? 'Creando cuenta…' : 'Crear cuenta',
                              ),
                            ),
                          ],
                        ),
                      ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _EmailConfirmation extends StatelessWidget {
  const _EmailConfirmation({required this.onReturn});

  final VoidCallback onReturn;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: AppDimens.space16,
    children: [
      Semantics(
        liveRegion: true,
        header: true,
        child: Text(
          'Revisa tu correo',
          style: Theme.of(context).textTheme.headlineLarge,
        ),
      ),
      const Text(
        'Confirma tu correo con el enlace del mensaje y vuelve a iniciar sesión.',
      ),
      FilledButton(
        onPressed: onReturn,
        child: const Text('Volver a iniciar sesión'),
      ),
    ],
  );
}
