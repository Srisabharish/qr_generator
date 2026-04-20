import 'package:flutter/foundation.dart';

import '../../domain/entities/qr_code.dart';
import '../../domain/entities/qr_input_type.dart';
import '../../domain/entities/qr_options.dart';
import '../../domain/use_cases/generate_qr_code.dart';

class QrProvider extends ChangeNotifier {
  final GenerateQrCode _generateQrCode;

  QrProvider(this._generateQrCode);

  // ── State ─────────────────────────────────────────────────────────────────
  QrInputType _selectedType = QrInputType.url;
  QrOptions _options = const QrOptions();
  final Map<String, String> _formData = {};
  QrCode? _generatedCode;
  bool _isLoading = false;
  String? _error;

  // ── Getters ───────────────────────────────────────────────────────────────
  QrInputType get selectedType => _selectedType;
  QrOptions get options => _options;
  Map<String, String> get formData => Map.unmodifiable(_formData);
  QrCode? get generatedCode => _generatedCode;
  bool get isLoading => _isLoading;
  String? get error => _error;

  // ── Actions ───────────────────────────────────────────────────────────────

  void selectType(QrInputType type) {
    if (_selectedType == type) return;
    _selectedType = type;
    _formData.clear();
    _error = null;
    notifyListeners();
  }

  void updateField(String key, String value) {
    _formData[key] = value;
    // Clear inline error as user types
    if (_error != null) {
      _error = null;
      notifyListeners();
    }
  }

  void updateOptions(QrOptions newOptions) {
    _options = newOptions;
    notifyListeners();
  }

  Future<bool> generate() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _generatedCode = await _generateQrCode(
        GenerateQrCodeParams(
          type: _selectedType,
          formData: Map.from(_formData),
          options: _options,
        ),
      );
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString().replaceFirst('Exception: ', '');
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }

  void reset() {
    _generatedCode = null;
    _error = null;
    notifyListeners();
  }
}
