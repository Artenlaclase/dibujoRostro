import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/routes.dart';

/// Face catalog. Phase 0 placeholder; the filterable grid arrives in Phase 1.
class CatalogScreen extends StatelessWidget {
  const CatalogScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Atelier Loomis')),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.face_retouching_natural,
              size: 72,
              color: Theme.of(context).colorScheme.primary,
            ),
            const SizedBox(height: 16),
            Text('Catálogo de rostros', style: textTheme.headlineSmall),
            const SizedBox(height: 8),
            Text('Próximamente: grilla filtrable', style: textTheme.bodyMedium),
            const SizedBox(height: 24),
            FilledButton.icon(
              key: const Key('open-demo-editor'),
              onPressed: () => context.push(Routes.editor('demo')),
              icon: const Icon(Icons.draw_outlined),
              label: const Text('Abrir editor demo'),
            ),
          ],
        ),
      ),
    );
  }
}
