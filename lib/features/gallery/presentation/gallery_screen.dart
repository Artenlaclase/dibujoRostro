import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/routes.dart';
import '../../../core/widgets/face_image.dart';
import '../domain/gallery_providers.dart';
import '../domain/practice.dart';

String _formatPracticeDate(DateTime date) {
  String two(int n) => n.toString().padLeft(2, '0');
  return '${two(date.day)}/${two(date.month)}/${date.year} '
      '${two(date.hour)}:${two(date.minute)}';
}

/// Grid of locally saved practice compositions with full-screen zoomable
/// inspection and deletion.
class GalleryScreen extends ConsumerWidget {
  const GalleryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final practices = ref.watch(practiceListProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Galería de prácticas')),
      body: practices.isEmpty
          ? const _EmptyGalleryView()
          : GridView.builder(
              key: const Key('gallery-grid'),
              padding: const EdgeInsets.all(16),
              gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 220,
                childAspectRatio: 0.75,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
              ),
              itemCount: practices.length,
              itemBuilder: (context, index) {
                final practice = practices[index];
                return _PracticeCard(
                  practice: practice,
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) =>
                          _PracticeFullScreenViewer(practice: practice),
                    ),
                  ),
                );
              },
            ),
    );
  }
}

class _EmptyGalleryView extends StatelessWidget {
  const _EmptyGalleryView();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      key: const Key('gallery-empty-state'),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.photo_library_outlined,
              size: 64,
              color: theme.colorScheme.onSurfaceVariant,
            ),
            const SizedBox(height: 16),
            Text(
              'Aún no tenés prácticas guardadas',
              style: theme.textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'Exportá un dibujo desde el editor para verlo aquí.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              key: const Key('gallery-go-to-catalog'),
              onPressed: () {
                final router = GoRouter.maybeOf(context);
                if (router != null) {
                  router.go(Routes.catalog);
                } else {
                  Navigator.of(context).maybePop();
                }
              },
              icon: const Icon(Icons.draw_outlined),
              label: const Text('Ir al catálogo a dibujar'),
            ),
          ],
        ),
      ),
    );
  }
}

class _PracticeCard extends ConsumerWidget {
  const _PracticeCard({
    required this.practice,
    required this.onTap,
  });

  final Practice practice;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textTheme = Theme.of(context).textTheme;
    final bytesAsync = ref.watch(practiceImageBytesProvider(practice));

    return Card(
      key: Key('practice-card-${practice.id}'),
      child: InkWell(
        onTap: onTap,
        child: Stack(
          fit: StackFit.expand,
          children: [
            bytesAsync.when(
              data: (bytes) {
                if (bytes == null || bytes.isEmpty) {
                  return SvgPicture.asset(
                    FaceImage.placeholderAsset,
                    fit: BoxFit.cover,
                  );
                }
                return Image.memory(
                  bytes,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => SvgPicture.asset(
                    FaceImage.placeholderAsset,
                    fit: BoxFit.cover,
                  ),
                );
              },
              loading: () => const Center(
                child: SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              ),
              error: (_, _) => SvgPicture.asset(
                FaceImage.placeholderAsset,
                fit: BoxFit.cover,
              ),
            ),
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  stops: [0.45, 1.0],
                  colors: [Colors.transparent, Color(0xCC000000)],
                ),
              ),
            ),
            Positioned(
              left: 10,
              right: 10,
              bottom: 10,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    practice.faceLabel,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.titleSmall?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    _formatPracticeDate(practice.createdAt),
                    style: textTheme.labelSmall?.copyWith(
                      color: Colors.white70,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PracticeFullScreenViewer extends ConsumerWidget {
  const _PracticeFullScreenViewer({required this.practice});

  final Practice practice;

  Future<void> _confirmAndDelete(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Eliminar práctica'),
        content: Text(
          '¿Seguro que querés eliminar "${practice.faceLabel}" de la galería?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            key: const Key('confirm-delete-practice'),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );

    if (confirmed != true || !context.mounted) {
      return;
    }

    await ref.read(practiceListProvider.notifier).deletePractice(practice.id);
    if (context.mounted) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bytesAsync = ref.watch(practiceImageBytesProvider(practice));

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(practice.faceLabel, style: const TextStyle(fontSize: 16)),
            Text(
              _formatPracticeDate(practice.createdAt),
              style: Theme.of(context).textTheme.labelSmall,
            ),
          ],
        ),
        actions: [
          IconButton(
            key: const Key('delete-practice-button'),
            tooltip: 'Eliminar práctica',
            onPressed: () => _confirmAndDelete(context, ref),
            icon: const Icon(Icons.delete_outline),
          ),
        ],
      ),
      body: Center(
        child: InteractiveViewer(
          key: const Key('practice-fullscreen-viewer'),
          maxScale: 4.0,
          child: bytesAsync.when(
            data: (bytes) {
              if (bytes == null || bytes.isEmpty) {
                return SvgPicture.asset(FaceImage.placeholderAsset);
              }
              return Image.memory(
                bytes,
                fit: BoxFit.contain,
                errorBuilder: (_, _, _) =>
                    SvgPicture.asset(FaceImage.placeholderAsset),
              );
            },
            loading: () => const CircularProgressIndicator(),
            error: (_, _) => SvgPicture.asset(FaceImage.placeholderAsset),
          ),
        ),
      ),
    );
  }
}
