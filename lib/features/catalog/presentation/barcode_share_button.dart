import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sga_bojanini/core/config/app_environment.dart';
import 'package:sga_bojanini/core/config/app_environment_provider.dart';
import 'package:sga_bojanini/core/network/api_exception.dart';
import 'package:sga_bojanini/core/utils/file_sharer.dart';
import 'package:sga_bojanini/core/widgets/api_error_message.dart';
import 'package:sga_bojanini/core/widgets/app_snackbar.dart';
import 'package:sga_bojanini/l10n/app_localizations.dart';

/// Descarga una página para imprimir y la comparte; se bloquea mientras tanto.
class BarcodeShareButton extends ConsumerStatefulWidget {
  const BarcodeShareButton({
    required this.fetch,
    required this.fileName,
    required this.builder,
    super.key,
  });

  final Future<Uint8List> Function() fetch;
  final String fileName;

  /// Dibuja el control; recibe `null` mientras hay una descarga en curso.
  final Widget Function(VoidCallback? onPressed) builder;

  @override
  ConsumerState<BarcodeShareButton> createState() => _BarcodeShareButtonState();
}

class _BarcodeShareButtonState extends ConsumerState<BarcodeShareButton> {
  bool _busy = false;

  Future<void> _share() async {
    final l10n = AppLocalizations.of(context);
    final isProd = ref.read(appEnvironmentProvider).env == AppEnv.prod;
    setState(() => _busy = true);
    try {
      final bytes = await widget.fetch();
      await ref.read(fileSharerProvider)(bytes, widget.fileName);
    } on ApiException catch (error) {
      _report(ApiErrorMessage.of(l10n, error, isProd: isProd));
    } on Object {
      _report(l10n.errorGeneric);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _report(String message) {
    if (!mounted) return;
    AppSnackbar.show(
      context,
      message,
      kind: AppSnackbarKind.error,
      closeLabel: AppLocalizations.of(context).actionClose,
    );
  }

  @override
  Widget build(BuildContext context) => widget.builder(_busy ? null : _share);
}
