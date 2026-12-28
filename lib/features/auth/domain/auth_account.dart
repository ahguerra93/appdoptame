import 'package:freezed_annotation/freezed_annotation.dart';

part 'auth_account.freezed.dart';

@freezed
abstract class AuthAccount with _$AuthAccount {
  const factory AuthAccount({required String id, required String email}) =
      _AuthAccount;
}
