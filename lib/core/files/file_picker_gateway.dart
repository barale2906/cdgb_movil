import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

/// Tamaño máximo de un adjunto (el servidor rechaza más de 10 MB).
const int maxAttachmentBytes = 10 * 1024 * 1024;

/// Archivo elegido por la persona, en memoria.
@immutable
class PickedFile {
  const PickedFile({required this.name, required this.bytes});

  final String name;
  final Uint8List bytes;
}

/// Origen de archivos y fotos del teléfono. Se sustituye en pruebas.
abstract class FilePickerGateway {
  /// Foto con la cámara (redimensionada); `null` si se cancela.
  Future<PickedFile?> takePhoto();

  /// Foto de la galería (redimensionada); `null` si se cancela.
  Future<PickedFile?> pickPhoto();

  /// Archivo del almacenamiento: PDF o imagen, o las [extensions] dadas;
  /// `null` si se cancela.
  Future<PickedFile?> pickDocument({List<String>? extensions});
}

/// `image_picker` (cámara y galería) y `file_picker` (PDF/imagen).
class DevicePickerGateway implements FilePickerGateway {
  const DevicePickerGateway();

  /// Lado mayor de las fotos: suficiente para leer un documento y mucho más
  /// liviano que la imagen original de la cámara.
  static const maxPhotoSide = 2048.0;
  static const photoQuality = 85;

  /// Extensiones que acepta el servidor en la mayoría de los adjuntos.
  static const documentExtensions = ['pdf', 'jpg', 'jpeg', 'png'];

  @override
  Future<PickedFile?> takePhoto() => _photo(ImageSource.camera);

  @override
  Future<PickedFile?> pickPhoto() => _photo(ImageSource.gallery);

  Future<PickedFile?> _photo(ImageSource source) async {
    final image = await ImagePicker().pickImage(
      source: source,
      maxWidth: maxPhotoSide,
      maxHeight: maxPhotoSide,
      imageQuality: photoQuality,
    );
    if (image == null) return null;
    return PickedFile(name: image.name, bytes: await image.readAsBytes());
  }

  @override
  Future<PickedFile?> pickDocument({List<String>? extensions}) async {
    final files = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: extensions ?? documentExtensions,
    );
    final file = files.firstOrNull;
    if (file == null) return null;
    return PickedFile(name: file.name, bytes: await file.readAsBytes());
  }
}

final Provider<FilePickerGateway> filePickerProvider =
    Provider<FilePickerGateway>((ref) => const DevicePickerGateway());
