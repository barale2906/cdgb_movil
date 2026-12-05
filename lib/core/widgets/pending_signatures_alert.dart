import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sga_bojanini/core/router/redirect.dart';
import 'package:sga_bojanini/core/signing/pending_signatures.dart';
import 'package:sga_bojanini/core/theme/app_tokens.dart';
import 'package:sga_bojanini/core/widgets/alert_banner.dart';
import 'package:sga_bojanini/core/widgets/notification_badge.dart';
import 'package:sga_bojanini/core/widgets/status_chip.dart';
import 'package:sga_bojanini/l10n/app_localizations.dart';

/// Avisos de comprobantes sin firmar. No ocupa espacio si no hay ninguno.
/// Con [showAction] ofrece ir a la lista de pendientes.
class PendingSignaturesBanner extends ConsumerWidget {
  const PendingSignaturesBanner({
    super.key,
    this.showAction = true,
    this.padding = EdgeInsets.zero,
  });

  final bool showAction;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final summary = ref.watch(pendingSummaryProvider);
    if (summary.isEmpty) return const SizedBox.shrink();

    Widget banner(String message, StatusKind kind, IconData icon) =>
        AlertBanner(
          message: message,
          kind: kind,
          icon: icon,
          actionLabel: showAction ? l10n.pendingView : null,
          onAction: showAction
              ? () => unawaited(context.push(Routes.pendingSignatures))
              : null,
        );

    final banners = [
      if (summary.assignedToMe > 0)
        banner(
          l10n.pendingAssignedBanner(summary.assignedToMe),
          StatusKind.info,
          Icons.draw_outlined,
        ),
      if (summary.overdue > 0)
        banner(
          l10n.pendingOverdueBanner(summary.overdue, summary.overdueDays),
          StatusKind.error,
          Icons.error_outline,
        )
      else if (summary.warning > 0)
        banner(
          l10n.pendingWarningBanner(summary.warning, summary.warningDays),
          StatusKind.warning,
          Icons.warning_amber_outlined,
        )
      else if (summary.total > 0)
        banner(
          l10n.pendingTotalBanner(summary.total),
          StatusKind.warning,
          Icons.edit_note,
        ),
    ];

    return Padding(
      padding: padding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (index, item) in banners.indexed) ...[
            if (index > 0) const SizedBox(height: AppSpacing.sm),
            item,
          ],
        ],
      ),
    );
  }
}

/// Acceso de la barra superior; visible solo mientras haya algo por firmar.
class PendingSignaturesButton extends ConsumerWidget {
  const PendingSignaturesButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final summary = ref.watch(pendingSummaryProvider);
    if (summary.isEmpty) return const SizedBox.shrink();
    final label = summary.overdue > 0
        ? l10n.pendingOpenOverdue(summary.badgeCount, summary.overdue)
        : l10n.pendingOpen(summary.badgeCount);

    return IconButton(
      tooltip: label,
      constraints: const BoxConstraints(
        minWidth: AppSizes.minTouchTarget,
        minHeight: AppSizes.minTouchTarget,
      ),
      onPressed: () => unawaited(context.push(Routes.pendingSignatures)),
      icon: NotificationBadge(
        count: summary.badgeCount,
        child: Icon(
          summary.overdue > 0 ? Icons.error_outline : Icons.draw_outlined,
        ),
      ),
    );
  }
}
