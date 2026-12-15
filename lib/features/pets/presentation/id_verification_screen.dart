import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../app_colors.dart';
import '../../../app_text_styles.dart';
import '../../../common/app_dimens.dart';
import '../../../common/widgets/app_wordmark.dart';

class IdVerificationScreen extends StatelessWidget {
  const IdVerificationScreen({super.key, required String this.petId})
    : _onShelterContinue = null;

  const IdVerificationScreen.shelter({
    super.key,
    required VoidCallback onContinue,
  }) : petId = null,
       _onShelterContinue = onContinue;

  final VoidCallback? _onShelterContinue;
  final String? petId;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final background = theme.brightness == Brightness.light
        ? AppColors.favoritesBackground
        : theme.scaffoldBackgroundColor;

    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        backgroundColor: background,
        scrolledUnderElevation: 0,
        centerTitle: true,
        toolbarHeight: 64,
        leadingWidth: 64,
        leading: Center(
          child: IconButton.filled(
            tooltip: 'Volver',
            style: IconButton.styleFrom(
              backgroundColor: scheme.surface,
              foregroundColor: scheme.onSurface,
            ),
            onPressed: () => context.pop(),
            icon: const BackButtonIcon(),
          ),
        ),
        title: const FittedBox(
          fit: BoxFit.scaleDown,
          child: AppWordmark(fontSize: 20),
        ),
        actions: [
          ExcludeSemantics(
            child: Container(
              width: 44,
              height: 44,
              margin: const EdgeInsetsDirectional.only(end: 10),
              decoration: BoxDecoration(
                color: scheme.surface,
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.notifications, color: scheme.onSurface),
            ),
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(
                AppDimens.space16,
                AppDimens.space32 + AppDimens.space16,
                AppDimens.space16,
                AppDimens.space32,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Semantics(
                    header: true,
                    child: Text(
                      'Sube tus documentos',
                      style: AppTextStyles.greeting.copyWith(
                        color: scheme.onSurface,
                        fontSize: 34,
                      ),
                    ),
                  ),
                  const SizedBox(height: AppDimens.space16),
                  Text(
                    _onShelterContinue == null
                        ? 'Sube o escanea tu identificación oficial y tu '
                              'comprobante de domicilio (no mayor a 3 meses).'
                        : 'Estos son los documentos que necesitarás para '
                              'verificar tu identidad como representante del refugio.',
                    style: theme.textTheme.titleMedium,
                  ),
                  const SizedBox(height: AppDimens.space32 + AppDimens.space8),
                  const Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: AppDimens.space24,
                    children: [
                      _DocumentSection(
                        icon: Icons.image_outlined,
                        label: 'Foto con ID',
                      ),
                      _DocumentSection(
                        icon: Icons.person_outline,
                        label: 'Identificación oficial',
                      ),
                      _DocumentSection(
                        icon: Icons.article_outlined,
                        label: 'Comprobante de domicilio',
                      ),
                    ],
                  ),
                  const SizedBox(height: AppDimens.space32 + AppDimens.space24),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppDimens.space16,
                    ),
                    child: FilledButton(
                      onPressed: _onShelterContinue,
                      child: const Text(
                        'Continuar',
                        textAlign: TextAlign.center,
                      ),
                    ),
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

class _DocumentSection extends StatelessWidget {
  const _DocumentSection({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final labelColor = theme.brightness == Brightness.light
        ? AppColors.favoritesBlue
        : scheme.primary;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppDimens.space8,
      children: [
        Row(
          spacing: AppDimens.space8,
          children: [
            Icon(icon, size: 20, color: scheme.onSurface),
            Expanded(child: Text(label, style: theme.textTheme.titleMedium)),
          ],
        ),
        DecoratedBox(
          decoration: BoxDecoration(
            color: scheme.surface,
            borderRadius: BorderRadius.circular(AppDimens.radius12),
          ),
          child: CustomPaint(
            foregroundPainter: _DashedBorder(color: scheme.primary),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppDimens.space16,
                vertical: AppDimens.space8,
              ),
              child: Column(
                spacing: AppDimens.space4,
                children: [
                  Icon(Icons.file_upload_outlined, color: scheme.primary),
                  Text(
                    'Subir archivo',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: labelColor,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _DashedBorder extends CustomPainter {
  const _DashedBorder({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    const strokeWidth = 2.0;
    final path = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          (Offset.zero & size).deflate(strokeWidth / 2),
          const Radius.circular(AppDimens.radius12 - strokeWidth / 2),
        ),
      );
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;
    final outline = path.computeMetrics().single;
    final dashCount = (outline.length / 10).round().clamp(1, 999);
    final step = outline.length / dashCount;
    for (var index = 0; index < dashCount; index++) {
      final start = index * step;
      canvas.drawPath(
        outline.extractPath(start + step * 0.2, start + step * 0.8),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _DashedBorder oldDelegate) =>
      color != oldDelegate.color;
}
