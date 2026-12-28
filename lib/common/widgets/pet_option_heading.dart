import 'package:flutter/material.dart';

class PetOptionHeading extends StatelessWidget {
  const PetOptionHeading(this.title, {super.key, this.isSubheading = false});

  final String title;
  final bool isSubheading;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      header: true,
      child: Text(
        title,
        style:
            (isSubheading
                    ? Theme.of(context).textTheme.titleMedium
                    : Theme.of(context).textTheme.titleLarge)
                ?.copyWith(fontWeight: FontWeight.w800),
      ),
    );
  }
}
