import 'dart:typed_data';

import 'admin_shelter_request.dart';

enum RepresentativeIdentityDocument { photoWithId, officialId }

final class AdminIdentityReview {
  const AdminIdentityReview(this.verification, this.images);

  final RepresentativeVerification verification;
  final Map<RepresentativeIdentityDocument, Uint8List> images;
}
