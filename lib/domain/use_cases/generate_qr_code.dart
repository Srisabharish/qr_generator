import '../entities/qr_code.dart';
import '../entities/qr_input_type.dart';
import '../entities/qr_options.dart';
import '../repositories/i_qr_repository.dart';

class GenerateQrCodeParams {
  final QrInputType type;
  final Map<String, String> formData;
  final QrOptions options;

  const GenerateQrCodeParams({
    required this.type,
    required this.formData,
    required this.options,
  });
}

/// Use-case: validates input and delegates QR construction to [IQrRepository].
class GenerateQrCode {
  final IQrRepository _repository;

  const GenerateQrCode(this._repository);

  Future<QrCode> call(GenerateQrCodeParams params) {
    return _repository.generate(
      type: params.type,
      formData: params.formData,
      options: params.options,
    );
  }
}
