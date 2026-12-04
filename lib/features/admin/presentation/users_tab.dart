import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sga_bojanini/core/auth/auth_user.dart';
import 'package:sga_bojanini/core/auth/permission_service.dart';
import 'package:sga_bojanini/core/theme/app_tokens.dart';
import 'package:sga_bojanini/core/widgets/choice_filter_bar.dart';
import 'package:sga_bojanini/core/widgets/paged_list_view.dart';
import 'package:sga_bojanini/core/widgets/search_field.dart';
import 'package:sga_bojanini/features/admin/application/admin_providers.dart';
import 'package:sga_bojanini/features/admin/data/user_repository.dart';
import 'package:sga_bojanini/features/admin/presentation/admin_paths.dart';
import 'package:sga_bojanini/features/admin/presentation/user_card.dart';
import 'package:sga_bojanini/l10n/app_localizations.dart';

/// Usuarios con búsqueda y filtro por estado.
class UsersTab extends ConsumerStatefulWidget {
  const UsersTab({super.key});

  @override
  ConsumerState<UsersTab> createState() => _UsersTabState();
}

class _UsersTabState extends ConsumerState<UsersTab> {
  String _search = '';
  bool? _isActive;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final provider = userListProvider(
      UsersQuery(search: _search, isActive: _isActive),
    );
    final notifier = ref.read(provider.notifier);
    final canCreate = ref.watch(
      permissionServiceProvider.select((p) => p.can(userCreatePermission)),
    );
    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: canCreate
          ? FloatingActionButton.extended(
              heroTag: null,
              onPressed: () => unawaited(context.push(AdminPaths.newUser)),
              icon: const Icon(Icons.person_add_alt),
              label: Text(l10n.userNew),
            )
          : null,
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: SearchField(
              hint: l10n.userSearchHint,
              onChanged: (value) => setState(() => _search = value),
            ),
          ),
          ChoiceFilterBar<bool?>(
            options: {
              null: l10n.filterAll,
              true: l10n.userFilterActive,
              false: l10n.userFilterInactive,
            },
            selected: _isActive,
            onSelected: (value) => setState(() => _isActive = value),
          ),
          Expanded(
            child: PagedListView<AuthUser>(
              state: ref.watch(provider),
              onRefresh: notifier.refresh,
              onLoadMore: notifier.loadMore,
              onRetry: notifier.retry,
              emptyMessage: l10n.usersEmpty,
              emptyIcon: Icons.people_outline,
              itemBuilder: (context, user) => UserCard(user: user),
            ),
          ),
        ],
      ),
    );
  }
}
