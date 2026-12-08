import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../common/app_dimens.dart';

class ShelterAddDogScreen extends StatelessWidget {
  const ShelterAddDogScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    void closeForm() => context.pop();

    return Scaffold(
      appBar: AppBar(
        leading: BackButton(onPressed: closeForm),
        title: const Text('Agregar perro'),
      ),
      body: SafeArea(
        top: false,
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(AppDimens.space24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: AppDimens.space16,
                children: [
                  TextFormField(
                    decoration: const InputDecoration(labelText: 'Nombre'),
                    textCapitalization: TextCapitalization.words,
                    textInputAction: TextInputAction.next,
                  ),
                  const _DogDetailSelect(
                    label: 'Edad',
                    options: ['Cachorro', 'Joven', 'Adulto', 'Senior'],
                  ),
                  const _DogDetailSelect(
                    label: 'Sexo',
                    options: ['Macho', 'Hembra'],
                  ),
                  const _DogDetailSelect(
                    label: 'Tamaño',
                    options: ['Pequeño', 'Mediano', 'Grande'],
                  ),
                  TextFormField(
                    decoration: const InputDecoration(
                      labelText: 'Descripción',
                      alignLabelWithHint: true,
                    ),
                    textCapitalization: TextCapitalization.sentences,
                    minLines: 3,
                    maxLines: 5,
                  ),
                  OutlinedButton.icon(
                    onPressed: null,
                    style: OutlinedButton.styleFrom(
                      disabledForegroundColor: scheme.onSurfaceVariant,
                      side: BorderSide(color: scheme.outline),
                      minimumSize: const Size(0, 80),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppDimens.radius16),
                      ),
                    ),
                    icon: const Icon(Icons.file_upload_outlined),
                    label: const Text(
                      'Subir foto',
                      textAlign: TextAlign.center,
                    ),
                  ),
                  FilledButton(
                    onPressed: closeForm,
                    child: const Text('Guardar'),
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

class _DogDetailSelect extends StatelessWidget {
  const _DogDetailSelect({required this.label, required this.options});

  final String label;
  final List<String> options;

  @override
  Widget build(BuildContext context) => DropdownButtonFormField<String>(
    decoration: InputDecoration(labelText: label),
    isExpanded: true,
    items: [
      for (final option in options)
        DropdownMenuItem(value: option, child: Text(option)),
    ],
    onChanged: (_) {},
  );
}
