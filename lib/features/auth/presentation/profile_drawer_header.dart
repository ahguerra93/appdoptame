import 'package:flutter/material.dart';

import '../../../common/app_dimens.dart';
import '../../../common/widgets/shelter_name.dart';
import '../../../di/di.dart';
import '../../pets/domain/personal_profile_use_cases.dart';
import '../../shelters/domain/shelter_info.dart';

class ProfileDrawerHeader extends StatefulWidget {
  const ProfileDrawerHeader({
    super.key,
    required this.accountId,
    this.showShelter = false,
  });
  final String accountId;
  final bool showShelter;

  @override
  State<ProfileDrawerHeader> createState() => _ProfileDrawerHeaderState();
}

class _ProfileDrawerHeaderState extends State<ProfileDrawerHeader> {
  late final Future<String?> _name = _loadName();
  late final Future<ShelterInfo?>? _shelter = widget.showShelter
      ? _loadShelter()
      : null;

  Future<String?> _loadName() async {
    try {
      final profile = await getIt<LoadPersonalProfile>()(widget.accountId);
      final parts =
          [profile.firstName, profile.firstSurname, profile.secondSurname]
              .whereType<String>()
              .map((part) => part.trim())
              .where((part) => part.isNotEmpty);
      final name = parts.join(' ');
      return name.isEmpty ? null : name;
    } on Exception {
      return null;
    }
  }

  Future<ShelterInfo?> _loadShelter() async {
    try {
      return await getIt<LoadShelterInfo>()(widget.accountId);
    } on Exception {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      FutureBuilder<String?>(
        future: _name,
        builder: (context, snapshot) => Text(
          snapshot.data ?? 'Perfil',
          style: Theme.of(context).textTheme.headlineSmall,
        ),
      ),
      if (_shelter case final shelter?)
        FutureBuilder<ShelterInfo?>(
          future: shelter,
          builder: (context, snapshot) {
            final registration = snapshot.data?.registration;
            final name = registration?.details.name.trim();
            if (name == null || name.isEmpty) return const SizedBox.shrink();
            return Padding(
              padding: const EdgeInsets.only(top: AppDimens.space4),
              child: ShelterName(
                name,
                verified: registration?.identityVerified == true,
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            );
          },
        ),
    ],
  );
}
