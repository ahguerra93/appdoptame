import 'package:flutter/material.dart';

import '../../../common/app_dimens.dart';

class FavoritesTabLoading extends StatelessWidget {
  const FavoritesTabLoading(this.label, {super.key});

  final String label;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: AppDimens.space24),
    child: Center(child: CircularProgressIndicator(semanticsLabel: label)),
  );
}

class FavoritesTabMessage extends StatelessWidget {
  const FavoritesTabMessage(this.message, {this.onRetry, super.key});

  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: AppDimens.space24),
    child: Column(
      spacing: AppDimens.space8,
      children: [
        Text(
          message,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodyLarge,
        ),
        if (onRetry != null)
          OutlinedButton(onPressed: onRetry, child: const Text('Reintentar')),
      ],
    ),
  );
}
