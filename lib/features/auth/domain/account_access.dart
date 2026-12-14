import 'package:freezed_annotation/freezed_annotation.dart';

part 'account_access.freezed.dart';

enum AccountPermission { manageShelters, admin }

@freezed
abstract class AccountAccess with _$AccountAccess {
  const AccountAccess._();

  const factory AccountAccess({required Set<AccountPermission> permissions}) =
      _AccountAccess;

  bool allows(AccountPermission permission) => permissions.contains(permission);
}
