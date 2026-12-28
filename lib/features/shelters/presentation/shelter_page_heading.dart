import 'package:flutter/material.dart';

import '../../../common/app_dimens.dart';

class ShelterPageHeading extends StatelessWidget {
  const ShelterPageHeading({
    required this.title,
    required this.style,
    required this.actions,
    super.key,
  });

  final String title;
  final TextStyle style;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final heading = Semantics(header: true, child: Text(title, style: style));

    return LayoutBuilder(
      builder: (context, constraints) {
        final scaledSize = MediaQuery.textScalerOf(context)
            .scale(style.fontSize!);
        if (constraints.maxWidth < 320 && scaledSize > 40) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                spacing: AppDimens.space8,
                children: actions,
              ),
              heading,
            ],
          );
        }

        return Row(
          spacing: AppDimens.space8,
          children: [
            Expanded(child: heading),
            ...actions,
          ],
        );
      },
    );
  }
}
