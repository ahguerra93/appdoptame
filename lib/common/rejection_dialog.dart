import 'package:flutter/material.dart';

Future<void> showRejectionDialog(
  BuildContext context, {
  required Future<bool> Function(String reason, bool identityRelated) submit,
  String title = 'Rechazar solicitud',
  bool showIdentityRelated = true,
}) => showDialog<void>(
  context: context,
  barrierDismissible: false,
  builder: (_) => _RejectionDialog(
    submit: submit,
    title: title,
    showIdentityRelated: showIdentityRelated,
  ),
);

class _RejectionDialog extends StatefulWidget {
  const _RejectionDialog({
    required this.submit,
    required this.title,
    required this.showIdentityRelated,
  });
  final String title;
  final bool showIdentityRelated;
  final Future<bool> Function(String, bool) submit;

  @override
  State<_RejectionDialog> createState() => _RejectionDialogState();
}

class _RejectionDialogState extends State<_RejectionDialog> {
  final _reason = TextEditingController();
  bool _identityRelated = false;
  bool _saving = false;
  bool _invalid = false;
  bool _failed = false;

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_reason.text.trim().isEmpty) {
      setState(() => _invalid = true);
      return;
    }
    setState(() {
      _saving = true;
      _failed = false;
    });
    final saved = await widget.submit(_reason.text.trim(), _identityRelated);
    if (!mounted) return;
    if (saved) {
      Navigator.of(context).pop();
      return;
    }
    setState(() {
      _saving = false;
      _failed = true;
    });
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !_saving,
    child: AlertDialog(
      title: Text(widget.title),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _reason,
              enabled: !_saving,
              maxLines: 3,
              decoration: InputDecoration(
                labelText: 'Motivo del rechazo',
                errorText: _invalid ? 'Escribe un motivo.' : null,
              ),
              onChanged: (_) {
                if (_invalid) setState(() => _invalid = false);
              },
            ),
            if (widget.showIdentityRelated)
              CheckboxListTile(
                value: _identityRelated,
                onChanged: _saving
                    ? null
                    : (value) =>
                          setState(() => _identityRelated = value ?? false),
                title: const Text(
                  'El motivo está relacionado con la identidad',
                ),
                subtitle: const Text(
                  'La persona deberá verificar su identidad nuevamente al volver a solicitar.',
                ),
              ),
            if (_failed)
              const Text(
                'No pudimos guardar la decisión. Revisa el estado e intenta de nuevo.',
              ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.of(context).pop(),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          onPressed: _saving ? null : _submit,
          child: const Text('Rechazar'),
        ),
      ],
    ),
  );
}
