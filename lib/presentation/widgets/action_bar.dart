import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_constants.dart';
import '../providers/export_provider.dart';
import '../providers/qr_provider.dart';

/// Three-button action bar: Share | Save to Gallery | Copy text.
///
/// Each button has its own independent loading + success-checkmark state.
/// A status banner slides in below when a message is available.
class ActionBar extends StatelessWidget {
  final GlobalKey repaintKey;

  const ActionBar({super.key, required this.repaintKey});

  // ── Capture QR widget as hi-res PNG bytes ─────────────────────────────────
  Future<Uint8List?> _captureQr(BuildContext context) async {
    try {
      final boundary = repaintKey.currentContext?.findRenderObject()
          as RenderRepaintBoundary?;
      if (boundary == null) throw Exception('QR widget not found');

      final image = await boundary.toImage(pixelRatio: 4.0); // 4× for crisp export
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      return byteData?.buffer.asUint8List();
    } catch (e) {
      if (context.mounted) {
        _showSnack(context, 'Could not capture QR image', isError: true);
      }
      return null;
    }
  }

  // ── Handlers ──────────────────────────────────────────────────────────────
  Future<void> _handleSave(
      BuildContext context, ExportProvider ep) async {
    HapticFeedback.mediumImpact();
    final bytes = await _captureQr(context);
    if (bytes == null || !context.mounted) return;
    await ep.save(bytes);
  }

  Future<void> _handleShare(
      BuildContext context, ExportProvider ep) async {
    HapticFeedback.mediumImpact();
    final bytes = await _captureQr(context);
    if (bytes == null || !context.mounted) return;
    await ep.share(bytes);
  }

  Future<void> _handleCopy(
      BuildContext context, QrProvider qr) async {
    HapticFeedback.selectionClick();
    final data = qr.generatedCode?.data ?? '';
    if (data.isEmpty) return;
    await Clipboard.setData(ClipboardData(text: data));
    if (context.mounted) _showSnack(context, 'QR data copied to clipboard');
  }

  static void _showSnack(BuildContext context, String msg,
      {bool isError = false}) {
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(SnackBar(
        content: Row(
          children: [
            Icon(
              isError ? Icons.error_outline_rounded : Icons.check_circle_outline_rounded,
              color: Colors.white,
              size: 18,
            ),
            const SizedBox(width: 8),
            Expanded(child: Text(msg)),
          ],
        ),
        backgroundColor: isError ? Colors.red.shade700 : Colors.green.shade700,
        behavior: SnackBarBehavior.floating,
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        duration: const Duration(seconds: 2),
        margin: const EdgeInsets.all(16),
      ));
  }

  // ── Build ──────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return Consumer2<QrProvider, ExportProvider>(
      builder: (context, qr, ep, _) {
        return Column(
          children: [
            // ── Button row ─────────────────────────────────────────────────
            Row(
              children: [
                _ExportButton(
                  icon: Icons.share_rounded,
                  label: 'Share',
                  color: AppConstants.accentBlue,
                  state: ep.shareState,
                  onTap: () => _handleShare(context, ep),
                ),
                const SizedBox(width: 12),
                _ExportButton(
                  icon: Icons.save_alt_rounded,
                  label: 'Save',
                  color: AppConstants.accentGreen,
                  state: ep.saveState,
                  onTap: () => _handleSave(context, ep),
                ),
                const SizedBox(width: 12),
                _ExportButton(
                  icon: Icons.copy_rounded,
                  label: 'Copy',
                  color: AppConstants.primaryColor,
                  state: const ExportButtonState(),
                  onTap: () => _handleCopy(context, qr),
                ),
              ],
            ),

            // ── Animated status banner ─────────────────────────────────────
            AnimatedSize(
              duration: const Duration(milliseconds: 250),
              curve: Curves.easeInOut,
              child: ep.message != null
                  ? Padding(
                      padding: const EdgeInsets.only(top: 12),
                      child: _StatusBanner(
                        message: ep.message!,
                        isError: ep.messageIsError,
                      ),
                    )
                  : const SizedBox.shrink(),
            ),
          ],
        );
      },
    );
  }
}

// ── Status Banner ─────────────────────────────────────────────────────────────

class _StatusBanner extends StatelessWidget {
  final String message;
  final bool isError;

  const _StatusBanner({required this.message, required this.isError});

  @override
  Widget build(BuildContext context) {
    final color = isError ? Colors.red : Colors.green;
    final icon = isError
        ? Icons.error_outline_rounded
        : Icons.check_circle_outline_rounded;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.09),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Icon(icon, color: color.shade700, size: 18),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: color.shade700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Individual Export Button ──────────────────────────────────────────────────

class _ExportButton extends StatefulWidget {
  final IconData icon;
  final String label;
  final Color color;
  final ExportButtonState state;
  final VoidCallback onTap;

  const _ExportButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.state,
    required this.onTap,
  });

  @override
  State<_ExportButton> createState() => _ExportButtonState();
}

class _ExportButtonState extends State<_ExportButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pressCtrl;
  late final Animation<double> _pressScale;

  @override
  void initState() {
    super.initState();
    _pressCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 90),
    );
    _pressScale =
        Tween<double>(begin: 1.0, end: 0.93).animate(_pressCtrl);
  }

  @override
  void dispose() {
    _pressCtrl.dispose();
    super.dispose();
  }

  bool get _busy => widget.state.isLoading;

  void _down(_) { if (!_busy) _pressCtrl.forward(); }
  void _up(_)   { _pressCtrl.reverse(); if (!_busy) widget.onTap(); }
  void _cancel() { _pressCtrl.reverse(); }

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTapDown: _down,
        onTapUp: _up,
        onTapCancel: _cancel,
        child: ScaleTransition(
          scale: _pressScale,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeInOut,
            padding: const EdgeInsets.symmetric(vertical: 16),
            decoration: BoxDecoration(
              color: widget.state.isSuccess
                  ? widget.color.withOpacity(0.18)
                  : widget.color.withOpacity(0.09),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: widget.state.isSuccess
                    ? widget.color.withOpacity(0.55)
                    : widget.color.withOpacity(0.22),
                width: widget.state.isSuccess ? 1.5 : 1.0,
              ),
              boxShadow: widget.state.isSuccess
                  ? [
                      BoxShadow(
                        color: widget.color.withOpacity(0.20),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      )
                    ]
                  : [],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // ── Icon area: spinner → icon → checkmark ─────────────────
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 300),
                  switchInCurve: Curves.easeOut,
                  switchOutCurve: Curves.easeIn,
                  transitionBuilder: (child, anim) => ScaleTransition(
                    scale: anim,
                    child: FadeTransition(opacity: anim, child: child),
                  ),
                  child: widget.state.isLoading
                      ? SizedBox(
                          key: const ValueKey('spinner'),
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.2,
                            color: widget.color,
                          ),
                        )
                      : widget.state.isSuccess
                          ? Icon(
                              Icons.check_circle_rounded,
                              key: const ValueKey('check'),
                              color: widget.color,
                              size: 24,
                            )
                          : Icon(
                              widget.icon,
                              key: const ValueKey('icon'),
                              color: widget.color,
                              size: 24,
                            ),
                ),
                const SizedBox(height: 6),
                // ── Label ────────────────────────────────────────────────
                AnimatedDefaultTextStyle(
                  duration: const Duration(milliseconds: 200),
                  style: TextStyle(
                    color: widget.color,
                    fontSize: 12,
                    fontWeight: widget.state.isSuccess
                        ? FontWeight.w800
                        : FontWeight.w600,
                  ),
                  child: Text(widget.state.isSuccess ? 'Done!' : widget.label),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
