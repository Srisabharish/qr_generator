import 'package:get_it/get_it.dart';

import 'data/repositories/export_repository_impl.dart';
import 'data/repositories/qr_repository_impl.dart';
import 'domain/repositories/i_export_repository.dart';
import 'domain/repositories/i_qr_repository.dart';
import 'domain/use_cases/export_qr_image.dart';
import 'domain/use_cases/generate_qr_code.dart';
import 'presentation/providers/export_provider.dart';
import 'presentation/providers/qr_provider.dart';

final GetIt getIt = GetIt.instance;

void configureDependencies() {
  // ── Repositories ──────────────────────────────────────────────────────────
  getIt.registerLazySingleton<IQrRepository>(
      () => const QrRepositoryImpl());
  getIt.registerLazySingleton<IExportRepository>(
      () => const ExportRepositoryImpl());

  // ── Use Cases ─────────────────────────────────────────────────────────────
  getIt.registerLazySingleton(
      () => GenerateQrCode(getIt<IQrRepository>()));
  getIt.registerLazySingleton(
      () => ExportQrImage(getIt<IExportRepository>()));

  // ── Providers ─────────────────────────────────────────────────────────────
  getIt.registerFactory(() => QrProvider(getIt<GenerateQrCode>()));
  // ExportProvider exposes exportQrImage publicly so QrResultScreen
  // can inject it via getIt without accessing a private field.
  getIt.registerFactory(
      () => ExportProvider(getIt<ExportQrImage>()));
}
