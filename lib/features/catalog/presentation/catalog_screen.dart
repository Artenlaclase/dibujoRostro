import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/routes.dart';
import '../domain/catalog_providers.dart';
import 'catalog_filter_bar.dart';
import 'face_card.dart';

/// Filterable grid of reference faces (seed + user-uploaded).
class CatalogScreen extends ConsumerWidget {
  const CatalogScreen({
    this.floatingActionButton,
    super.key,
  });

  /// Optional upload FAB injected from the router composition root so
  /// `catalog` never imports `upload`.
  final Widget? floatingActionButton;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final faces = ref.watch(filteredCatalogFacesProvider);
    final filter = ref.watch(catalogFilterProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Atelier Loomis'),
        actions: [
          if (filter.hasActiveFilters)
            TextButton.icon(
              key: const Key('clear-filters-action'),
              onPressed: () =>
                  ref.read(catalogFilterProvider.notifier).clear(),
              icon: const Icon(Icons.filter_alt_off_outlined),
              label: const Text('Limpiar'),
            ),
          IconButton(
            key: const Key('open-gallery-button'),
            tooltip: 'Galería de prácticas',
            onPressed: () => context.push(Routes.gallery),
            icon: const Icon(Icons.photo_library_outlined),
          ),
        ],
      ),
      floatingActionButton: floatingActionButton,
      body: Column(
        children: [
          const CatalogFilterBar(),
          Expanded(
            child: faces.isEmpty
                ? _EmptyCatalogView(
                    hasFilters: filter.hasActiveFilters,
                    onClearFilters: () =>
                        ref.read(catalogFilterProvider.notifier).clear(),
                  )
                : GridView.builder(
                    key: const Key('catalog-grid'),
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
                    gridDelegate:
                        const SliverGridDelegateWithMaxCrossAxisExtent(
                          maxCrossAxisExtent: 220,
                          childAspectRatio: 0.75,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                        ),
                    itemCount: faces.length,
                    itemBuilder: (context, index) {
                      final face = faces[index];
                      return FaceCard(
                        face: face,
                        onTap: () => context.push(Routes.editor(face.id)),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class _EmptyCatalogView extends StatelessWidget {
  const _EmptyCatalogView({
    required this.hasFilters,
    required this.onClearFilters,
  });

  final bool hasFilters;
  final VoidCallback onClearFilters;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.search_off_outlined,
              size: 56,
              color: theme.colorScheme.onSurfaceVariant,
            ),
            const SizedBox(height: 12),
            Text(
              hasFilters
                  ? 'No hay rostros con estos filtros'
                  : 'El catálogo está vacío',
              style: theme.textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
            if (hasFilters) ...[
              const SizedBox(height: 16),
              FilledButton.tonal(
                key: const Key('empty-clear-filters'),
                onPressed: onClearFilters,
                child: const Text('Ver todos los rostros'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
