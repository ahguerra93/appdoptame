import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../common/app_dimens.dart';
import '../../../di/di.dart';
import '../../auth/domain/account_access.dart';
import '../../auth/presentation/cubit/session_cubit.dart';
import '../domain/adopter_identity_review.dart';
import 'cubit/adopter_identity_review_cubit.dart';

class AdopterIdentityReviewScreen extends StatelessWidget {
  const AdopterIdentityReviewScreen({required this.requestId, super.key});
  final String requestId;
  static String? account(SessionState state) => switch (state) {
    SessionSignedIn(:final account, :final access, signingOut: false)
        when access?.allows(AccountPermission.manageShelters) == true =>
      account.id,
    _ => null,
  };
  @override
  Widget build(BuildContext context) {
    final id = context.select((SessionCubit cubit) => account(cubit.state));
    if (id == null) return const SizedBox.shrink();
    return BlocProvider(
      key: ValueKey((id, requestId)),
      create: (_) =>
          getIt<AdopterIdentityReviewCubit>(param1: id, param2: requestId)
            ..load(),
      child: const _ReviewPage(),
    );
  }
}

class _ReviewPage extends StatefulWidget {
  const _ReviewPage();
  @override
  State<_ReviewPage> createState() => _ReviewPageState();
}

class _ReviewPageState extends State<_ReviewPage> {
  bool _openingDocument = false;

  Future<void> _open(String label, Uint8List image) async {
    if (_openingDocument) return;
    final session = context.read<SessionCubit>();
    final account = AdopterIdentityReviewScreen.account(session.state);
    if (account == null) return;
    _openingDocument = true;
    try {
      await showDialog<void>(
        context: context,
        useRootNavigator: false,
        builder: (context) => BlocListener<SessionCubit, SessionState>(
          bloc: session,
          listenWhen: (_, state) =>
              AdopterIdentityReviewScreen.account(state) != account,
          listener: (context, _) {
            final route = ModalRoute.of(context);
            if (route != null && route.isActive) {
              Navigator.of(context).removeRoute(route);
            }
          },
          child: Dialog(
            child: Stack(
              children: [
                InteractiveViewer(maxScale: 5, child: _Image(image, label)),
                const PositionedDirectional(
                  top: 8,
                  end: 8,
                  child: CloseButton(),
                ),
              ],
            ),
          ),
        ),
      );
    } finally {
      _openingDocument = false;
    }
  }

  Future<void> _correction() async {
    final cubit = context.read<AdopterIdentityReviewCubit>();
    final reason = await showDialog<String>(
      context: context,
      builder: (context) => const _CorrectionDialog(),
    );
    if (reason != null && mounted) {
      await cubit.decide(approved: false, reason: reason);
    }
  }

  @override
  Widget build(
    BuildContext context,
  ) => BlocConsumer<AdopterIdentityReviewCubit, AdopterReviewState>(
    listener: (context, state) {
      if (state.status == AdopterReviewStatus.saved) context.pop(true);
    },
    builder: (context, state) {
      final cubit = context.read<AdopterIdentityReviewCubit>();
      final saving = state.status == AdopterReviewStatus.saving;
      final review = state.review;
      return PopScope(
        canPop: !saving,
        child: Scaffold(
          appBar: AppBar(title: const Text('Verificación de identidad')),
          body: SafeArea(
            top: false,
            child: ListView(
              padding: const EdgeInsets.all(AppDimens.space16),
              children: [
                Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 620),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: AppDimens.space16,
                      children: [
                        if (state.status == AdopterReviewStatus.loading ||
                            state.status == AdopterReviewStatus.saved)
                          const Center(
                            child: CircularProgressIndicator(
                              semanticsLabel: 'Cargando verificación',
                            ),
                          ),
                        if (state.status == AdopterReviewStatus.unavailable ||
                            state.status == AdopterReviewStatus.conflict) ...[
                          const Text(
                            'Esta verificación ya no está disponible para revisión.',
                          ),
                          OutlinedButton(
                            onPressed: () => context.pop(true),
                            child: const Text('Volver a la solicitud'),
                          ),
                        ],
                        if (review == null &&
                            state.status == AdopterReviewStatus.failed) ...[
                          const Text('No pudimos cargar la verificación.'),
                          OutlinedButton(
                            onPressed: cubit.load,
                            child: const Text('Reintentar'),
                          ),
                        ],
                        if (review != null) ...[
                          for (final type in AdopterIdentityDocument.values)
                            Builder(
                              builder: (context) {
                                final label = switch (type) {
                                  AdopterIdentityDocument.photoWithId =>
                                    'Foto con ID',
                                  AdopterIdentityDocument.officialId =>
                                    'Identificación oficial',
                                };
                                final image = review.images[type];
                                return Card(
                                  clipBehavior: Clip.antiAlias,
                                  child: InkWell(
                                    onTap: image == null || saving
                                        ? null
                                        : () => _open(label, image),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.stretch,
                                      children: [
                                        ListTile(title: Text(label)),
                                        if (image == null)
                                          const Padding(
                                            padding: EdgeInsets.all(
                                              AppDimens.space16,
                                            ),
                                            child: Text('Imagen no disponible'),
                                          )
                                        else
                                          SizedBox(
                                            height: 145,
                                            child: _Image(image, label),
                                          ),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            ),
                          if (!state.hasBoth) ...[
                            const Text(
                              'Se necesitan las dos imágenes para aprobar la identidad.',
                            ),
                            OutlinedButton(
                              onPressed: saving ? null : cubit.load,
                              child: const Text('Reintentar imágenes'),
                            ),
                          ],
                          if (state.status == AdopterReviewStatus.failed)
                            const Text(
                              'No pudimos guardar la decisión. Inténtalo de nuevo.',
                            ),
                          if (saving)
                            const LinearProgressIndicator(
                              semanticsLabel: 'Guardando decisión',
                            ),
                          FilledButton(
                            onPressed: !saving && state.hasBoth
                                ? () => cubit.decide(approved: true)
                                : null,
                            child: const Text('Aprobar identidad'),
                          ),
                          OutlinedButton(
                            onPressed: saving ? null : _correction,
                            child: const Text('Solicitar corrección'),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    },
  );
}

class _CorrectionDialog extends StatefulWidget {
  const _CorrectionDialog();
  @override
  State<_CorrectionDialog> createState() => _CorrectionDialogState();
}

class _CorrectionDialogState extends State<_CorrectionDialog> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Solicitar corrección'),
    content: TextField(
      controller: _controller,
      maxLines: 3,
      onChanged: (_) => setState(() {}),
      decoration: const InputDecoration(labelText: 'Motivo de la corrección'),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Cancelar'),
      ),
      FilledButton(
        onPressed: _controller.text.trim().isEmpty
            ? null
            : () => Navigator.pop(context, _controller.text.trim()),
        child: const Text('Enviar'),
      ),
    ],
  );
}

class _Image extends StatefulWidget {
  const _Image(this.bytes, this.label);
  final Uint8List bytes;
  final String label;
  @override
  State<_Image> createState() => _ImageState();
}

class _ImageState extends State<_Image> {
  @override
  void didUpdateWidget(covariant _Image oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.bytes != widget.bytes) {
      unawaited(MemoryImage(oldWidget.bytes).evict());
    }
  }

  @override
  void dispose() {
    unawaited(MemoryImage(widget.bytes).evict());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Image.memory(
    widget.bytes,
    fit: BoxFit.contain,
    semanticLabel: widget.label,
    errorBuilder: (_, _, _) =>
        const Center(child: Text('Imagen no disponible')),
  );
}
