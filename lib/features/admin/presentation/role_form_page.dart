import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sga_bojanini/core/access/role.dart';
import 'package:sga_bojanini/core/access/role_repository.dart';
import 'package:sga_bojanini/core/utils/field_validators.dart';
import 'package:sga_bojanini/core/widgets/app_snackbar.dart';
import 'package:sga_bojanini/core/widgets/form_page.dart';
import 'package:sga_bojanini/features/admin/application/admin_providers.dart';
import 'package:sga_bojanini/features/admin/data/role_admin_repository.dart';
import 'package:sga_bojanini/features/admin/presentation/admin_paths.dart';
import 'package:sga_bojanini/features/admin/presentation/permission_picker.dart';
import 'package:sga_bojanini/l10n/app_localizations.dart';

/// Crear (sin [roleId]) o editar un rol y sus permisos.
class RoleFormPage extends ConsumerWidget {
  const RoleFormPage({super.key, this.roleId});

  final int? roleId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final id = roleId;
    final groups = ref.watch(permissionGroupsProvider);
    final role = id == null
        ? null
        : ref
              .watch(rolesProvider)
              .whenData((all) => all.where((r) => r.id == id).firstOrNull);
    return FormPage(
      title: id == null ? l10n.roleNew : l10n.roleEditTitle,
      sources: [groups, ?role],
      onRetry: () => ref
        ..invalidate(permissionGroupsProvider)
        ..invalidate(rolesProvider),
      builder: (_) => _RoleForm(role: role?.value, groups: groups.requireValue),
    );
  }
}

class _RoleForm extends ConsumerStatefulWidget {
  const _RoleForm({required this.groups, this.role});

  final Role? role;
  final PermissionGroups groups;

  @override
  ConsumerState<_RoleForm> createState() => _RoleFormState();
}

class _RoleFormState extends ConsumerState<_RoleForm> {
  late final _name = TextEditingController(text: widget.role?.name);
  late Set<int> _selected = {
    for (final group in widget.groups.values)
      for (final permission in group)
        if (widget.role?.permissions.contains(permission.name) ?? false)
          permission.id,
  };

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context);
    final id = widget.role?.id;
    final saved = await ref
        .read(adminActionsProvider.notifier)
        .roles(
          (repository) => repository.save(
            id: id,
            name: _name.text.trim(),
            permissionIds: _selected.toList()..sort(),
          ),
        );
    if (!saved || !mounted) return;
    AppSnackbar.show(context, id == null ? l10n.roleCreated : l10n.roleUpdated);
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final submission = ref.watch(adminActionsProvider);
    final locked = widget.role?.name == superAdminRole;
    return WriteForm(
      submission: submission,
      submitLabel: widget.role == null ? l10n.roleCreate : l10n.actionSave,
      timeoutWarning: l10n.writeMaybeSaved,
      onSubmit: _save,
      children: [
        TextFormField(
          controller: _name,
          readOnly: locked,
          maxLength: 100,
          autocorrect: false,
          decoration: InputDecoration(
            labelText: l10n.roleName,
            helperText: locked ? l10n.roleNameLocked : null,
            helperMaxLines: 3,
            errorText: submission.fieldError('name'),
          ),
          validator: requiredText(l10n),
        ),
        PermissionPicker(
          groups: widget.groups,
          selected: _selected,
          onChanged: (value) => setState(() => _selected = value),
        ),
      ],
    );
  }
}
