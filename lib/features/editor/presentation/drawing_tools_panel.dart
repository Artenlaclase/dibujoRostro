import 'package:flutter/material.dart';

/// Named preset swatch in the Atelier drawing palette.
class DrawingColorPreset {
  const DrawingColorPreset({
    required this.id,
    required this.label,
    required this.colorValue,
  });

  final String id;
  final String label;
  final int colorValue;
}

/// Named brush size preset.
class DrawingWidthPreset {
  const DrawingWidthPreset({
    required this.id,
    required this.label,
    required this.width,
  });

  final String id;
  final String label;
  final double width;
}

/// The 5 predefined traditional drawing colors.
const List<DrawingColorPreset> kDrawingColorPresets = [
  DrawingColorPreset(id: 'chalk', label: 'Tiza blanca', colorValue: 0xFFFFFFFF),
  DrawingColorPreset(
    id: 'graphite',
    label: 'Grafito oscuro',
    colorValue: 0xFF1A1A1A,
  ),
  DrawingColorPreset(
    id: 'sanguine',
    label: 'Sanguina',
    colorValue: 0xFF8C3A2B,
  ),
  DrawingColorPreset(id: 'sepia', label: 'Sepia', colorValue: 0xFF7A5C2E),
  DrawingColorPreset(
    id: 'cobalt',
    label: 'Azul construcción',
    colorValue: 0xFF2E6DA4,
  ),
];

/// The 3 predefined base stroke widths.
const List<DrawingWidthPreset> kDrawingWidthPresets = [
  DrawingWidthPreset(id: 'fine', label: 'Fino', width: 1.5),
  DrawingWidthPreset(id: 'medium', label: 'Medio', width: 3.0),
  DrawingWidthPreset(id: 'thick', label: 'Grueso', width: 6.0),
];

/// Color palette and base stroke-width selector shown only in Draw mode.
class DrawingToolsPanel extends StatelessWidget {
  const DrawingToolsPanel({
    required this.selectedColorValue,
    required this.selectedStrokeWidth,
    required this.onColorSelected,
    required this.onStrokeWidthSelected,
    super.key,
  });

  final int selectedColorValue;
  final double selectedStrokeWidth;
  final ValueChanged<int> onColorSelected;
  final ValueChanged<double> onStrokeWidthSelected;

  double _nearestPresetWidth(double width) {
    var best = kDrawingWidthPresets.first.width;
    var bestDiff = (width - best).abs();
    for (final preset in kDrawingWidthPresets.skip(1)) {
      final diff = (width - preset.width).abs();
      if (diff < bestDiff) {
        best = preset.width;
        bestDiff = diff;
      }
    }
    return best;
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final selectedWidth = _nearestPresetWidth(selectedStrokeWidth);

    return Padding(
      key: const Key('drawing-tools-panel'),
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Color de trazo', style: textTheme.titleSmall),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              for (final preset in kDrawingColorPresets)
                _ColorSwatchButton(
                  preset: preset,
                  isSelected: selectedColorValue == preset.colorValue,
                  ringColor: colorScheme.primary,
                  outlineColor: colorScheme.outlineVariant,
                  onTap: () => onColorSelected(preset.colorValue),
                ),
            ],
          ),
          const SizedBox(height: 14),
          Text('Grosor de trazo', style: textTheme.titleSmall),
          const SizedBox(height: 8),
          SegmentedButton<double>(
            key: const Key('stroke-width-selector'),
            segments: [
              for (final preset in kDrawingWidthPresets)
                ButtonSegment<double>(
                  value: preset.width,
                  label: Text(
                    preset.label,
                    key: Key('stroke-width-${preset.id}'),
                  ),
                ),
            ],
            selected: {selectedWidth},
            onSelectionChanged: (selection) =>
                onStrokeWidthSelected(selection.first),
          ),
        ],
      ),
    );
  }
}

class _ColorSwatchButton extends StatelessWidget {
  const _ColorSwatchButton({
    required this.preset,
    required this.isSelected,
    required this.ringColor,
    required this.outlineColor,
    required this.onTap,
  });

  final DrawingColorPreset preset;
  final bool isSelected;
  final Color ringColor;
  final Color outlineColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: preset.label,
      button: true,
      selected: isSelected,
      child: Tooltip(
        message: preset.label,
        child: InkWell(
          key: Key('palette-color-${preset.id}'),
          onTap: onTap,
          customBorder: const CircleBorder(),
          child: SizedBox(
            width: 48,
            height: 48,
            child: Center(
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                width: isSelected ? 36 : 30,
                height: isSelected ? 36 : 30,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Color(preset.colorValue),
                  border: Border.all(
                    color: isSelected ? ringColor : outlineColor,
                    width: isSelected ? 3.0 : 1.5,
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
