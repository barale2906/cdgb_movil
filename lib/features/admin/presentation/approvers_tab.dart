import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sga_bojanini/core/theme/app_tokens.dart';
import 'package:sga_bojanini/core/widgets/empty_state.dart';
import 'package:sga_bojanini/core/widgets/error_state.dart';
import 'package:sga_bojanini/core/widgets/skeleton.dart';
import 'package:sga_bojanini/features/admin/application/admin_providers.dart';
import 'package:sga_bojanini/features/admin/presentation/user_card.dart';
import 'package:sga_bojanini/l10n/app_localizations.dart';

/// Quién puede aprobar descuentos en órdenes de servicio. Se cambia editando
/// los roles de cada usuario.
class ApproversTab extends ConsumerWidget {
  const ApproversTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final approvers = ref.watch(discountApproversProvider);
    return approvers.when(
      skipLoadingOnReload: true,
      loading: () => const SkeletonList(),
      error: (error, _) => ErrorState(
        error: error,
        onRetry: () => ref.invalidate(discountApproversProvider),
      ),
      data: (users) => RefreshIndicator(
        onRefresh: () => ref.refresh(discountApproversProvider.future),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(AppSpacing.md),
          children: [
            Text(l10n.approversHelp),
            const SizedBox(height: AppSpacing.md),
            if (users.isEmpty)
              EmptyState(
                icon: Icons.person_off_outlined,
                message: l10n.approversEmpty,
              ),
            for (final user in users) UserCard(user: user),
          ],
        ),
      ),
    );
  }
}
