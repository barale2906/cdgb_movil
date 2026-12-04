import 'package:freezed_annotation/freezed_annotation.dart';

part 'role.freezed.dart';
part 'role.g.dart';

/// Rol del sistema (`RoleResource`).
@freezed
abstract class Role with _$Role {
  const factory Role({
    required int id,
    required String name,
    @Default([]) List<String> permissions,
    @Default(0) int usersCount,
  }) = _Role;

  factory Role.fromJson(Map<String, dynamic> json) => _$RoleFromJson(json);
}
