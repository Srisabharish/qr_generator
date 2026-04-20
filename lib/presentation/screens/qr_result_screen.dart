import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_constants.dart';
import '../../injection.dart';
import '../providers/export_provider.dart';
import '../providers/qr_provider.dart';
import '../widgets/action_bar.dart';
import '../widgets/qr_preview_widget.dart';

class QrResultScreen extends StatelessWidget {
  const QrResultScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<ExportProvider>(
      create: (_) => getIt<ExportProvider>(),
      child: const _QrResultView(),
    );
  }
}

class _QrResultView extends StatefulWidget {
  const _QrResultView();

  @override
  State<_QrResultView> createState() => _QrResultViewState();
}

class _QrResultViewState extends State<_QrResultView> {
  final GlobalKey _repaintKey = GlobalKey();

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('Your QR Code'),
      ),
      body: Consumer<QrProvider>(
        builder: (context, qrProvider, _) {
          final qrCode = qrProvider.generatedCode;
          if (qrCode == null) {
            return const Center(child: Text('No QR code generated yet.'));
          }

          return SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(
              AppConstants.outerPadding,
              12,
              AppConstants.outerPadding,
              40,
            ),
            child: Column(
              children: [
                // ── QR Card ────────────────────────────────────────────────
                Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: isDark
                        ? AppConstants.surfaceDark
                        : AppConstants.surfaceLight,
                    borderRadius:
                        BorderRadius.circular(AppConstants.cardRadius),
                    boxShadow: isDark
                        ? AppConstants.cardShadowDark
                        : AppConstants.cardShadowLight,
                  ),
                  padding: const EdgeInsets.all(28),
                  child: Column(
                    children: [
                      // Type badge
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 6),
                        decoration: BoxDecoration(
                          color: AppConstants.primaryColor.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          qrCode.type.displayLabel,
                          style: const TextStyle(
                            color: AppConstants.primaryColor,
                            fontWeight: FontWeight.w600,
                            fontSize: 13,
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),

                      // QR preview widget with entrance animation
                      QrPreviewWidget(
                        qrCode: qrCode,
                        repaintKey: _repaintKey,
                      ),

                      const SizedBox(height: 24),

                      // Encoded data preview
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 10),
                        decoration: BoxDecoration(
                          color: isDark
                              ? Colors.white.withOpacity(0.05)
                              : Colors.black.withOpacity(0.03),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'ENCODED DATA',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.8,
                                color: Theme.of(context).colorScheme.outline,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              qrCode.data,
                              style: TextStyle(
                                fontSize: 13,
                                fontFamily: 'monospace',
                                color: Theme.of(context)
                                    .colorScheme
                                    .onSurface
                                    .withOpacity(0.8),
                              ),
                              maxLines: 3,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: AppConstants.sectionSpacing),

                // ── Action bar (Share / Save / Copy) ───────────────────────
                ActionBar(repaintKey: _repaintKey),

                const SizedBox(height: AppConstants.sectionSpacing),

                // ── Create Another button ──────────────────────────────────
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: OutlinedButton.icon(
                    onPressed: () {
                      qrProvider.reset();
                      Navigator.pop(context);
                    },
                    icon: const Icon(Icons.add_rounded),
                    label: const Text(
                      'Create Another',
                      style:
                          TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                    ),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(
                          color: AppConstants.primaryColor, width: 1.5),
                      foregroundColor: AppConstants.primaryColor,
                      shape: RoundedRectangleBorder(
                        borderRadius:
                            BorderRadius.circular(AppConstants.buttonRadius),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                // Timestamp
                Text(
                  'Generated ${_formatTime(qrCode.createdAt)}',
                  style: TextStyle(
                    fontSize: 12,
                    color: Theme.of(context).colorScheme.outline,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  String _formatTime(DateTime dt) {
    final diff = DateTime.now().difference(dt);
    if (diff.inSeconds < 60) return 'just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    return '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
  }
}
