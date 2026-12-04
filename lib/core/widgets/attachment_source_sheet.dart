import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sga_bojanini/core/files/file_picker_gateway.dart';
import 'package:sga_bojanini/core/widgets/app_snackbar.dart';
import 'package:sga_bojanini/l10n/app_localizations.dart';

/// Pregunta de dónde sale un adjunto (cámara, galería o archivo) y lo
/// devuelve; `null` si se cancela o supera el tamaño que acepta el servidor.
/// Si el servidor admite más tipos que PDF e imagen, se indican en
/// [extensions] junto con el texto de la opción en [fileLabel].
Future<PickedFile?> pickAttachment(
  BuildContext context,
  WidgetRef ref, {
  List<String>? extensions,
  String? fileLabel,
}) async {
  final l10n = AppLocalizations.of(context);
  final picker = ref.read(filePickerProvider);
  final choice = await showModalBottomSheet<Future<PickedFile?> Function()>(
    context: context,
    builder: (context) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            leading: const Icon(Icons.photo_camera_outlined),
            title: Text(l10n.attachmentTakePhoto),
            onTap: () => Navigator.of(context).pop(picker.takePhoto),
          ),
          ListTile(
            leading: const Icon(Icons.photo_library_outlined),
            title: Text(l10n.attachmentGallery),
            onTap: () => Navigator.of(context).pop(picker.pickPhoto),
          ),
          ListTile(
            leading: const Icon(Icons.attach_file),
            title: Text(fileLabel ?? l10n.attachmentFile),
            onTap: () => Navigator.of(
              context,
            ).pop(() => picker.pickDocument(extensions: extensions)),
          ),
        ],
      ),
    ),
  );
  if (choice == null || !context.mounted) return null;
  final file = await choice();
  if (file == null || !context.mounted) return null;
  if (file.bytes.length > maxAttachmentBytes) {
    AppSnackbar.show(
      context,
      l10n.attachmentTooLarge,
      kind: AppSnackbarKind.warning,
    );
    return null;
  }
  return file;
}
