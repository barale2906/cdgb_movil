import 'package:flutter/material.dart';
import 'package:sga_bojanini/core/theme/app_tokens.dart';
import 'package:sga_bojanini/core/utils/formatters.dart';
import 'package:sga_bojanini/features/assets/data/asset_transfer.dart';
import 'package:sga_bojanini/l10n/app_localizations.dart';

/// Firmas de entrega y recibido de un traslado o un mantenimiento. Sin firmas
/// no se muestra nada.
class AssetSignaturesSection extends StatelessWidget {
  const AssetSignaturesSection(this.signatures, {super.key});

  final List<TransferSignature> signatures;

  @override
  Widget build(BuildContext context) {
    if (signatures.isEmpty) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context);
    String role(String value) => value == 'delivered_by'
        ? l10n.signatureDelivered
        : l10n.signatureReceived;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: AppSpacing.sm),
        Text(
          l10n.documentSignatures,
          style: Theme.of(context).textTheme.titleSmall,
        ),
        const SizedBox(height: AppSpacing.sm),
        for (final signature in signatures)
          Card(
            child: ListTile(
              title: Text(
                '${role(signature.role)}: '
                '${signature.signerName ?? l10n.notAvailable}',
              ),
              subtitle: Text(
                [
                  ?signature.signerDocument,
                  if (signature.signedAt != null)
                    AppFormat.dateTime(signature.signedAt),
                ].join(' · '),
              ),
            ),
          ),
      ],
    );
  }
}
