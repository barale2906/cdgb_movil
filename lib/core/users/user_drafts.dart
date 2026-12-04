import 'package:flutter/foundation.dart';

/// Datos de un usuario. El `PUT` los reemplaza todos; sin [password] conserva
/// la actual y sin [roleIds] conserva sus roles.
@immutable
class UserDraft {
  const UserDraft({
    required this.name,
    required this.email,
    required this.isActive,
    this.phone,
    this.password,
    this.roleIds,
  });

  final String name;
  final String email;

  /// Siempre se envía: sin él el servidor reactiva al usuario.
  final bool isActive;
  final String? phone;
  final String? password;
  final List<int>? roleIds;

  Map<String, Object?> toJson() => {
    'name': name,
    'email': email,
    'phone': phone,
    'is_active': isActive,
    'password': ?password,
    'role_ids': ?roleIds,
  };
}
