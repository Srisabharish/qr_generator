import '../../core/utils/qr_encoder.dart';
import '../../domain/entities/qr_code.dart';
import '../../domain/entities/qr_input_type.dart';
import '../../domain/entities/qr_options.dart';
import '../../domain/repositories/i_qr_repository.dart';

class QrRepositoryImpl implements IQrRepository {
  const QrRepositoryImpl();

  @override
  Future<QrCode> generate({
    required QrInputType type,
    required Map<String, String> formData,
    required QrOptions options,
  }) async {
    // Simulate async processing (e.g. network call in a real app)
    await Future.delayed(const Duration(milliseconds: 400));

    final error = QrEncoder.validationError(type, formData);
    if (error != null) throw Exception(error);

    final qrData = QrEncoder.encode(type, formData);

    return QrCode(
      data: qrData,
      type: type,
      options: options,
    );
  }
}
