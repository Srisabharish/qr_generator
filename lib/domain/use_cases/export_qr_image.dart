import 'dart:typed_data';

import '../repositories/i_export_repository.dart';

enum ExportAction { save, share }

class ExportQrImageParams {
  final Uint8List imageBytes;
  final String fileName;
  final ExportAction action;

  const ExportQrImageParams({
    required this.imageBytes,
    required this.fileName,
    required this.action,
  });
}

class ExportResult {
  final bool success;
  final String? path;
  final String? error;

  const ExportResult.ok(this.path)
      : success = true,
        error = null;

  const ExportResult.fail(this.error)
      : success = false,
        path = null;
}

class ExportQrImage {
  final IExportRepository _repository;

  const ExportQrImage(this._repository);

  Future<ExportResult> call(ExportQrImageParams params) async {
    switch (params.action) {
      case ExportAction.save:
        final result = await _repository.saveToGallery(
            params.imageBytes, params.fileName);
        return result.success
            ? ExportResult.ok(result.path)
            : ExportResult.fail(result.error);

      case ExportAction.share:
        try {
          final path = await _repository.shareImage(
              params.imageBytes, params.fileName);
          return ExportResult.ok(path);
        } catch (e) {
          return ExportResult.fail(e.toString());
        }
    }
  }
}
