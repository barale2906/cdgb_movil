import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sga_bojanini/core/access/role.dart';
import 'package:sga_bojanini/core/auth/auth_user.dart';
import 'package:sga_bojanini/core/auth/session_controller.dart';
import 'package:sga_bojanini/core/users/user_drafts.dart';
import 'package:sga_bojanini/core/utils/field_validators.dart';
import 'package:sga_bojanini/core/widgets/app_snackbar.dart';
import 'package:sga_bojanini/core/widgets/form_page.dart';
import 'package:sga_bojanini/features/admin/application/admin_providers.dart';
import 'package:sga_bojanini/features/admin/presentation/admin_paths.dart';
import 'package:sga_bojanini/features/admin/presentation/password_field.dart';
import 'package:sga_bojanini/features/admin/presentation/role_checklist.dart';
import 'package:sga_bojanini/features/admin/presentation/warehouse_checklist.dart';
import 'package:sga_bojanini/l10n/app_localizations.dart';

/// Datos de un usuario. Sin [roles] (sin permiso para verlos) no se tocan;
/// sin [warehouses] no se ofrece asignarlos.
class UserForm extends ConsumerStatefulWidget {
  const UserForm({super.key, this.user, this.roles, this.warehouses});

  final AuthUser? user;
  final List<Role>? roles;

  /// Almacenes que se pueden asignar al crear.
  final List<NamedRef>? warehouses;

  @override
  ConsumerState<UserForm> createState() => _UserFormState();
}

class _UserFormState extends ConsumerState<UserForm> {
  late final _name = TextEditingController(text: widget.user?.name);
  late final _email = TextEditingController(text: widget.user?.email);
  late final _phone = TextEditingController(text: widget.user?.phone);
  final _password = TextEditingController();
  late bool _active = widget.user?.isActive ?? true;
  late Set<int> _roleIds = {...?widget.user?.roles.map((r) => r.id)};
  Set<int> _warehouseIds = {};

  bool get _hasFullAccess =>
      widget.roles?.any(
        (r) => r.name == superAdminRole && _roleIds.contains(r.id),
      ) ??
      false;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _phone.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final id = widget.user?.id;
    final draft = UserDraft(
      name: _name.text.trim(),
      email: _email.text.trim(),
      phone: blankToNull(_phone.text),
      password: _password.text.isEmpty ? null : _password.text,
      isActive: _active,
      roleIds: widget.roles == null ? null : _roleIds.toList(),
    );
    await (id == null ? _create(draft) : _update(id, draft));
  }

  Future<void> _create(UserDraft draft) async {
    final l10n = AppLocalizations.of(context);
    final selected = _warehouseIds.toList()..sort();
    final outcome = await ref
        .read(adminActionsProvider.notifier)
        .createUser(draft, warehouseIds: _hasFullAccess ? const [] : selected);
    if (outcome == null || !mounted) return;
    switch (outcome) {
      case UserCreation.created:
        AppSnackbar.show(context, l10n.userCreated);
      case UserCreation.createdWithWarehouses:
        AppSnackbar.show(context, l10n.userCreatedWithWarehouses);
      case UserCreation.warehousesNotConfirmed:
        AppSnackbar.show(
          context,
          l10n.userCreatedWarehousesPending,
          kind: AppSnackbarKind.error,
          closeLabel: l10n.actionClose,
        );
    }
    context.pop();
  }

  Future<void> _update(int id, UserDraft draft) async {
    final l10n = AppLocalizations.of(context);
    final saved = await ref
        .read(adminActionsProvider.notifier)
        .users((repository) => repository.update(id, draft));
    if (!saved || !mounted) return;
    AppSnackbar.show(context, l10n.userUpdated);
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final submission = ref.watch(adminActionsProvider);
    final user = widget.user;
    final isMe =
        user != null &&
        ref.watch(currentUserProvider.select((u) => u?.id)) == user.id;
    final roles = widget.roles;
    final warehouses = widget.warehouses;
    return WriteForm(
      submission: submission,
      submitLabel: user == null ? l10n.userCreate : l10n.actionSave,
      timeoutWarning: l10n.writeMaybeSaved,
      onSubmit: _save,
      children: [
        TextFormField(
          controller: _name,
          maxLength: 255,
          textCapitalization: TextCapitalization.words,
          decoration: InputDecoration(
            labelText: l10n.fieldName,
            errorText: submission.fieldError('name'),
          ),
          validator: requiredText(l10n),
        ),
        TextFormField(
          controller: _email,
          keyboardType: TextInputType.emailAddress,
          autocorrect: false,
          decoration: InputDecoration(
            labelText: l10n.userEmail,
            errorText: submission.fieldError('email'),
          ),
          validator: (value) =>
              requiredText(l10n)(value) ?? optionalEmail(l10n)(value),
        ),
        TextFormField(
          controller: _phone,
          maxLength: 20,
          keyboardType: TextInputType.phone,
          decoration: InputDecoration(labelText: l10n.userPhone),
        ),
        PasswordField(
          controller: _password,
          isRequired: user == null,
          errorText: submission.fieldError('password'),
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(l10n.userActive),
          subtitle: isMe ? Text(l10n.userSelfActiveHelp) : null,
          value: _active,
          onChanged: isMe ? null : (value) => setState(() => _active = value),
        ),
        if (roles != null)
          RoleChecklist(
            roles: roles,
            selected: _roleIds,
            // El servidor ignora una lista vacía al editar.
            requireOne: user != null && user.roles.isNotEmpty,
            onChanged: (value) => setState(() => _roleIds = value),
          ),
        if (warehouses != null)
          WarehouseChecklist(
            warehouses: warehouses,
            selected: _warehouseIds,
            hasFullAccess: _hasFullAccess,
            onChanged: (value) => setState(() => _warehouseIds = value),
          ),
      ],
    );
  }
}
