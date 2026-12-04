import 'package:flutter/material.dart';

/// Key used in `SharedPreferences` to remember whether the student already saw
/// the first-time editor tutorial.
const String kEditorOnboardingSeenPrefKey = 'editor_onboarding_seen';

/// Quick 3-step tutorial dialog shown on first visit to `EditorScreen` and
/// reopenable from the AppBar help (`?`) button.
class EditorOnboardingDialog extends StatelessWidget {
  const EditorOnboardingDialog({super.key});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return AlertDialog(
      key: const Key('editor-onboarding-dialog'),
      title: const Row(
        children: [
          Icon(Icons.auto_stories_outlined),
          SizedBox(width: 10),
          Expanded(child: Text('Cómo usar el editor')),
        ],
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _OnboardingStepRow(
              stepNumber: '1',
              icon: Icons.auto_fix_high,
              text:
                  'Mové la guía o usá Auto-Ajustar para alinearla al rostro.',
              accentColor: colorScheme.primary,
              textStyle: textTheme.bodyMedium,
            ),
            const SizedBox(height: 14),
            _OnboardingStepRow(
              stepNumber: '2',
              icon: Icons.visibility_outlined,
              text:
                  'Bajá la opacidad de la guía o usá el Modo Fantasma para '
                  'dibujar encima.',
              accentColor: colorScheme.primary,
              textStyle: textTheme.bodyMedium,
            ),
            const SizedBox(height: 14),
            _OnboardingStepRow(
              stepNumber: '3',
              icon: Icons.pinch_outlined,
              text: 'Usá dos dedos para hacer zoom y dibujar detalles.',
              accentColor: colorScheme.primary,
              textStyle: textTheme.bodyMedium,
            ),
          ],
        ),
      ),
      actions: [
        FilledButton(
          key: const Key('onboarding-dismiss-button'),
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('¡Entendido!'),
        ),
      ],
    );
  }
}

class _OnboardingStepRow extends StatelessWidget {
  const _OnboardingStepRow({
    required this.stepNumber,
    required this.icon,
    required this.text,
    required this.accentColor,
    required this.textStyle,
  });

  final String stepNumber;
  final IconData icon;
  final String text;
  final Color accentColor;
  final TextStyle? textStyle;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CircleAvatar(
          radius: 14,
          backgroundColor: accentColor.withValues(alpha: 0.2),
          child: Text(
            stepNumber,
            style: TextStyle(
              color: accentColor,
              fontWeight: FontWeight.bold,
              fontSize: 13,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Icon(icon, size: 20, color: accentColor),
        const SizedBox(width: 8),
        Expanded(child: Text(text, style: textStyle)),
      ],
    );
  }
}
