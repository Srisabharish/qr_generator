import '../../domain/entities/qr_input_type.dart';

/// Encodes structured form data into the correct QR string format
/// and provides per-type validation.
class QrEncoder {
  QrEncoder._();

  // ── Encode ──────────────────────────────────────────────────────────────
  static String encode(QrInputType type, Map<String, String> data) {
    switch (type) {
      case QrInputType.url:
        return data['url'] ?? '';

      case QrInputType.text:
        return data['text'] ?? '';

      case QrInputType.email:
        final email = data['email'] ?? '';
        final subject = Uri.encodeComponent(data['subject'] ?? '');
        final body = Uri.encodeComponent(data['body'] ?? '');
        final params = <String>[];
        if (subject.isNotEmpty) params.add('subject=$subject');
        if (body.isNotEmpty) params.add('body=$body');
        final query = params.isEmpty ? '' : '?${params.join('&')}';
        return 'mailto:$email$query';

      case QrInputType.phone:
        return 'tel:${data['phone'] ?? ''}';

      case QrInputType.wifi:
        final ssid = _wifiEscape(data['ssid'] ?? '');
        final password = _wifiEscape(data['password'] ?? '');
        final security = data['security'] ?? 'WPA';
        final hidden = data['hidden'] == 'true' ? 'H:true;' : '';
        return 'WIFI:S:$ssid;T:$security;P:$password;$hidden;';

      case QrInputType.location:
        final lat = data['latitude'] ?? '';
        final lng = data['longitude'] ?? '';
        final alt = data['altitude'] ?? '';
        final altPart = alt.isNotEmpty ? ',$alt' : '';
        return 'geo:$lat,$lng$altPart';
    }
  }

  // ── Validate ─────────────────────────────────────────────────────────────
  /// Returns null if valid, or a human-readable error message.
  static String? validationError(
      QrInputType type, Map<String, String> data) {
    switch (type) {
      case QrInputType.url:
        final url = (data['url'] ?? '').trim();
        if (url.isEmpty) return 'Please enter a URL';
        try {
          final uri = Uri.parse(url);
          if (!uri.hasScheme || !uri.host.contains('.')) {
            return 'URL must start with http:// or https://';
          }
        } catch (_) {
          return 'Invalid URL format';
        }
        return null;

      case QrInputType.text:
        if ((data['text'] ?? '').trim().isEmpty) {
          return 'Please enter some text';
        }
        return null;

      case QrInputType.email:
        final email = (data['email'] ?? '').trim();
        if (email.isEmpty) return 'Please enter an email address';
        final emailRx = RegExp(r'^[^@]+@[^@]+\.[^@]+$');
        if (!emailRx.hasMatch(email)) return 'Invalid email address format';
        return null;

      case QrInputType.phone:
        final phone = (data['phone'] ?? '').trim();
        if (phone.isEmpty) return 'Please enter a phone number';
        if (phone.length < 5) return 'Phone number seems too short';
        return null;

      case QrInputType.wifi:
        if ((data['ssid'] ?? '').trim().isEmpty) {
          return 'Network name (SSID) is required';
        }
        return null;

      case QrInputType.location:
        final lat = (data['latitude'] ?? '').trim();
        final lng = (data['longitude'] ?? '').trim();
        if (lat.isEmpty) return 'Please enter latitude';
        if (lng.isEmpty) return 'Please enter longitude';
        final latVal = double.tryParse(lat);
        final lngVal = double.tryParse(lng);
        if (latVal == null || latVal < -90 || latVal > 90) {
          return 'Latitude must be between -90 and 90';
        }
        if (lngVal == null || lngVal < -180 || lngVal > 180) {
          return 'Longitude must be between -180 and 180';
        }
        return null;
    }
  }

  // ── Helper ────────────────────────────────────────────────────────────────
  /// Escapes special characters in WiFi SSID / password per spec.
  static String _wifiEscape(String input) {
    return input
        .replaceAll('\\', '\\\\')
        .replaceAll('"', '\\"')
        .replaceAll(';', '\\;')
        .replaceAll(',', '\\,')
        .replaceAll(':', '\\:');
  }
}
