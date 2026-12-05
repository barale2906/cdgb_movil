import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sga_bojanini/core/auth/permission_service.dart';
import 'package:sga_bojanini/core/sites/site_paths.dart';
import 'package:sga_bojanini/core/sites/site_providers.dart';
import 'package:sga_bojanini/l10n/app_localizations.dart';

/// Campo donde se elige una sede, con acceso a su gestión para quien pueda
/// crearlas, editarlas o eliminarlas.
class WithManageSites extends ConsumerWidget {
  const WithManageSites({
    required this.child,
    required this.onManaged,
    super.key,
  });

  final Widget child;

  /// Al volver de la gestión: id de la sede creada allí, si hubo alguna.
  final ValueChanged<int?> onManaged;

  Future<void> _open(BuildContext context, WidgetRef ref) async {
    ref.read(createdSiteProvider.notifier).clear();
    await context.push<void>(SitePaths.list);
    if (context.mounted) onManaged(ref.read(createdSiteProvider));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final canManage = ref.watch(
      permissionServiceProvider.select((p) => p.canAny(manageSitePermissions)),
    );
    if (!canManage) return child;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: child),
        IconButton(
          tooltip: AppLocalizations.of(context).sitesManage,
          icon: const Icon(Icons.edit_location_alt_outlined),
          onPressed: () => unawaited(_open(context, ref)),
        ),
      ],
    );
  }
}
