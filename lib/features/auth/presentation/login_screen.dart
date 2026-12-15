import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../app_text_styles.dart';
import '../../../common/app_dimens.dart';
import '../../../common/widgets/app_wordmark.dart';
import '../../../config/routing/router.dart';
import '../../../di/di.dart';
import 'cubit/login_cubit.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => getIt<LoginCubit>(),
    child: const _LoginForm(),
  );
}

class _LoginForm extends StatefulWidget {
  const _LoginForm();

  @override
  State<_LoginForm> createState() => _LoginFormState();
}

class _LoginFormState extends State<_LoginForm> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _showPassword = false;

  bool get _canContinue =>
      _emailController.text.trim().isNotEmpty &&
      _passwordController.text.isNotEmpty;

  void _submit() {
    context.read<LoginCubit>().signIn(
      _emailController.text,
      _passwordController.text,
    );
  }

  void _openRegistration() {
    FocusScope.of(context).unfocus();
    context.go(AppRoutes.registration);
  }

  void _continueWithGoogle() {
    FocusScope.of(context).unfocus();
    context.read<LoginCubit>().signInWithGoogle();
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final compact = MediaQuery.sizeOf(context).height < 740;
    final login = context.watch<LoginCubit>().state;
    final submitting = login is LoginSubmitting || login is LoginOpeningGoogle;

    return _BackgroundWrapper(
      child: Scaffold(
        // appBar: AppBar(title: AppWordmark(fontSize: 25), automaticallyImplyLeading: false, centerTitle: false),
        body: _BackgroundWrapper(
          child: SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) => Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: EdgeInsetsGeometry.symmetric(
                      vertical: AppDimens.space16,
                      horizontal: AppDimens.space16,
                    ),
                    child: AppWordmark(fontSize: 25),
                  ),
                  Expanded(
                    child: Center(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 480),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            mainAxisSize: MainAxisSize.min,

                            children: [
                              // SizedBox(height: compact ? AppDimens.space16 : AppDimens.space24),
                              Text(
                                '¡Hola!',
                                style: AppTextStyles.greeting.copyWith(
                                  fontSize: compact ? 48 : 56,
                                  color: scheme.onSurface,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Tu próximo gran amigo te espera.',
                                style: theme.textTheme.bodyLarge?.copyWith(
                                  color: scheme.onSurfaceVariant,
                                ),
                              ),
                              const SizedBox(height: 28),
                              _FieldLabel(label: 'Correo electrónico'),
                              const SizedBox(height: 8),
                              TextField(
                                key: const Key('emailField'),
                                controller: _emailController,
                                enabled: !submitting,
                                onChanged: (_) => setState(() {}),
                                keyboardType: TextInputType.emailAddress,
                                textInputAction: TextInputAction.next,
                                autofillHints: const [AutofillHints.email],
                                decoration: const InputDecoration(
                                  hintText: 'Ingresa tu correo electrónico',
                                  prefixIcon: Icon(Icons.mail_outline_rounded),
                                ),
                              ),
                              const SizedBox(height: 22),
                              _FieldLabel(label: 'Contraseña'),
                              const SizedBox(height: 8),
                              TextField(
                                key: const Key('passwordField'),
                                controller: _passwordController,
                                enabled: !submitting,
                                onChanged: (_) => setState(() {}),
                                obscureText: !_showPassword,
                                textInputAction: TextInputAction.done,
                                onSubmitted: (_) {
                                  if (_canContinue && !submitting) _submit();
                                },
                                autofillHints: const [AutofillHints.password],
                                decoration: InputDecoration(
                                  hintText: 'Ingresa tu contraseña',
                                  prefixIcon: const Icon(
                                    Icons.lock_outline_rounded,
                                  ),
                                  suffixIcon: IconButton(
                                    key: const Key('passwordVisibilityButton'),
                                    tooltip: _showPassword
                                        ? 'Ocultar contraseña'
                                        : 'Mostrar contraseña',
                                    onPressed: () => setState(() {
                                      _showPassword = !_showPassword;
                                    }),
                                    icon: Icon(
                                      _showPassword
                                          ? Icons.visibility_off_outlined
                                          : Icons.visibility_outlined,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 10),
                              Wrap(
                                alignment: WrapAlignment.spaceBetween,
                                spacing: 8,
                                runSpacing: 8,
                                children: [
                                  Text(
                                    'Mín. 8 caracteres',
                                    style: theme.textTheme.bodyMedium?.copyWith(
                                      color: scheme.onSurfaceVariant,
                                    ),
                                  ),
                                  Text(
                                    '¿Olvidaste tu contraseña?',
                                    style: theme.textTheme.bodyMedium?.copyWith(
                                      color: scheme.primary,
                                      decoration: TextDecoration.underline,
                                      decorationColor: scheme.primary,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 32),
                              if (login case LoginFailed(:final message)) ...[
                                Semantics(
                                  liveRegion: true,
                                  child: Text(
                                    message,
                                    style: theme.textTheme.bodyMedium?.copyWith(
                                      color: scheme.error,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 8),
                              ],
                              FilledButton(
                                key: const Key('loginButton'),
                                onPressed: _canContinue && !submitting
                                    ? _submit
                                    : null,
                                child: Text(
                                  login is LoginSubmitting
                                      ? 'Iniciando sesión…'
                                      : 'Iniciar sesión',
                                ),
                              ),
                              const SizedBox(height: 34),
                              Row(
                                children: [
                                  Expanded(
                                    child: Divider(color: scheme.outline),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                    ),
                                    child: Text(
                                      'o continúa con',
                                      style: theme.textTheme.bodyLarge,
                                    ),
                                  ),
                                  Expanded(
                                    child: Divider(color: scheme.outline),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 22),
                              OutlinedButton.icon(
                                key: const Key('googleSignInButton'),
                                onPressed: submitting
                                    ? null
                                    : _continueWithGoogle,
                                style: OutlinedButton.styleFrom(
                                  minimumSize: const Size(0, 48),
                                  backgroundColor: Colors.white,
                                  foregroundColor: const Color(0xFF1F1F1F),
                                  side: const BorderSide(
                                    color: Color(0xFF747775),
                                  ),
                                ),
                                icon: Image.asset(
                                  'assets/images/google-sign-in-mark.png',
                                  width: 20,
                                  height: 20,
                                  excludeFromSemantics: true,
                                ),
                                label: const Text('Continuar con Google'),
                              ),
                              const SizedBox(height: 28),
                              Wrap(
                                alignment: WrapAlignment.center,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                spacing: 5,
                                children: [
                                  Text(
                                    '¿Todavía no tienes cuenta?',
                                    style: theme.textTheme.bodyLarge,
                                  ),
                                  TextButton(
                                    onPressed: submitting
                                        ? null
                                        : _openRegistration,
                                    child: const Text(
                                      'Regístrate aquí',
                                      style: TextStyle(
                                        decoration: TextDecoration.underline,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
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

class _BackgroundWrapper extends StatelessWidget {
  const _BackgroundWrapper({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final pawSize = MediaQuery.sizeOf(context).width * 0.75;
    return Stack(
      children: [
        Positioned(
          // Keep only the lower-left quarter of the image in view.
          right: -pawSize * (0.3),
          top: -pawSize * (0.1),
          width: pawSize,
          height: pawSize,
          child: RotatedBox(
            quarterTurns: 2,
            child: Opacity(
              opacity: 0.1,
              child: Image.asset(
                'assets/images/dog-paw.png',
                color: Color.fromRGBO(221, 36, 49, 1),
                // color: Color.fromRGBO(227, 6, 20, 1),
                // Theme.of(context).primaryColor
              ),
            ),
          ),
        ),
        Positioned(
          left: -pawSize * (0.3),
          bottom: -pawSize * (0.5),
          width: pawSize,
          height: pawSize,
          child: Transform.rotate(
            angle: math.pi / 8.0,
            child: Image.asset('assets/images/cocker-spaniel.png'),
          ),
        ),
        child,
      ],
    );
  }
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(left: 4),
    child: Text(
      label,
      style: Theme.of(context).textTheme.titleMedium
          ?.copyWith(fontWeight: FontWeight.w700),
    ),
  );
}
