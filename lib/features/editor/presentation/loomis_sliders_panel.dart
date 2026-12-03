import 'package:flutter/material.dart';

import '../domain/loomis_guide.dart';

/// Panel exposing the 6 adjustable sliders for [LoomisGuide].
class LoomisSlidersPanel extends StatelessWidget {
  const LoomisSlidersPanel({
    required this.guide,
    required this.onChanged,
    required this.onReset,
    super.key,
  });

  final LoomisGuide guide;
  final ValueChanged<LoomisGuide> onChanged;
  final VoidCallback onReset;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 8, 0),
          child: Row(
            children: [
              Text('Parámetros Loomis', style: textTheme.titleSmall),
              const Spacer(),
              TextButton.icon(
                key: const Key('reset-guide-button'),
                onPressed: onReset,
                icon: const Icon(Icons.restart_alt, size: 18),
                label: const Text('Restablecer'),
              ),
            ],
          ),
        ),
        _GuideSliderRow(
          sliderKey: const Key('slider-radius'),
          label: 'Radio',
          value: guide.radius,
          min: 0.10,
          max: 0.45,
          valueText: '${(guide.radius * 100).round()}%',
          onChanged: (v) => onChanged(guide.copyWith(radius: v)),
        ),
        _GuideSliderRow(
          sliderKey: const Key('slider-tilt'),
          label: 'Inclinación',
          value: guide.tiltDeg,
          min: -45,
          max: 45,
          valueText: '${guide.tiltDeg.round()}°',
          onChanged: (v) => onChanged(guide.copyWith(tiltDeg: v)),
        ),
        _GuideSliderRow(
          sliderKey: const Key('slider-eye-line'),
          label: 'Ojos',
          value: guide.eyeLineFactor,
          min: 0.05,
          max: 0.45,
          valueText: guide.eyeLineFactor.toStringAsFixed(2),
          onChanged: (v) => onChanged(guide.copyWith(eyeLineFactor: v)),
        ),
        _GuideSliderRow(
          sliderKey: const Key('slider-nose-line'),
          label: 'Nariz',
          value: guide.noseLineFactor,
          min: 0.35,
          max: 0.95,
          valueText: guide.noseLineFactor.toStringAsFixed(2),
          onChanged: (v) => onChanged(guide.copyWith(noseLineFactor: v)),
        ),
        _GuideSliderRow(
          sliderKey: const Key('slider-chin-line'),
          label: 'Mentón',
          value: guide.chinLineFactor,
          min: 0.95,
          max: 1.80,
          valueText: guide.chinLineFactor.toStringAsFixed(2),
          onChanged: (v) => onChanged(guide.copyWith(chinLineFactor: v)),
        ),
        _GuideSliderRow(
          sliderKey: const Key('slider-jaw-width'),
          label: 'Mandíbula',
          value: guide.jawWidthFactor,
          min: 0.45,
          max: 1.05,
          valueText: guide.jawWidthFactor.toStringAsFixed(2),
          onChanged: (v) => onChanged(guide.copyWith(jawWidthFactor: v)),
        ),
      ],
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

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          SizedBox(
            width: 82,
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
            width: 44,
            child: Text(
              valueText,
              textAlign: TextAlign.end,
              style: textTheme.labelSmall,
            ),
          ),
        ],
      ),
    );
  }
}
