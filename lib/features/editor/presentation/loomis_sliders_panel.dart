import 'package:flutter/material.dart';

import '../domain/loomis_guide.dart';

/// Simplified Loomis guide controls: Auto-Fit action, opacity slider, stroke
/// width slider, collapsible "Ajuste Fino" geometric sliders, and reset.
class LoomisSlidersPanel extends StatelessWidget {
  const LoomisSlidersPanel({
    required this.guide,
    required this.guideOpacity,
    required this.guideStrokeWidth,
    required this.isAutoFitSupported,
    required this.isAutoFitting,
    required this.onAutoFit,
    required this.onGuideChanged,
    required this.onOpacityChanged,
    required this.onStrokeWidthChanged,
    required this.onReset,
    this.autoFitDisabledReason,
    super.key,
  });

  final LoomisGuide guide;
  final double guideOpacity;
  final double guideStrokeWidth;
  final bool isAutoFitSupported;
  final bool isAutoFitting;
  final String? autoFitDisabledReason;
  final VoidCallback onAutoFit;
  final ValueChanged<LoomisGuide> onGuideChanged;
  final ValueChanged<double> onOpacityChanged;
  final ValueChanged<double> onStrokeWidthChanged;
  final VoidCallback onReset;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Text(
                'Guía Loomis · ${guide.viewType.label}',
                key: const Key('loomis-view-type-label'),
                style: textTheme.titleSmall,
              ),
              const Spacer(),
              TextButton.icon(
                key: const Key('reset-guide-button'),
                onPressed: isAutoFitting ? null : onReset,
                icon: const Icon(Icons.restart_alt, size: 18),
                label: const Text('Restablecer'),
              ),
            ],
          ),
          const SizedBox(height: 8),
          FilledButton.icon(
            key: const Key('auto-fit-button'),
            onPressed: (isAutoFitSupported && !isAutoFitting)
                ? onAutoFit
                : null,
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(48),
            ),
            icon: isAutoFitting
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.auto_fix_high),
            label: Text(
              isAutoFitting ? 'Analizando rostro…' : '✨ Auto-Ajustar guía',
            ),
          ),
          if (!isAutoFitSupported) ...[
            const SizedBox(height: 8),
            Container(
              key: const Key('auto-fit-unsupported-notice'),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.info_outline,
                    size: 16,
                    color: colorScheme.onSurfaceVariant,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      autoFitDisabledReason ??
                          'Detección automática no disponible en esta '
                              'plataforma. Ajustá la guía manualmente.',
                      style: textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 12),
          _GuideSliderRow(
            sliderKey: const Key('slider-guide-opacity'),
            label: 'Opacidad',
            value: guideOpacity,
            min: 0.0,
            max: 1.0,
            valueText: '${(guideOpacity * 100).round()}%',
            onChanged: onOpacityChanged,
          ),
          _GuideSliderRow(
            sliderKey: const Key('slider-guide-stroke-width'),
            label: 'Grosor',
            value: guideStrokeWidth,
            min: 1.0,
            max: 5.0,
            valueText: '${guideStrokeWidth.toStringAsFixed(1)} px',
            onChanged: onStrokeWidthChanged,
          ),
          ExpansionTile(
            key: const Key('fine-tune-expansion'),
            tilePadding: EdgeInsets.zero,
            childrenPadding: const EdgeInsets.only(bottom: 4),
            shape: const Border(),
            collapsedShape: const Border(),
            leading: Icon(
              Icons.tune,
              size: 18,
              color: colorScheme.onSurfaceVariant,
            ),
            title: Text(
              'Ajuste Fino',
              style: textTheme.labelLarge?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
            children: [
              _GuideSliderRow(
                sliderKey: const Key('slider-radius'),
                label: 'Radio',
                value: guide.radius,
                min: 0.10,
                max: 0.45,
                valueText: '${(guide.radius * 100).round()}%',
                onChanged: (v) => onGuideChanged(guide.copyWith(radius: v)),
              ),
              _GuideSliderRow(
                sliderKey: const Key('slider-tilt'),
                label: 'Inclinación',
                value: guide.tiltDeg,
                min: -45.0,
                max: 45.0,
                valueText: '${guide.tiltDeg.round()}°',
                onChanged: (v) => onGuideChanged(guide.copyWith(tiltDeg: v)),
              ),
              _GuideSliderRow(
                sliderKey: const Key('slider-eye-line'),
                label: 'Ojos',
                value: guide.eyeLineFactor,
                min: 0.0,
                max: 0.45,
                valueText: guide.eyeLineFactor.toStringAsFixed(2),
                onChanged: (v) =>
                    onGuideChanged(guide.copyWith(eyeLineFactor: v)),
              ),
              _GuideSliderRow(
                sliderKey: const Key('slider-nose-line'),
                label: 'Nariz',
                value: guide.noseLineFactor,
                min: 0.35,
                max: 0.95,
                valueText: guide.noseLineFactor.toStringAsFixed(2),
                onChanged: (v) =>
                    onGuideChanged(guide.copyWith(noseLineFactor: v)),
              ),
              _GuideSliderRow(
                sliderKey: const Key('slider-chin-line'),
                label: 'Mentón',
                value: guide.chinLineFactor,
                min: 0.95,
                max: 1.80,
                valueText: guide.chinLineFactor.toStringAsFixed(2),
                onChanged: (v) =>
                    onGuideChanged(guide.copyWith(chinLineFactor: v)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _GuideSliderRow extends StatelessWidget {
  const _GuideSliderRow({
    required this.sliderKey,
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.valueText,
    required this.onChanged,
  });

  final Key sliderKey;
  final String label;
  final double value;
  final double min;
  final double max;
  final String valueText;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Row(
      children: [
        SizedBox(
          width: 72,
          child: Text(label, style: textTheme.bodySmall),
        ),
        Expanded(
          child: Slider(
            key: sliderKey,
            value: value.clamp(min, max),
            min: min,
            max: max,
            label: valueText,
            onChanged: onChanged,
          ),
        ),
        SizedBox(
          width: 48,
          child: Text(
            valueText,
            textAlign: TextAlign.end,
            style: textTheme.labelSmall,
          ),
        ),
      ],
    );
  }
}
