import 'package:flutter/material.dart';

import '../../app_colors.dart';
import '../../app_text_styles.dart';

class PetFormPage extends StatelessWidget {
  const PetFormPage({super.key, required this.child, required this.onBack});

  final Widget child;
  final VoidCallback? onBack;

  static Color actionColor(BuildContext context) {
    final theme = Theme.of(context);
    return theme.brightness == Brightness.dark
        ? theme.colorScheme.primary
        : AppColors.favoritesBlue;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark
          ? theme.scaffoldBackgroundColor
          : AppColors.favoritesBackground,
      body: Stack(
        fit: StackFit.expand,
        children: [
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: 140,
            child: CustomPaint(
              painter: _HeaderAccent(
                isDark ? const Color(0xFF352C40) : const Color(0xFFFBE5E7),
              ),
            ),
          ),
          SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: Padding(
                    padding: const EdgeInsetsDirectional.fromSTEB(12, 8, 0, 8),
                    child: SizedBox.square(
                      dimension: 48,
                      child: onBack == null
                          ? null
                          : IconButton.filled(
                              tooltip: 'Volver',
                              style: IconButton.styleFrom(
                                backgroundColor: scheme.surface,
                                foregroundColor: scheme.onSurface,
                                elevation: 4,
                                shadowColor: Colors.black26,
                              ),
                              icon: const Icon(Icons.arrow_back_rounded),
                              onPressed: onBack,
                            ),
                    ),
                  ),
                ),
                Expanded(
                  child: Align(
                    alignment: Alignment.topCenter,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 620),
                      child: child,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class PetFormTitle extends StatelessWidget {
  const PetFormTitle(this.title, {super.key});

  final String title;

  @override
  Widget build(BuildContext context) => Semantics(
    header: true,
    child: Text(
      title,
      style: AppTextStyles.greeting.copyWith(
        fontSize: 36,
        height: 1.12,
        color: Theme.of(context).colorScheme.onSurface,
      ),
    ),
  );
}

class _HeaderAccent extends CustomPainter {
  const _HeaderAccent(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width, size.height);
    final shape = Path()
      ..moveTo(0.04, 0)
      ..lineTo(0.97, 0)
      ..cubicTo(1.04, 0.32, 0.98, 0.64, 0.83, 0.56)
      ..cubicTo(0.69, 0.48, 0.69, 0.49, 0.67, 0.78)
      ..cubicTo(0.65, 1.05, 0.51, 0.96, 0.45, 0.54)
      ..cubicTo(0.37, 0, 0.35, 0.18, 0.28, 0.44)
      ..cubicTo(0.18, 0.81, -0.03, 0.66, 0.04, 0)
      ..close();
    canvas.drawPath(shape, Paint()..color = color);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_HeaderAccent oldDelegate) => color != oldDelegate.color;
}
