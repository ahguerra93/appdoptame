import 'package:flutter/widgets.dart';

import '../../pets/presentation/preview_pets.dart';

enum ShelterAdoptionStatus { pending, rejected, inProgress, completed }

typedef ShelterAdoption = ({
  String id,
  PreviewPet dog,
  String applicant,
  String phone,
  String city,
  ShelterAdoptionStatus status,
});

const _previewAdoptions = <ShelterAdoption>[
  (
    id: 'yali-request',
    dog: yaliPreview,
    applicant: 'Lucía Méndez',
    phone: '+591 000 00001',
    city: 'La Paz',
    status: ShelterAdoptionStatus.pending,
  ),
  (
    id: 'croqueta-request',
    dog: croquetaPreview,
    applicant: 'Diego Ramos',
    phone: '+591 000 00002',
    city: 'El Alto',
    status: ShelterAdoptionStatus.pending,
  ),
  (
    id: 'luna-request',
    dog: lunaPreview,
    applicant: 'Ana Flores',
    phone: '+591 000 00003',
    city: 'Cochabamba',
    status: ShelterAdoptionStatus.pending,
  ),
  (
    id: 'coco-request',
    dog: cocoPreview,
    applicant: 'Martín Vargas',
    phone: '+591 000 00004',
    city: 'La Paz',
    status: ShelterAdoptionStatus.inProgress,
  ),
];

class ShelterAdoptionSession extends ChangeNotifier {
  final _adoptions = {
    for (final adoption in _previewAdoptions) adoption.id: adoption,
  };

  Iterable<PreviewPet> get dogs {
    final adoptedDogs = _adoptions.values
        .where((adoption) => adoption.status == ShelterAdoptionStatus.completed)
        .map((adoption) => adoption.dog)
        .toSet();
    return previewPets.where((dog) => !adoptedDogs.contains(dog));
  }

  Iterable<ShelterAdoption> get pending => _adoptions.values.where(
    (adoption) => adoption.status == ShelterAdoptionStatus.pending,
  );

  Iterable<ShelterAdoption> get inProgress => _adoptions.values.where(
    (adoption) => adoption.status == ShelterAdoptionStatus.inProgress,
  );

  ShelterAdoption? findAdoption(String id) => _adoptions[id];

  void approve(String id) => _transition(
    id,
    from: ShelterAdoptionStatus.pending,
    to: ShelterAdoptionStatus.inProgress,
  );

  void reject(String id) => _transition(
    id,
    from: ShelterAdoptionStatus.pending,
    to: ShelterAdoptionStatus.rejected,
  );

  void complete(String id) => _transition(
    id,
    from: ShelterAdoptionStatus.inProgress,
    to: ShelterAdoptionStatus.completed,
  );

  void _transition(
    String id, {
    required ShelterAdoptionStatus from,
    required ShelterAdoptionStatus to,
  }) {
    final adoption = _adoptions[id];
    if (adoption == null || adoption.status != from) return;

    _adoptions[id] = (
      id: id,
      dog: adoption.dog,
      applicant: adoption.applicant,
      phone: adoption.phone,
      city: adoption.city,
      status: to,
    );
    notifyListeners();
  }
}

class ShelterAdoptionScope extends InheritedNotifier<ShelterAdoptionSession> {
  const ShelterAdoptionScope({
    required ShelterAdoptionSession session,
    required super.child,
    super.key,
  }) : super(notifier: session);

  static ShelterAdoptionSession of(BuildContext context) => context
      .dependOnInheritedWidgetOfExactType<ShelterAdoptionScope>()!
      .notifier!;
}
