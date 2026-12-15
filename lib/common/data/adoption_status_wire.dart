import '../domain/adoption_status.dart';

extension AdoptionStatusWire on AdoptionStatus {
  String get wireName => switch (this) {
    AdoptionStatus.awaitingVerification => 'awaiting_verification',
    AdoptionStatus.pending => 'pending',
    AdoptionStatus.inProgress => 'in_progress',
    AdoptionStatus.completed => 'completed',
    AdoptionStatus.rejected => 'rejected',
    AdoptionStatus.cancelled => 'cancelled',
    AdoptionStatus.closedUnavailable => 'closed_unavailable',
  };

  static AdoptionStatus parse(String name) => AdoptionStatus.values.firstWhere(
    (status) => status.wireName == name,
    orElse: () => throw const FormatException('Unknown adoption status'),
  );
}
