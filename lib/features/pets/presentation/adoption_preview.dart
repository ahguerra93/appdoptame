import 'package:flutter/material.dart';

void showAdoptionPreview(BuildContext context) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      const SnackBar(
        content: Text('El proceso de adopción estará disponible pronto.'),
      ),
    );
}
