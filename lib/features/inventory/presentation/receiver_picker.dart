import 'package:flutter/material.dart';
import 'package:sga_bojanini/core/theme/app_tokens.dart';
import 'package:sga_bojanini/core/widgets/searchable_list.dart';
import 'package:sga_bojanini/features/inventory/application/pending_providers.dart';
import 'package:sga_bojanini/features/inventory/data/receiver_option.dart';
import 'package:sga_bojanini/l10n/app_localizations.dart';

/// Elige el usuario que firmará la recepción; `null` si se cierra sin elegir.
Future<ReceiverOption?> pickReceiver(BuildContext context) =>
    Navigator.of(context).push<ReceiverOption>(
      MaterialPageRoute(
        fullscreenDialog: true,
        builder: (_) => const _ReceiverPickerPage(),
      ),
    );

class _ReceiverPickerPage extends StatelessWidget {
  const _ReceiverPickerPage();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.receiverPickerTitle)),
      body: SafeArea(
        child: SearchableList<ReceiverOption>(
          provider: receiversProvider,
          searchHint: l10n.receiverSearchHint,
          emptyMessage: l10n.receiverEmpty,
          itemBuilder: (context, receiver) => Card(
            child: ListTile(
              minTileHeight: AppSizes.minTouchTarget,
              leading: const Icon(Icons.person_outline),
              title: Text(receiver.name),
              onTap: () => Navigator.of(context).pop(receiver),
            ),
          ),
        ),
      ),
    );
  }
}
