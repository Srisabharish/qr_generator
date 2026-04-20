import '../entities/qr_code.dart';
import '../entities/qr_input_type.dart';
import '../entities/qr_options.dart';

abstract class IQrRepository {
  /// Validates [formData] for the given [type] and constructs a [QrCode].
  /// Throws [Exception] with a human-readable message on failure.
  Future<QrCode> generate({
    required QrInputType type,
    required Map<String, String> formData,
    required QrOptions options,
  });
}
