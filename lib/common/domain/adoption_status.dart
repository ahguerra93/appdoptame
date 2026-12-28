enum AdoptionStatus {
  awaitingVerification,
  pending,
  inProgress,
  completed,
  rejected,
  cancelled,
  closedUnavailable;

  bool get isActive => switch (this) {
    awaitingVerification || pending || inProgress => true,
    _ => false,
  };
}
