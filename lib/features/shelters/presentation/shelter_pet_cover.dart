import 'package:flutter/material.dart';

import '../../../common/widgets/signed_pet_photo.dart';
import '../domain/shelter_inventory.dart';

class ShelterPetCover extends StatelessWidget {
  const ShelterPetCover({
    super.key,
    required this.accountId,
    required this.photo,
    this.semanticLabel,
  });

  final String accountId;
  final ShelterPetCoverPhoto? photo;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) => SignedPetPhoto(
    accountId: accountId,
    url: photo?.url,
    expiresAt: photo?.expiresAt,
    semanticLabel: semanticLabel,
  );
}
