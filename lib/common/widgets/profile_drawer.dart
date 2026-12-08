import 'package:flutter/material.dart';

import '../app_dimens.dart';

class ProfileDrawer extends StatelessWidget {
  const ProfileDrawer({
    required this.switchLabel,
    required this.switchIcon,
    required this.onSwitchMode,
    required this.onLogout,
    this.onOpenAdmin,
    super.key,
  });

  final String switchLabel;
  final IconData switchIcon;
  final VoidCallback onSwitchMode;
  final VoidCallback onLogout;
  final VoidCallback? onOpenAdmin;

  @override
  Widget build(BuildContext context) {
    void closeThen(VoidCallback action) {
      Scaffold.of(context).closeEndDrawer();
      action();
    }

    return Drawer(
      semanticLabel: 'Perfil',
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppDimens.space16),
          children: [
            Text('user', style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: AppDimens.space16),
            OutlinedButton.icon(
              onPressed: () => closeThen(onSwitchMode),
              icon: Icon(switchIcon),
              label: Text(switchLabel, textAlign: TextAlign.center),
            ),
            if (onOpenAdmin case final openAdmin?)
              OutlinedButton.icon(
                onPressed: () => closeThen(openAdmin),
                icon: const Icon(Icons.admin_panel_settings_rounded),
                label: const Text(
                  'Cambiar a la vista de administración',
                  textAlign: TextAlign.center,
                ),
              ),
            TextButton(
              onPressed: () => closeThen(onLogout),
              child: const Text('Cerrar sesión'),
            ),
          ],
        ),
      ),
    );
  }
}
