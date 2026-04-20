import 'qr_input_type.dart';
import 'qr_options.dart';

/// Represents a fully generated QR code ready for display and export.
class QrCode {
  final String data;
  final QrInputType type;
  final QrOptions options;
  final DateTime createdAt;

  QrCode({
    required this.data,
    required this.type,
    required this.options,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  @override
  String toString() =>
      'QrCode(type: ${type.label}, data: $data, createdAt: $createdAt)';
}
