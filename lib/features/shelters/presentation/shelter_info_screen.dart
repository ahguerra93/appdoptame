import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../common/app_dimens.dart';
import '../../../common/domain/bolivian_department.dart';
import '../../../common/widgets/account_signed_image.dart';
import '../../../common/widgets/shelter_name.dart';
import '../../../di/di.dart';
import '../../auth/presentation/cubit/session_cubit.dart';
import 'cubit/shelter_info_cubit.dart';
import 'shelter_photo_strip.dart';

class ShelterInfoScreen extends StatelessWidget {
  const ShelterInfoScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final accountId = context.select(
      (SessionCubit cubit) => switch (cubit.state) {
        SessionSignedIn(:final account, signingOut: false) => account.id,
        _ => null,
      },
    );
    if (accountId == null) return const SizedBox.shrink();
    return BlocProvider(
      key: ValueKey(accountId),
      create: (_) => getIt<ShelterInfoCubit>(param1: accountId)..load(),
      child: _ShelterInfoPage(accountId: accountId),
    );
  }
}

class _ShelterInfoPage extends StatelessWidget {
  const _ShelterInfoPage({required this.accountId});
  final String accountId;

  String _department(BolivianDepartment? value) => switch (value) {
    BolivianDepartment.beni => 'Beni',
    BolivianDepartment.chuquisaca => 'Chuquisaca',
    BolivianDepartment.cochabamba => 'Cochabamba',
    BolivianDepartment.laPaz => 'La Paz',
    BolivianDepartment.oruro => 'Oruro',
    BolivianDepartment.pando => 'Pando',
    BolivianDepartment.potosi => 'Potosí',
    BolivianDepartment.santaCruz => 'Santa Cruz',
    BolivianDepartment.tarija => 'Tarija',
    null => 'Sin departamento',
  };

  Widget _field(BuildContext context, String label, String value) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(label, style: Theme.of(context).textTheme.labelLarge),
      Text(value),
    ],
  );

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Información del refugio')),
    body: BlocBuilder<ShelterInfoCubit, ShelterInfoState>(
      builder: (context, state) => switch (state) {
        ShelterInfoLoading() => const Center(
          child: CircularProgressIndicator(
            semanticsLabel: 'Cargando información del refugio',
          ),
        ),
        ShelterInfoFailed() => Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('No pudimos cargar la información del refugio.'),
              OutlinedButton(
                onPressed: context.read<ShelterInfoCubit>().load,
                child: const Text('Reintentar'),
              ),
            ],
          ),
        ),
        ShelterInfoMissing() => const Center(
          child: Text('No encontramos un refugio con el registro completo.'),
        ),
        ShelterInfoLoaded(:final info) => ListView(
          padding: const EdgeInsets.all(AppDimens.space16),
          children: [
            Text(
              'Nombre del refugio',
              style: Theme.of(context).textTheme.labelLarge,
            ),
            ShelterName(
              info.registration.details.name,
              verified: info.registration.identityVerified,
            ),
            const SizedBox(height: AppDimens.space16),
            _field(context, 'Número celular', info.registration.details.phone),
            const SizedBox(height: AppDimens.space16),
            _field(
              context,
              'Correo de contacto',
              info.registration.details.contactEmail?.isNotEmpty == true
                  ? info.registration.details.contactEmail!
                  : 'Sin correo',
            ),
            const SizedBox(height: AppDimens.space16),
            _field(context, 'Dirección', info.registration.details.address),
            const SizedBox(height: AppDimens.space16),
            _field(
              context,
              'Departamento',
              _department(info.registration.details.department),
            ),
            const SizedBox(height: AppDimens.space16),
            _field(context, 'Ciudad', info.registration.details.city),
            const SizedBox(height: AppDimens.space16),
            Text('Fotos', style: Theme.of(context).textTheme.labelLarge),
            const SizedBox(height: AppDimens.space8),
            if (info.photos.isEmpty)
              const Text('Sin fotos')
            else
              ShelterPhotoStrip(
                photos: [
                  for (final photo in info.photos)
                    (
                      key: photo.objectKey,
                      image: photo.previewUrl == null
                          ? null
                          : AccountSignedImage(
                              photo.previewUrl!,
                              accountId: accountId,
                            ),
                      onRemove: null,
                    ),
                ],
              ),
          ],
        ),
      },
    ),
  );
}
