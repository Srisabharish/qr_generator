import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_colorpicker/flutter_colorpicker.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';

import '../../core/constants/app_constants.dart';
import '../../domain/entities/qr_input_type.dart';
import '../providers/qr_provider.dart';
import '../widgets/input_type_form.dart';
import 'qr_result_screen.dart';

class HomeScreen extends StatefulWidget {
  final VoidCallback onToggleTheme;

  const HomeScreen({super.key, required this.onToggleTheme});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final ScrollController _chipScroll = ScrollController();

  @override
  void dispose() {
    _chipScroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('QR Generator'),
        actions: [
          IconButton(
            tooltip: 'Settings',
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => _showSettings(context),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(
          AppConstants.outerPadding,
          8,
          AppConstants.outerPadding,
          32,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _sectionLabel(context, 'Content Type'),
            const SizedBox(height: 8),
            _buildTypeChips(context),
            const SizedBox(height: AppConstants.sectionSpacing),
            _buildInputCard(context),
            const SizedBox(height: AppConstants.sectionSpacing),
            _buildCustomizationCard(context),
            const SizedBox(height: AppConstants.sectionSpacing),
            _buildErrorBanner(context),
            _buildGenerateButton(context),
          ],
        ),
      ),
    );
  }

  Widget _sectionLabel(BuildContext context, String text) => Text(
        text,
        style: Theme.of(context).textTheme.labelLarge?.copyWith(
              color: Theme.of(context).colorScheme.outline,
              letterSpacing: 0.6,
              fontWeight: FontWeight.w600,
            ),
      );

  Widget _buildTypeChips(BuildContext context) {
    return Consumer<QrProvider>(
      builder: (context, provider, _) {
        return SizedBox(
          height: 42,
          child: ListView.separated(
            controller: _chipScroll,
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            itemCount: QrInputType.values.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (context, i) {
              final type = QrInputType.values[i];
              final selected = provider.selectedType == type;
              return AnimatedContainer(
                duration: AppConstants.animDuration,
                curve: AppConstants.animCurve,
                child: GestureDetector(
                  onTap: () {
                    HapticFeedback.selectionClick();
                    provider.selectType(type);
                  },
                  child: AnimatedContainer(
                    duration: AppConstants.animDuration,
                    curve: AppConstants.animCurve,
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: selected ? AppConstants.primaryColor.withOpacity(0.15) : Colors.transparent,
                      borderRadius: BorderRadius.circular(AppConstants.chipRadius),
                      border: Border.all(
                        color: selected ? AppConstants.primaryColor : Theme.of(context).colorScheme.outline,
                        width: selected ? 1.5 : 1.0,
                      ),
                    ),
                    child: Text(
                      type.displayLabel,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: selected ? FontWeight.w700 : FontWeight.normal,
                        color: selected ? AppConstants.primaryColor : Theme.of(context).colorScheme.onSurface,
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildInputCard(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppConstants.surfaceDark : AppConstants.surfaceLight,
        borderRadius: BorderRadius.circular(AppConstants.borderRadius),
        boxShadow: isDark ? AppConstants.cardShadowDark : AppConstants.cardShadowLight,
      ),
      padding: const EdgeInsets.all(20),
      child: const InputTypeForm(),
    );
  }

  Widget _buildCustomizationCard(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppConstants.surfaceDark : AppConstants.surfaceLight,
        borderRadius: BorderRadius.circular(AppConstants.borderRadius),
        boxShadow: isDark ? AppConstants.cardShadowDark : AppConstants.cardShadowLight,
      ),
      child: Consumer<QrProvider>(
        builder: (context, provider, _) {
          return Theme(
            data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
            child: ExpansionTile(
              tilePadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
              childrenPadding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppConstants.borderRadius),
              ),
              collapsedShape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppConstants.borderRadius),
              ),
              leading: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppConstants.primaryColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.tune_rounded,
                    color: AppConstants.primaryColor, size: 20),
              ),
              title: const Text(
                'Customize',
                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
              ),
              subtitle: Text(
                'Color · Size · Logo',
                style: TextStyle(
                    fontSize: 12,
                    color: Theme.of(context).colorScheme.outline),
              ),
              children: [_buildCustomizationBody(context, provider)],
            ),
          );
        },
      ),
    );
  }

  Widget _buildCustomizationBody(BuildContext context, QrProvider provider) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Divider(color: Theme.of(context).colorScheme.outline.withOpacity(0.3)),
        const SizedBox(height: 12),
        Text('QR Colour',
            style: Theme.of(context).textTheme.labelMedium?.copyWith(fontWeight: FontWeight.w600)),
        const SizedBox(height: 8),
        Row(
          children: [
            GestureDetector(
              onTap: () => _showColorPicker(context, provider),
              child: Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: provider.options.foregroundColor,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                      color: Theme.of(context).colorScheme.outline.withOpacity(0.5)),
                  boxShadow: [
                    BoxShadow(
                      color: provider.options.foregroundColor.withOpacity(0.4),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 12),
            Text(
              '#${provider.options.foregroundColor.value.toRadixString(16).padLeft(8, '0').substring(2).toUpperCase()}',
              style: const TextStyle(
                fontFamily: 'monospace',
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(width: 12),
            OutlinedButton.icon(
              onPressed: () => _showColorPicker(context, provider),
              icon: const Icon(Icons.colorize_rounded, size: 16),
              label: const Text('Pick'),
              style: OutlinedButton.styleFrom(
                visualDensity: VisualDensity.compact,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10)),
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('QR Size',
                style: Theme.of(context)
                    .textTheme
                    .labelMedium
                    ?.copyWith(fontWeight: FontWeight.w600)),
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
              decoration: BoxDecoration(
                color: AppConstants.primaryColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                '${provider.options.size.round()} px',
                style: const TextStyle(
                  color: AppConstants.primaryColor,
                  fontWeight: FontWeight.w700,
                  fontSize: 12,
                ),
              ),
            ),
          ],
        ),
        Slider(
          value: provider.options.size,
          min: 200,
          max: 500,
          divisions: 30,
          onChanged: (v) =>
              provider.updateOptions(provider.options.copyWith(size: v)),
        ),
        const SizedBox(height: 12),
        Text('Centre Logo (optional)',
            style: Theme.of(context)
                .textTheme
                .labelMedium
                ?.copyWith(fontWeight: FontWeight.w600)),
        const SizedBox(height: 8),
        Row(
          children: [
            OutlinedButton.icon(
              onPressed: () => _pickLogo(context, provider),
              icon: const Icon(Icons.add_photo_alternate_outlined, size: 18),
              label: Text(provider.options.logoBytes != null
                  ? 'Change Logo'
                  : 'Upload Logo'),
              style: OutlinedButton.styleFrom(
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
            ),
            if (provider.options.logoBytes != null) ...[
              const SizedBox(width: 8),
              IconButton.outlined(
                onPressed: () => provider.updateOptions(
                    provider.options.copyWith(clearLogo: true)),
                icon: const Icon(Icons.close_rounded, size: 18),
                style: IconButton.styleFrom(
                  foregroundColor: Colors.red,
                  side: const BorderSide(color: Colors.red),
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }

  Widget _buildErrorBanner(BuildContext context) {
    return Consumer<QrProvider>(
      builder: (context, provider, _) {
        if (provider.error == null) return const SizedBox.shrink();
        return AnimatedSize(
          duration: AppConstants.animDuration,
          child: Container(
            margin: const EdgeInsets.only(bottom: AppConstants.sectionSpacing),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.red.withOpacity(0.1),
              borderRadius: BorderRadius.circular(AppConstants.borderRadius),
              border: Border.all(color: Colors.red.withOpacity(0.4)),
            ),
            child: Row(
              children: [
                const Icon(Icons.error_outline_rounded,
                    color: Colors.red, size: 20),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    provider.error!,
                    style: const TextStyle(color: Colors.red, fontSize: 13),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close_rounded,
                      color: Colors.red, size: 18),
                  onPressed: provider.clearError,
                  visualDensity: VisualDensity.compact,
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildGenerateButton(BuildContext context) {
    return Consumer<QrProvider>(
      builder: (context, provider, _) {
        return _PressableGradientButton(
          isLoading: provider.isLoading,
          onPressed: () => _onGenerate(context, provider),
        );
      },
    );
  }

  Future<void> _onGenerate(
      BuildContext context, QrProvider provider) async {
    HapticFeedback.mediumImpact();
    final success = await provider.generate();

    if (!context.mounted) return;

    if (success) {
      Navigator.push(
        context,
        PageRouteBuilder(
          transitionDuration: AppConstants.animDuration,
          pageBuilder: (_, __, ___) => const QrResultScreen(),
          transitionsBuilder: (_, anim, __, child) => SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(1.0, 0.0),
              end: Offset.zero,
            ).animate(CurvedAnimation(parent: anim, curve: Curves.easeInOut)),
            child: FadeTransition(opacity: anim, child: child),
          ),
        ),
      );
    }
  }

  void _showColorPicker(BuildContext context, QrProvider provider) {
    Color picked = provider.options.foregroundColor;

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Pick a colour'),
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppConstants.cardRadius)),
        content: SingleChildScrollView(
          child: ColorPicker(
            pickerColor: picked,
            onColorChanged: (c) => picked = c,
            enableAlpha: false,
            pickerAreaHeightPercent: 0.75,
            labelTypes: const [],
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel')),
          FilledButton(
            onPressed: () {
              provider.updateOptions(
                  provider.options.copyWith(foregroundColor: picked));
              Navigator.pop(ctx);
            },
            child: const Text('Apply'),
          ),
        ],
      ),
    );
  }

  Future<void> _pickLogo(BuildContext context, QrProvider provider) async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.gallery);
    
    if (image == null) return;
    
    try {
      final bytes = await image.readAsBytes();
      provider.updateOptions(provider.options.copyWith(logoBytes: bytes));
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Logo added!'), behavior: SnackBarBehavior.floating),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to load image: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }

  void _showSettings(BuildContext context) {
    showModalBottomSheet(
      context: context,
      useRootNavigator: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 36,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey.withOpacity(0.4),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 20),
            const Text('Settings',
                style: TextStyle(
                    fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            ListTile(
              leading: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppConstants.primaryColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.brightness_6_rounded,
                    color: AppConstants.primaryColor),
              ),
              title: const Text('Toggle Theme'),
              subtitle: const Text('Switch Light / Dark mode'),
              onTap: () {
                Navigator.pop(ctx);
                widget.onToggleTheme();
              },
            ),
            ListTile(
              leading: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppConstants.primaryColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.info_outline_rounded,
                    color: AppConstants.primaryColor),
              ),
              title: const Text('About'),
              subtitle: const Text('QR Generator v1.0.0'),
              onTap: () => Navigator.pop(ctx),
            ),
          ],
        ),
      ),
    );
  }
}

