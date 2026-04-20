import 'dart:io';
import 'dart:typed_data';

import 'package:gal/gal.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:share_plus/share_plus.dart';

import '../../domain/repositories/i_export_repository.dart';

class ExportRepositoryImpl implements IExportRepository {
  const ExportRepositoryImpl();

  // ── Save to Gallery ───────────────────────────────────────────────────────
  @override
  Future<SaveResult> saveToGallery(
      Uint8List imageBytes, String fileName) async {
    try {
      // Request permission on Android < 13
      if (Platform.isAndroid) {
        final status = await Permission.storage.status;
        if (status.isDenied) {
          final result = await Permission.storage.request();
          if (result.isPermanentlyDenied) {
            return const SaveResult.fail(
                'Storage permission denied. Please enable it in Settings.');
          }
          if (!result.isGranted) {
            return const SaveResult.fail('Storage permission is required to save.');
          }
        }
      }

      // Write bytes to a named temp file
      final tempPath = await _writeTempFile(imageBytes, fileName);

      // Save via gal (handles Android MediaStore + iOS Photos)
      await Gal.putImage(tempPath, album: 'QR Generator');

      return SaveResult.ok(tempPath);
    } on GalException catch (e) {
      return SaveResult.fail('Gallery error: ${e.type.message}');
    } catch (e) {
      return SaveResult.fail('Could not save: ${e.toString()}');
    }
  }

  // ── Share ─────────────────────────────────────────────────────────────────
  @override
  Future<String> shareImage(Uint8List imageBytes, String fileName) async {
    final tempPath = await _writeTempFile(imageBytes, fileName);

    await Share.shareXFiles(
      [XFile(tempPath, mimeType: 'image/png')],
      subject: 'My QR Code',
      text: 'Generated with QR Generator',
    );

    return tempPath;
  }

  // ── Private helper ────────────────────────────────────────────────────────
  Future<String> _writeTempFile(Uint8List bytes, String name) async {
    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/$name');
    await file.writeAsBytes(bytes, flush: true);
    return file.path;
  }
}

// Extension for a human-readable GalException message
extension on GalExceptionType {
  String get message {
    switch (this) {
      case GalExceptionType.accessDenied:
        return 'Photo library access denied. Enable it in Settings.';
      case GalExceptionType.notEnoughSpace:
        return 'Not enough storage space.';
      case GalExceptionType.notSupportedFormat:
        return 'Unsupported image format.';
      case GalExceptionType.unexpected:
        return 'An unexpected error occurred.';
    }
  }
}
