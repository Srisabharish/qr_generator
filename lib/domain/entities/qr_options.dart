import 'dart:typed_data';
import 'package:flutter/material.dart';

/// Visual options that control how the QR code is rendered.
class QrOptions {
  final Color foregroundColor;
  final Color backgroundColor;
  final double size;
  final Uint8List? logoBytes;

  const QrOptions({
    this.foregroundColor = Colors.black,
    this.backgroundColor = Colors.white,
    this.size = 300.0,
    this.logoBytes,
  });

  QrOptions copyWith({
    Color? foregroundColor,
    Color? backgroundColor,
    double? size,
    Uint8List? logoBytes,
    bool clearLogo = false,
  }) {
    return QrOptions(
      foregroundColor: foregroundColor ?? this.foregroundColor,
      backgroundColor: backgroundColor ?? this.backgroundColor,
      size: size ?? this.size,
      logoBytes: clearLogo ? null : (logoBytes ?? this.logoBytes),
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is QrOptions &&
          foregroundColor == other.foregroundColor &&
          backgroundColor == other.backgroundColor &&
          size == other.size;

  @override
  int get hashCode =>
      foregroundColor.hashCode ^ backgroundColor.hashCode ^ size.hashCode;
}