class _PressableGradientButton extends StatefulWidget {
  final bool isLoading;
  final VoidCallback onPressed;

  const _PressableGradientButton({
    required this.isLoading,
    required this.onPressed,
  });

  @override
  State<_PressableGradientButton> createState() =>
      _PressableGradientButtonState();
}

class _PressableGradientButtonState extends State<_PressableGradientButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 90));
    _scale = Tween<double>(begin: 1.0, end: 0.97).animate(_ctrl);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ScaleTransition(
      scale: _scale,
      child: GestureDetector(
        onTapDown:
            widget.isLoading ? null : (_) => _ctrl.forward(),
        onTapUp: widget.isLoading
            ? null
            : (_) {
                _ctrl.reverse();
                widget.onPressed();
              },
        onTapCancel: () => _ctrl.reverse(),
        child: Container(
          width: double.infinity,
          height: 54,
          decoration: BoxDecoration(
            gradient: widget.isLoading
                ? null
                : AppConstants.primaryGradient,
            color:
                widget.isLoading ? AppConstants.primaryColor.withOpacity(0.55) : null,
            borderRadius:
                BorderRadius.circular(AppConstants.buttonRadius),
            boxShadow:
                widget.isLoading ? [] : AppConstants.buttonShadow,
          ),
          child: Center(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 200),
              child: widget.isLoading
                  ? const SizedBox(
                      key: ValueKey('spinner'),
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                          color: Colors.white, strokeWidth: 2.5),
                    )
                  : const Row(
                      key: ValueKey('label'),
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.qr_code_2_rounded,
                            color: Colors.white, size: 22),
                        SizedBox(width: 8),
                        Text(
                          'Generate QR',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.4,
                          ),
                        ),
                      ],
                    ),
            ),
          ),
        ),
      ),
    );
  }
}
