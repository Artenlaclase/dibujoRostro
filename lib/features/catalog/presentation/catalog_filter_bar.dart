import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/catalog_providers.dart';
import '../domain/face_angle.dart';
import '../domain/face_category.dart';

/// Filter bar with [ChoiceChip] rows for category and head angle.
class CatalogFilterBar extends ConsumerWidget {
  const CatalogFilterBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filter = ref.watch(catalogFilterProvider);
    final notifier = ref.read(catalogFilterProvider.notifier);

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                ChoiceChip(
                  key: const Key('filter-category-all'),
                  label: const Text('Todos'),
                  selected: filter.category == null,
                  onSelected: (_) => notifier.setCategory(null),
                ),
                for (final category in FaceCategory.values) ...[
                  const SizedBox(width: 8),
                  ChoiceChip(
                    key: Key('filter-category-${category.name}'),
                    label: Text(category.label),
                    selected: filter.category == category,
                    onSelected: (selected) =>
                        notifier.setCategory(selected ? category : null),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 8),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                ChoiceChip(
                  key: const Key('filter-angle-all'),
                  label: const Text('Todos los ángulos'),
                  selected: filter.angle == null,
                  onSelected: (_) => notifier.setAngle(null),
                ),
                for (final angle in FaceAngle.values) ...[
                  const SizedBox(width: 8),
                  ChoiceChip(
                    key: Key('filter-angle-${angle.name}'),
                    label: Text(angle.label),
                    selected: filter.angle == angle,
                    onSelected: (selected) =>
                        notifier.setAngle(selected ? angle : null),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
