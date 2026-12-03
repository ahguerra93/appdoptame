import 'package:flutter/material.dart';

class AppWordmark extends StatelessWidget {
  const AppWordmark({super.key, this.fontSize = 28});

  final double fontSize;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return RichText(
      textScaler: MediaQuery.textScalerOf(context),
      text: TextSpan(
        style: Theme.of(context).textTheme.headlineLarge
            ?.copyWith(fontSize: fontSize, fontWeight: FontWeight.w800),
        children: [
          TextSpan(
            text: 'App',
            style: TextStyle(color: scheme.onSurface),
          ),
          TextSpan(
            text: 'dóptame',
            style: TextStyle(color: scheme.primary),
          ),
        ],
      ),
    );
  }
}
