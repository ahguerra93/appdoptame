import 'package:freezed_annotation/freezed_annotation.dart';

part 'account_access.freezed.dart';

enum AccountPermission { manageShelters, admin }

@freezed
abstract class AccountAccess with _$AccountAccess {
  const AccountAccess._();

  const factory AccountAccess({
    required Set<AccountPermission> permissions,
    String? incompleteShelterId,
  }) = _AccountAccess;

  bool get hasShelterRegistration =>
      allows(AccountPermission.manageShelters) || incompleteShelterId != null;

  bool allows(AccountPermission permission) => permissions.contains(permission);
}
