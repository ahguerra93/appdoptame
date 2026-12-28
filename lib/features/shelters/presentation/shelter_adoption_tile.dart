import 'package:flutter/material.dart';

import '../../../common/app_dimens.dart';
import '../../../common/widgets/signed_pet_photo.dart';
import '../../pets/presentation/preview_card.dart';

class ShelterAdoptionTile extends StatelessWidget {
  const ShelterAdoptionTile({
    required this.petName,
    this.accountId,
    this.coverPhotoUrl,
    this.coverPhotoExpiresAt,
    required this.applicantName,
    required this.onTap,
    required this.status,
    super.key,
  });

  final String petName;
  final String? accountId;
  final Uri? coverPhotoUrl;
  final DateTime? coverPhotoExpiresAt;
  final String applicantName;
  final VoidCallback onTap;
  final String status;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final applicant = 'Solicitante: $applicantName';

    return Padding(
      padding: const EdgeInsets.only(bottom: AppDimens.space16),
      child: PreviewCardSurface(
        child: Semantics(
          button: true,
          label: 'Ver solicitud de $petName',
          value: '$applicant, $status',
          excludeSemantics: true,
          onTap: onTap,
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(
              horizontal: AppDimens.space8,
              vertical: AppDimens.space4,
            ),
            horizontalTitleGap: AppDimens.space8,
            minVerticalPadding: AppDimens.space4,
            titleTextStyle: theme.textTheme.headlineMedium,
            subtitleTextStyle: theme.textTheme.bodyLarge?.copyWith(
              fontSize: 16,
              color: theme.colorScheme.onSurfaceVariant,
            ),
            title: Text(petName),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [Text(applicant), Text('Estado: $status')],
            ),
            leading: ClipOval(
              child: SizedBox.square(
                dimension: 52,
                child: SignedPetPhoto(
                  accountId: accountId ?? '',
                  url: coverPhotoUrl,
                  expiresAt: coverPhotoExpiresAt,
                  semanticLabel: petName,
                ),
              ),
            ),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: onTap,
          ),
        ),
      ),
    );
  }
}
