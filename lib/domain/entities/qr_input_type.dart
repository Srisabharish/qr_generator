/// All supported QR input types with display metadata.
enum QrInputType {
  url('URL', '🌐', 'Website link'),
  text('Text', '📝', 'Plain text'),
  email('Email', '✉️', 'Email address'),
  phone('Phone', '📞', 'Phone number'),
  wifi('WiFi', '📶', 'Wi-Fi network'),
  location('Location', '📍', 'GPS coordinates');

  const QrInputType(this.label, this.emoji, this.description);

  final String label;
  final String emoji;
  final String description;

  String get displayLabel => '$emoji $label';
}
