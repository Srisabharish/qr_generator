import 'dart:typed_data';

/// Result returned after a save-to-gallery operation.
class SaveResult {
  final bool success;
  final String? path;
  final String? error;

  const SaveResult.ok(this.path)
      : success = true,
        error = null;

  const SaveResult.fail(this.error)
      : success = false,
        path = null;
}

abstract class IExportRepository {
  /// Saves [imageBytes] to the device photo gallery.
  /// Returns a [SaveResult] — never throws.
  Future<SaveResult> saveToGallery(Uint8List imageBytes, String fileName);

  /// Writes [imageBytes] to a temp file and opens the native share sheet.
  /// Returns the temp file path on success, throws on failure.
  Future<String> shareImage(Uint8List imageBytes, String fileName);
}
