import 'package:flutter/material.dart';

import '../app_dimens.dart';

class IdentityDocumentSlot extends StatelessWidget {
  const IdentityDocumentSlot({
    super.key,
    required this.label,
    required this.uploadButtonKey,
    required this.saved,
    required this.selected,
    required this.onPick,
  });

  final String label;
  final Key uploadButtonKey;
  final bool saved;
  final bool selected;
  final VoidCallback? onPick;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppDimens.space8,
      children: [
        Text(label, style: Theme.of(context).textTheme.titleMedium),
        if (saved)
          const Text('Archivo guardado')
        else
          OutlinedButton.icon(
            key: uploadButtonKey,
            onPressed: onPick,
            icon: Icon(selected ? Icons.check : Icons.file_upload_outlined),
            label: Text(selected ? 'Cambiar foto' : 'Subir archivo'),
          ),
      ],
    );
  }
}
