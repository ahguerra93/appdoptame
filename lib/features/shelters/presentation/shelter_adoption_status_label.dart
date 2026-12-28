import '../../../common/domain/adoption_status.dart';

extension ShelterAdoptionStatusLabel on AdoptionStatus {
  String get label => switch (this) {
    AdoptionStatus.awaitingVerification => 'En verificación',
    AdoptionStatus.pending => 'Pendiente',
    AdoptionStatus.inProgress => 'En proceso',
    AdoptionStatus.completed => 'Finalizada',
    AdoptionStatus.rejected => 'Rechazada',
    AdoptionStatus.cancelled => 'Cancelada',
    AdoptionStatus.closedUnavailable => 'No disponible',
  };
}
