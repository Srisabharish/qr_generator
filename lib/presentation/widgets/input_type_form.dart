import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_constants.dart';
import '../../domain/entities/qr_input_type.dart';
import '../providers/qr_provider.dart';

/// Switches between input forms depending on the selected [QrInputType].
class InputTypeForm extends StatelessWidget {
  const InputTypeForm({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<QrProvider>(
      builder: (context, provider, _) {
        return AnimatedSwitcher(
          duration: AppConstants.animDuration,
          switchInCurve: Curves.easeIn,
          switchOutCurve: Curves.easeOut,
          transitionBuilder: (child, anim) => FadeTransition(
            opacity: anim,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0.04, 0),
                end: Offset.zero,
              ).animate(anim),
              child: child,
            ),
          ),
          child: KeyedSubtree(
            key: ValueKey(provider.selectedType),
            child: _buildForm(context, provider),
          ),
        );
      },
    );
  }

  Widget _buildForm(BuildContext context, QrProvider p) {
    switch (p.selectedType) {
      case QrInputType.url:
        return _UrlForm(provider: p);
      case QrInputType.text:
        return _TextForm(provider: p);
      case QrInputType.email:
        return _EmailForm(provider: p);
      case QrInputType.phone:
        return _PhoneForm(provider: p);
      case QrInputType.wifi:
        return _WifiForm(provider: p);
      case QrInputType.location:
        return _LocationForm(provider: p);
    }
  }
}

// ── Shared helpers ────────────────────────────────────────────────────────────

Widget _sectionHeader(String emoji, String title) => Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: AppConstants.primaryColor.withOpacity(0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Text(emoji, style: const TextStyle(fontSize: 16)),
        ),
        const SizedBox(width: 10),
        Text(title,
            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
      ],
    );

// ── URL ───────────────────────────────────────────────────────────────────────
class _UrlForm extends StatelessWidget {
  final QrProvider provider;
  const _UrlForm({required this.provider});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionHeader('🌐', 'Website URL'),
        const SizedBox(height: 16),
        TextFormField(
          initialValue: provider.formData['url'],
          onChanged: (v) => provider.updateField('url', v),
          keyboardType: TextInputType.url,
          textInputAction: TextInputAction.done,
          decoration: InputDecoration(
            labelText: 'URL',
            hintText: 'https://example.com',
            prefixIcon: const Icon(Icons.link_rounded, size: 20),
            border: OutlineInputBorder(
                borderRadius:
                    BorderRadius.circular(AppConstants.fieldRadius)),
          ),
        ),
      ],
    );
  }
}

// ── Text ──────────────────────────────────────────────────────────────────────
class _TextForm extends StatelessWidget {
  final QrProvider provider;
  const _TextForm({required this.provider});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionHeader('📝', 'Plain Text'),
        const SizedBox(height: 16),
        TextFormField(
          initialValue: provider.formData['text'],
          onChanged: (v) => provider.updateField('text', v),
          maxLines: 4,
          decoration: InputDecoration(
            labelText: 'Text',
            hintText: 'Type anything here…',
            alignLabelWithHint: true,
            border: OutlineInputBorder(
                borderRadius:
                    BorderRadius.circular(AppConstants.fieldRadius)),
          ),
        ),
      ],
    );
  }
}

// ── Email ─────────────────────────────────────────────────────────────────────
class _EmailForm extends StatelessWidget {
  final QrProvider provider;
  const _EmailForm({required this.provider});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionHeader('✉️', 'Email Address'),
        const SizedBox(height: 16),
        TextFormField(
          initialValue: provider.formData['email'],
          onChanged: (v) => provider.updateField('email', v),
          keyboardType: TextInputType.emailAddress,
          decoration: InputDecoration(
            labelText: 'Email *',
            hintText: 'user@example.com',
            prefixIcon: const Icon(Icons.email_outlined, size: 20),
            border: OutlineInputBorder(
                borderRadius:
                    BorderRadius.circular(AppConstants.fieldRadius)),
          ),
        ),
        const SizedBox(height: AppConstants.elementSpacing),
        TextFormField(
          initialValue: provider.formData['subject'],
          onChanged: (v) => provider.updateField('subject', v),
          decoration: InputDecoration(
            labelText: 'Subject (optional)',
            hintText: 'Email subject…',
            prefixIcon: const Icon(Icons.subject_rounded, size: 20),
            border: OutlineInputBorder(
                borderRadius:
                    BorderRadius.circular(AppConstants.fieldRadius)),
          ),
        ),
        const SizedBox(height: AppConstants.elementSpacing),
        TextFormField(
          initialValue: provider.formData['body'],
          onChanged: (v) => provider.updateField('body', v),
          maxLines: 3,
          decoration: InputDecoration(
            labelText: 'Body (optional)',
            hintText: 'Message body…',
            alignLabelWithHint: true,
            border: OutlineInputBorder(
                borderRadius:
                    BorderRadius.circular(AppConstants.fieldRadius)),
          ),
        ),
      ],
    );
  }
}

