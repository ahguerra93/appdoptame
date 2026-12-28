import 'package:flutter/material.dart';

import '../app_dimens.dart';

class ProfileDrawer extends StatelessWidget {
  const ProfileDrawer({
    this.header,
    this.switchLabel,
    this.switchIcon,
    this.onSwitchMode,
    required this.onLogout,
    this.onOpenAdmin,
    this.onOpenShelterInfo,
    this.onRetryAccess,
    super.key,
  });

  final Widget? header;
  final String? switchLabel;
  final IconData? switchIcon;
  final VoidCallback? onSwitchMode;
  final VoidCallback onLogout;
  final VoidCallback? onOpenAdmin;
  final VoidCallback? onOpenShelterInfo;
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
        child: LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            padding: const EdgeInsets.all(AppDimens.space16),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: (constraints.maxHeight - 2 * AppDimens.space16)
                    .clamp(0, double.infinity),
              ),
              child: IntrinsicHeight(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    header ??
                        Text(
                          'Perfil',
                          style: Theme.of(context).textTheme.headlineSmall,
                        ),
                    const SizedBox(height: AppDimens.space24),
                    if (onOpenShelterInfo case final openInfo?) ...[
                      const Divider(height: 1),
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: Icon(
                          Icons.home_outlined,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                        title: Text(
                          'Información del refugio',
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.primary,
                          ),
                        ),
                        trailing: Icon(
                          Icons.chevron_right,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                        onTap: () => _closeThen(context, openInfo),
                      ),
                      const Divider(height: 1),
                    ],
                    const Spacer(),
                    if (onRetryAccess case final retryAccess?) ...[
                      const Text('No pudimos comprobar tu acceso.'),
                      TextButton(
                        onPressed: retryAccess,
                        child: const Text('Reintentar'),
                      ),
                    ],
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
                    TextButton(
                      onPressed: () => _closeThen(context, onLogout),
                      child: const Text('Cerrar sesión'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
