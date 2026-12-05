import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sga_bojanini/core/auth/session_controller.dart';

/// En los teléfonos compartidos ningún aviso pasa de un usuario a otro: al
/// cerrar o empezar una sesión se descartan los que sigan en pantalla (los de
/// error no se cierran solos).
class SessionNoticeCleaner extends ConsumerWidget {
  const SessionNoticeCleaner({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen(
      currentUserProvider.select((user) => user?.id),
      (_, _) => ScaffoldMessenger.of(context).clearSnackBars(),
    );
    return child;
  }
}
