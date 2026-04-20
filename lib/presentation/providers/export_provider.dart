import 'dart:typed_data';

import 'package:flutter/foundation.dart';

import '../../domain/use_cases/export_qr_image.dart';

/// Tracks the state of each export action independently so buttons can
/// show their own individual loading / success states.
enum _Op { save, share }

class ExportButtonState {
  final bool isLoading;
  final bool isSuccess;

  const ExportButtonState({
    this.isLoading = false,
    this.isSuccess = false,
  });
}

class ExportProvider extends ChangeNotifier {
  final ExportQrImage exportQrImage;

  ExportProvider(this.exportQrImage);

  // ── Per-button states ─────────────────────────────────────────────────────
  ExportButtonState _save = const ExportButtonState();
  ExportButtonState _share = const ExportButtonState();

  ExportButtonState get saveState => _save;
  ExportButtonState get shareState => _share;

  // ── Global feedback message ───────────────────────────────────────────────
  String? _message;
  bool _messageIsError = false;

  String? get message => _message;
  bool get messageIsError => _messageIsError;

  // ── Public actions ────────────────────────────────────────────────────────

  Future<void> save(Uint8List imageBytes) =>
      _run(_Op.save, imageBytes, 'QR saved to your gallery 🎉');

  Future<void> share(Uint8List imageBytes) => _run(_Op.share, imageBytes, null);

  // ── Internal runner ───────────────────────────────────────────────────────
  Future<void> _run(_Op op, Uint8List bytes, String? successMsg) async {
    _setLoading(op, true);

    final params = ExportQrImageParams(
      imageBytes: bytes,
      fileName: 'qr_${DateTime.now().millisecondsSinceEpoch}.png',
      action:
          op == _Op.save ? ExportAction.save : ExportAction.share,
    );

    final result = await exportQrImage(params);

    if (result.success) {
      _setSuccess(op);
      if (successMsg != null) _showMessage(successMsg, isError: false);
    } else {
      _setLoading(op, false);
      _showMessage(result.error ?? 'Something went wrong', isError: true);
    }

    // Reset success checkmark after 2 s
    if (result.success) {
      await Future.delayed(const Duration(seconds: 2));
      _setLoading(op, false);
    }
  }

  void _setLoading(_Op op, bool loading) {
    if (op == _Op.save) {
      _save = ExportButtonState(isLoading: loading);
    } else {
      _share = ExportButtonState(isLoading: loading);
    }
    notifyListeners();
  }

  void _setSuccess(_Op op) {
    if (op == _Op.save) {
      _save = const ExportButtonState(isSuccess: true);
    } else {
      _share = const ExportButtonState(isSuccess: true);
    }
    notifyListeners();
  }

  void _showMessage(String msg, {required bool isError}) {
    _message = msg;
    _messageIsError = isError;
    notifyListeners();

    Future.delayed(const Duration(seconds: 3), () {
      _message = null;
      notifyListeners();
    });
  }

  void reset() {
    _save = const ExportButtonState();
    _share = const ExportButtonState();
    _message = null;
    notifyListeners();
  }
}
