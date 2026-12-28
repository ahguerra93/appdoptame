import 'package:flutter/material.dart';

import '../domain/shelter_identity_verification.dart';

class ShelterVerificationBanner extends StatelessWidget {
  const ShelterVerificationBanner({
    super.key,
    required this.status,
    required this.onVerify,
  });

  final ShelterIdentityStatus? status;
  final VoidCallback? onVerify;

  String get _label => switch (status) {
    ShelterIdentityStatus.pending => 'Identidad en revisión',
    ShelterIdentityStatus.rejected => 'Pendiente: volver a verificar identidad',
    _ => 'Pendiente: verificar identidad',
  };

  Future<void> _showDetails(BuildContext context) async {
    final (description, action) = switch (status) {
      ShelterIdentityStatus.pending => (
        'Recibimos tus documentos. Tu identidad está en revisión.',
        null,
      ),
      ShelterIdentityStatus.rejected => (
        'No pudimos verificar tu identidad. Puedes volver a enviar tus documentos.',
        'Volver a verificar',
      ),
      _ => (
        'Verifica tu identidad para generar confianza y ayudar a que más mascotas encuentren un hogar.',
        'Verificar identidad',
      ),
    };

    final verify = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Verificación de identidad'),
        content: Text(description),
        scrollable: true,
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cerrar'),
          ),
          if (action != null && onVerify != null)
            TextButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: Text(action),
            ),
        ],
      ),
    );
    if (context.mounted && verify == true) onVerify?.call();
  }

  @override
  Widget build(BuildContext context) => Card(
    color: Theme.of(context).colorScheme.secondaryContainer,
    child: ListTile(
      dense: true,
      title: Text(_label, maxLines: 1, overflow: TextOverflow.ellipsis),
      trailing: IconButton(
        tooltip: 'Información sobre la verificación',
        onPressed: () => _showDetails(context),
        icon: const Icon(Icons.info_outline),
      ),
    ),
  );
}