// ── Phone ─────────────────────────────────────────────────────────────────────
class _PhoneForm extends StatelessWidget {
  final QrProvider provider;
  const _PhoneForm({required this.provider});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionHeader('📞', 'Phone Number'),
        const SizedBox(height: 16),
        TextFormField(
          initialValue: provider.formData['phone'],
          onChanged: (v) => provider.updateField('phone', v),
          keyboardType: TextInputType.phone,
          decoration: InputDecoration(
            labelText: 'Phone Number *',
            hintText: '+1 234 567 8900',
            prefixIcon: const Icon(Icons.phone_outlined, size: 20),
            border: OutlineInputBorder(
                borderRadius:
                    BorderRadius.circular(AppConstants.fieldRadius)),
          ),
        ),
      ],
    );
  }
}

// ── WiFi ──────────────────────────────────────────────────────────────────────
class _WifiForm extends StatefulWidget {
  final QrProvider provider;
  const _WifiForm({required this.provider});

  @override
  State<_WifiForm> createState() => _WifiFormState();
}

class _WifiFormState extends State<_WifiForm> {
  bool _obscure = true;
  String _security = 'WPA';

  @override
  void initState() {
    super.initState();
    // Initialise security field in provider if not set
    if (widget.provider.formData['security'] == null) {
      widget.provider.updateField('security', _security);
    } else {
      _security = widget.provider.formData['security']!;
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.provider;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionHeader('📶', 'Wi-Fi Network'),
        const SizedBox(height: 16),
        // SSID
        TextFormField(
          initialValue: p.formData['ssid'],
          onChanged: (v) => p.updateField('ssid', v),
          decoration: InputDecoration(
            labelText: 'Network Name (SSID) *',
            hintText: 'My Wi-Fi',
            prefixIcon: const Icon(Icons.wifi_rounded, size: 20),
            border: OutlineInputBorder(
                borderRadius:
                    BorderRadius.circular(AppConstants.fieldRadius)),
          ),
        ),
        const SizedBox(height: AppConstants.elementSpacing),
        // Password
        TextFormField(
          initialValue: p.formData['password'],
          onChanged: (v) => p.updateField('password', v),
          obscureText: _obscure,
          decoration: InputDecoration(
            labelText: 'Password',
            hintText: '••••••••',
            prefixIcon: const Icon(Icons.lock_outline_rounded, size: 20),
            suffixIcon: IconButton(
              icon: Icon(
                  _obscure
                      ? Icons.visibility_off_outlined
                      : Icons.visibility_outlined,
                  size: 20),
              onPressed: () => setState(() => _obscure = !_obscure),
            ),
            border: OutlineInputBorder(
                borderRadius:
                    BorderRadius.circular(AppConstants.fieldRadius)),
          ),
        ),
        const SizedBox(height: AppConstants.elementSpacing),
        // Security type
        DropdownButtonFormField<String>(
          value: _security,
          decoration: InputDecoration(
            labelText: 'Security Type',
            prefixIcon: const Icon(Icons.security_rounded, size: 20),
            border: OutlineInputBorder(
                borderRadius:
                    BorderRadius.circular(AppConstants.fieldRadius)),
          ),
          borderRadius: BorderRadius.circular(AppConstants.fieldRadius),
          items: const ['WPA', 'WEP', 'None']
              .map((s) => DropdownMenuItem(value: s, child: Text(s)))
              .toList(),
          onChanged: (v) {
            if (v == null) return;
            setState(() => _security = v);
            p.updateField('security', v);
          },
        ),
      ],
    );
  }
}

// ── Location ──────────────────────────────────────────────────────────────────
class _LocationForm extends StatelessWidget {
  final QrProvider provider;
  const _LocationForm({required this.provider});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionHeader('📍', 'GPS Location'),
        const SizedBox(height: 16),
        TextFormField(
          initialValue: provider.formData['latitude'],
          onChanged: (v) => provider.updateField('latitude', v),
          keyboardType: const TextInputType.numberWithOptions(
              decimal: true, signed: true),
          decoration: InputDecoration(
            labelText: 'Latitude *',
            hintText: '37.7749',
            prefixIcon: const Icon(Icons.explore_outlined, size: 20),
            border: OutlineInputBorder(
                borderRadius:
                    BorderRadius.circular(AppConstants.fieldRadius)),
          ),
        ),
        const SizedBox(height: AppConstants.elementSpacing),
        TextFormField(
          initialValue: provider.formData['longitude'],
          onChanged: (v) => provider.updateField('longitude', v),
          keyboardType: const TextInputType.numberWithOptions(
              decimal: true, signed: true),
          decoration: InputDecoration(
            labelText: 'Longitude *',
            hintText: '-122.4194',
            prefixIcon: const Icon(Icons.explore_outlined, size: 20),
            border: OutlineInputBorder(
                borderRadius:
                    BorderRadius.circular(AppConstants.fieldRadius)),
          ),
        ),
      ],
    );
  }
}
