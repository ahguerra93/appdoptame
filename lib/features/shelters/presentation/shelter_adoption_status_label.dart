import '../domain/shelter_adoption.dart';

extension ShelterAdoptionStatusLabel on ShelterAdoptionStatus {
  String get label => switch (this) {
    ShelterAdoptionStatus.awaitingVerification => 'En verificación',
    ShelterAdoptionStatus.pending => 'Pendiente',
    ShelterAdoptionStatus.inProgress => 'En proceso',
    ShelterAdoptionStatus.completed => 'Finalizada',
    ShelterAdoptionStatus.rejected => 'Rechazada',
    ShelterAdoptionStatus.cancelled => 'Cancelada',
    ShelterAdoptionStatus.closedUnavailable => 'No disponible',
  };
}
