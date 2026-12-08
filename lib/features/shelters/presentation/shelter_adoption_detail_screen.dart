import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../common/app_dimens.dart';
import '../../pets/presentation/preview_card.dart';
import 'shelter_adoption_session.dart';

class ShelterAdoptionDetailScreen extends StatelessWidget {
  const ShelterAdoptionDetailScreen({
    required this.adoptionId,
    required this.expectedStatus,
    super.key,
  });

  final String adoptionId;
  final ShelterAdoptionStatus expectedStatus;

  @override
  Widget build(BuildContext context) {
    final session = ShelterAdoptionScope.of(context);
    final adoption = session.findAdoption(adoptionId);
    final textTheme = Theme.of(context).textTheme;
    final isPending = expectedStatus == ShelterAdoptionStatus.pending;

    void update(void Function(String) action) {
      action(adoptionId);
      context.pop();
    }

    return Scaffold(
      appBar: AppBar(
        leading: BackButton(onPressed: () => context.pop()),
        title: const Text('Solicitud de adopción'),
      ),
      body: SafeArea(
        top: false,
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 620),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(AppDimens.space16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (adoption == null || adoption.status != expectedStatus)
                    const Text('Esta solicitud ya no está disponible.')
                  else ...[
                    Semantics(
                      header: true,
                      child: Text(
                        adoption.dog.name,
                        style: textTheme.headlineLarge,
                      ),
                    ),
                    Text(isPending ? 'Pendiente' : 'En proceso'),
                    const SizedBox(height: AppDimens.space24),
                    PreviewCardSurface(
                      child: Padding(
                        padding: const EdgeInsets.all(AppDimens.space16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          spacing: AppDimens.space16,
                          children: [
                            Semantics(
                              header: true,
                              child: Text(
                                'Solicitante',
                                style: textTheme.titleLarge,
                              ),
                            ),
                            _ApplicantField(
                              label: 'Nombre',
                              value: adoption.applicant,
                            ),
                            _ApplicantField(
                              label: 'Número celular',
                              value: adoption.phone,
                            ),
                            _ApplicantField(
                              label: 'Ciudad',
                              value: adoption.city,
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: AppDimens.space24),
                    if (isPending) ...[
                      FilledButton(
                        onPressed: () => update(session.approve),
                        child: const Text('Aprobar'),
                      ),
                      const SizedBox(height: AppDimens.space8),
                      OutlinedButton(
                        onPressed: () => update(session.reject),
                        child: const Text('Rechazar'),
                      ),
                    ] else
                      FilledButton(
                        onPressed: () => update(session.complete),
                        child: const Text('Finalizar adopción'),
                      ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ApplicantField extends StatelessWidget {
  const _ApplicantField({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: AppDimens.space4,
    children: [
      Text(label, style: Theme.of(context).textTheme.labelLarge),
      Text(value, style: Theme.of(context).textTheme.bodyLarge),
    ],
  );
}
