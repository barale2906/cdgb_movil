import 'dart:async';

import 'package:flutter/material.dart';
import 'package:sga_bojanini/core/theme/app_tokens.dart';
import 'package:sga_bojanini/features/notifications/presentation/notification_detail.dart';

/// Hoja inferior con todos los elementos que agrupa una notificación.
void showNotificationDetail(
  BuildContext context, {
  required String title,
  required List<NotificationDetailSection> sections,
}) {
  final rows = <({bool isHeader, String text})>[
    (isHeader: true, text: title),
    for (final section in sections) ...[
      if (section.title case final heading?) (isHeader: true, text: heading),
      for (final line in section.lines) (isHeader: false, text: line),
    ],
  ];
  unawaited(
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (context) => ListView.builder(
        shrinkWrap: true,
        padding: const EdgeInsets.all(AppSpacing.md),
        itemCount: rows.length,
        itemBuilder: (context, index) {
          final row = rows[index];
          final textTheme = Theme.of(context).textTheme;
          return Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: Text(
              row.text,
              style: row.isHeader
                  ? textTheme.titleMedium
                  : textTheme.bodyMedium,
            ),
          );
        },
      ),
    ),
  );
}
