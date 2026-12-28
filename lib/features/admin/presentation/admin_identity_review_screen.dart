import 'dart:async';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../common/app_dimens.dart';
import '../../../common/rejection_dialog.dart';
import '../../../di/di.dart';
import '../../auth/domain/account_access.dart';
import '../../auth/presentation/cubit/session_cubit.dart';
import '../admin_image_diagnostics.dart';
import '../domain/admin_identity_review.dart';
import 'cubit/admin_identity_review_cubit.dart';

class AdminIdentityReviewScreen extends StatelessWidget {
  const AdminIdentityReviewScreen({required this.requestId, super.key});

  final String requestId;

  static String? _adminAccount(SessionState state) => switch (state) {
    SessionSignedIn(:final account, :final access, signingOut: false)
        when access?.allows(AccountPermission.admin) == true =>
      account.id,
    _ => null,
  };

  @override
  Widget build(BuildContext context) {
    final accountId = context.select(
      (SessionCubit cubit) => _adminAccount(cubit.state),
    );
    if (accountId == null) return const SizedBox.shrink();
    return BlocProvider(
      key: ValueKey((accountId, requestId)),
      create: (_) => getIt<AdminIdentityReviewCubit>(param1: requestId)..load(),
      child: const _IdentityReviewPage(),
    );
  }
}

class _IdentityReviewPage extends StatefulWidget {
  const _IdentityReviewPage();

  @override
  State<_IdentityReviewPage> createState() => _IdentityReviewPageState();
}

class _IdentityReviewPageState extends State<_IdentityReviewPage> {
  bool _openingDocument = false;

  Future<void> _showDocument(String label, Uint8List image) async {
    if (_openingDocument) return;
    final session = context.read<SessionCubit>();
    final accountId = AdminIdentityReviewScreen._adminAccount(session.state);
    if (accountId == null) return;

    _openingDocument = true;
    try {
      final aspectRatio = await _imageAspectRatio(image);
      if (!mounted ||
          ModalRoute.of(context)?.isCurrent != true ||
          AdminIdentityReviewScreen._adminAccount(session.state) != accountId) {
        return;
      }
      await showDialog<void>(
        context: context,
        useRootNavigator: false,
        builder: (context) => BlocListener<SessionCubit, SessionState>(
          bloc: session,
          listenWhen: (_, state) =>
              AdminIdentityReviewScreen._adminAccount(state) != accountId,
          listener: (context, _) {
            final route = ModalRoute.of(context);
            if (route != null && route.isActive) {
              Navigator.of(context).removeRoute(route);
            }
          },
          child: _DocumentDialog(
            label: label,
            image: image,
            aspectRatio: aspectRatio,
          ),
        ),
      );
    } on Exception catch (error) {
      logAdminImageEvent('identity image preview failed', error: error);
    } finally {
      _openingDocument = false;
    }
  }

  Future<double> _imageAspectRatio(Uint8List image) async {
    final buffer = await ui.ImmutableBuffer.fromUint8List(image);
    try {
      final descriptor = await ui.ImageDescriptor.encoded(buffer);
      try {
        return descriptor.width / descriptor.height;
      } finally {
        descriptor.dispose();
      }
    } finally {
      buffer.dispose();
    }
  }

  void _onStateChanged(BuildContext context, AdminIdentityReviewState state) {
    if (state is! AdminIdentityReviewApproved) return;
    _showResult('Identidad aprobada.');
  }

