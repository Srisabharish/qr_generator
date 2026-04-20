import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart' hide QrCode;
import 'package:shimmer/shimmer.dart';

import '../../domain/entities/qr_code.dart';

class QrPreviewWidget extends StatefulWidget {
  final QrCode qrCode;

  /// Pass this key wrapping a [RepaintBoundary] so the parent can capture
  /// the QR widget as a PNG.
  final GlobalKey repaintKey;

  const QrPreviewWidget({
    super.key,
    required this.qrCode,
    required this.repaintKey,
  });

  @override
  State<QrPreviewWidget> createState() => _QrPreviewWidgetState();
}

class _QrPreviewWidgetState extends State<QrPreviewWidget>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _scale;
  late final Animation<double> _fade;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _scale = Tween<double>(begin: 0.75, end: 1.0).animate(
      CurvedAnimation(parent: _ctrl, curve: Curves.easeOutBack),
    );
    _fade = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _ctrl, curve: Curves.easeIn),
    );
    _ctrl.forward();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _fade,
      child: ScaleTransition(
        scale: _scale,
        child: RepaintBoundary(
          key: widget.repaintKey,
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: widget.qrCode.options.backgroundColor,
              borderRadius: BorderRadius.circular(16),
            ),
            child: QrImageView(
              data: widget.qrCode.data,
              // Assert non-empty due to prior validation
              version: QrVersions.auto,
              size: 240,
              backgroundColor: widget.qrCode.options.backgroundColor,
              eyeStyle: QrEyeStyle(
                eyeShape: QrEyeShape.square,
                color: widget.qrCode.options.foregroundColor,
              ),
              dataModuleStyle: QrDataModuleStyle(
                dataModuleShape: QrDataModuleShape.square,
                color: widget.qrCode.options.foregroundColor,
              ),
              embeddedImage: widget.qrCode.options.logoBytes != null
                  ? MemoryImage(widget.qrCode.options.logoBytes!)
                  : null,
              embeddedImageStyle: const QrEmbeddedImageStyle(
                size: Size(44, 44),
              ),
              errorStateBuilder: (context, error) => SizedBox(
                width: 240,
                height: 240,
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.error_outline,
                          color: Colors.red.shade400, size: 40),
                      const SizedBox(height: 8),
                      Text(
                        'QR render failed: ${error.toString()}',
                        style: const TextStyle(color: Colors.red, fontSize: 13),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Shimmer skeleton shown while QR is being generated.
class QrPreviewShimmer extends StatelessWidget {
  const QrPreviewShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Shimmer.fromColors(
      baseColor: isDark ? Colors.grey.shade800 : Colors.grey.shade200,
      highlightColor: isDark ? Colors.grey.shade700 : Colors.grey.shade50,
      child: Container(
        width: 272,
        height: 272,
        decoration: BoxDecoration(
          color: isDark ? Colors.grey.shade800 : Colors.grey.shade200,
          borderRadius: BorderRadius.circular(16),
        ),
      ),
    );
  }
}
