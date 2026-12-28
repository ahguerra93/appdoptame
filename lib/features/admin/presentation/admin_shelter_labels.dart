import '../domain/admin_shelter_request.dart';

extension AdminShelterStatusLabel on AdminShelterStatus {
  String get label => switch (this) {
    AdminShelterStatus.pending => 'Pendiente',
    AdminShelterStatus.approved => 'Aprobada',
    AdminShelterStatus.rejected => 'Rechazada',
  };
}

extension RepresentativeVerificationStatusLabel
    on RepresentativeVerificationStatus {
  String get label => switch (this) {
    RepresentativeVerificationStatus.pending => 'Pendiente',
    RepresentativeVerificationStatus.approved => 'Aprobada',
    RepresentativeVerificationStatus.rejected => 'Rechazada',
  };
}