  void _showResult(String message) {
    final messenger = ScaffoldMessenger.of(context);
    context.pop();
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _rejectIdentity(AdminIdentityReviewCubit cubit) async {
    var rejected = false;
    await showRejectionDialog(
      context,
      title: 'Rechazar identidad',
      showIdentityRelated: false,
      submit: (reason, _) async => rejected = await cubit.reject(reason),
    );
    if (mounted && rejected) _showResult('Identidad rechazada.');
  }

  Widget _review(
    AdminIdentityReviewLoaded state,
    AdminIdentityReviewCubit cubit,
  ) {
    final saving = state.approval == AdminIdentityApproval.saving;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppDimens.space16,
      children: [
        for (final type in RepresentativeIdentityDocument.values)
          _DocumentPreview(
            label: type.label,
            image: state.review.images[type],
            onOpen: saving ? null : (image) => _showDocument(type.label, image),
          ),
        if (!state.hasBothImages) ...[
          const Text(
            'Se necesitan las dos imágenes para aprobar la identidad.',
          ),
          OutlinedButton(
            onPressed: cubit.load,
            child: const Text('Reintentar imágenes'),
          ),
        ],
        if (state.approval == AdminIdentityApproval.failed)
          const Text('No pudimos guardar la decisión. Inténtalo de nuevo.'),
        if (state.approval == AdminIdentityApproval.conflict)
          const Text(
            'La verificación cambió. Revisa las imágenes antes de continuar.',
          ),
        if (saving)
          const LinearProgressIndicator(semanticsLabel: 'Aprobando identidad'),
        FilledButton(
          onPressed: state.hasBothImages && !saving ? cubit.approve : null,
          child: const Text('Aprobar identidad'),
        ),
        OutlinedButton(
          onPressed: saving ? null : () => _rejectIdentity(cubit),
          child: const Text('Rechazar identidad'),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) =>
      BlocConsumer<AdminIdentityReviewCubit, AdminIdentityReviewState>(
        listener: _onStateChanged,
        builder: (context, state) {
          final cubit = context.read<AdminIdentityReviewCubit>();
          return PopScope(
            canPop:
                state is! AdminIdentityReviewLoaded ||
                state.approval != AdminIdentityApproval.saving,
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
                        child: switch (state) {
                          AdminIdentityReviewLoading() ||
                          AdminIdentityReviewApproved() => const Center(
                            child: CircularProgressIndicator(
                              semanticsLabel: 'Cargando verificación',
                            ),
                          ),
                          AdminIdentityReviewUnavailable() => const Text(
                            'Esta verificación ya no está disponible para revisión.',
                          ),
                          AdminIdentityReviewFailed() => Column(
                            spacing: AppDimens.space8,
                            children: [
                              const Text('No pudimos cargar la verificación.'),
                              OutlinedButton(
                                onPressed: cubit.load,
                                child: const Text('Reintentar'),
                              ),
                            ],
                          ),
                          AdminIdentityReviewLoaded() => _review(state, cubit),
                        },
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

extension on RepresentativeIdentityDocument {
  String get label => switch (this) {
    RepresentativeIdentityDocument.photoWithId => 'Foto con ID',
    RepresentativeIdentityDocument.officialId => 'Identificación oficial',
  };
}

class _DocumentPreview extends StatelessWidget {
  const _DocumentPreview({
    required this.label,
    required this.image,
    required this.onOpen,
  });

  final String label;
  final Uint8List? image;
  final ValueChanged<Uint8List>? onOpen;

  @override
  Widget build(BuildContext context) {
    final bytes = image;
    final open = onOpen;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: bytes == null || open == null ? null : () => open(bytes),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ListTile(title: Text(label)),
            if (bytes == null)
              const Padding(
                padding: EdgeInsets.fromLTRB(
                  AppDimens.space16,
                  0,
                  AppDimens.space16,
                  AppDimens.space16,
                ),
                child: Text('Imagen no disponible'),
              )
            else
              SizedBox(
                height: 145,
                child: _DocumentImage(image: bytes, label: label),
              ),
          ],
        ),
      ),
    );
  }
}

class _DocumentDialog extends StatelessWidget {
  const _DocumentDialog({
    required this.label,
    required this.image,
    required this.aspectRatio,
  });

  final String label;
  final Uint8List image;
  final double aspectRatio;

  @override
  Widget build(BuildContext context) => Dialog(
    insetPadding: const EdgeInsets.all(AppDimens.space16),
    constraints: const BoxConstraints(),
    clipBehavior: Clip.antiAlias,
    child: AspectRatio(
      aspectRatio: aspectRatio,
      child: Stack(
        fit: StackFit.expand,
        children: [
          InteractiveViewer(
            maxScale: 5,
            child: _DocumentImage(image: image, label: label),
          ),
          PositionedDirectional(
            top: AppDimens.space8,
            end: AppDimens.space8,
            child: CloseButton(
              style: IconButton.styleFrom(
                backgroundColor: Theme.of(context).colorScheme.surface,
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

class _DocumentImage extends StatefulWidget {
  const _DocumentImage({required this.image, required this.label});

  final Uint8List image;
  final String label;

  @override
  State<_DocumentImage> createState() => _DocumentImageState();
}

class _DocumentImageState extends State<_DocumentImage> {
  @override
  void didUpdateWidget(covariant _DocumentImage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.image != widget.image) {
      unawaited(MemoryImage(oldWidget.image).evict());
    }
  }

  @override
  void dispose() {
    unawaited(MemoryImage(widget.image).evict());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Image.memory(
    widget.image,
    fit: BoxFit.contain,
    semanticLabel: widget.label,
    errorBuilder: (_, error, _) {
      logAdminImageEvent('identity image render failed', error: error);
      return const Center(child: Text('Imagen no disponible'));
    },
  );
}
