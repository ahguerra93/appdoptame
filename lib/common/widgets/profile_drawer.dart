import 'package:flutter/material.dart';

import '../app_dimens.dart';

class ProfileDrawer extends StatelessWidget {
  const ProfileDrawer({
    this.switchLabel,
    this.switchIcon,
    this.onSwitchMode,
    required this.onLogout,
    this.onOpenAdmin,
    this.onRetryAccess,
    super.key,
  });

  final String? switchLabel;
  final IconData? switchIcon;
  final VoidCallback? onSwitchMode;
  final VoidCallback onLogout;
  final VoidCallback? onOpenAdmin;
  final VoidCallback? onRetryAccess;

  void _closeThen(BuildContext context, VoidCallback action) {
    Scaffold.of(context).closeEndDrawer();
    action();
  }

  @override
  Widget build(BuildContext context) {
    return Drawer(
      semanticLabel: 'Perfil',
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppDimens.space16),
          children: [
            Text('user', style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: AppDimens.space16),
            if ((switchLabel, switchIcon, onSwitchMode) case (
              final label?,
              final icon?,
              final switchMode?,
            ))
              OutlinedButton.icon(
                onPressed: () => _closeThen(context, switchMode),
                icon: Icon(icon),
                label: Text(label, textAlign: TextAlign.center),
              ),
            if (onOpenAdmin case final openAdmin?)
              OutlinedButton.icon(
                onPressed: () => _closeThen(context, openAdmin),
                icon: const Icon(Icons.admin_panel_settings_rounded),
                label: const Text(
                  'Cambiar a la vista de administración',
                  textAlign: TextAlign.center,
                ),
              ),
            if (onRetryAccess case final retryAccess?) ...[
              const Text('No pudimos comprobar tu acceso.'),
              TextButton(
                onPressed: retryAccess,
                child: const Text('Reintentar'),
              ),
            ],
            TextButton(
              onPressed: () => _closeThen(context, onLogout),
              child: const Text('Cerrar sesión'),
            ),
          ],
        ),
      ),
    );
  }
}
