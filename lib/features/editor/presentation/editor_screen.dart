import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/widgets/face_image.dart';
import '../../catalog/domain/catalog_providers.dart';

/// Loomis editor. Phase 1 shows the selected face; guide & drawing arrive in
/// Phase 2.
class EditorScreen extends ConsumerWidget {
  const EditorScreen({required this.faceId, super.key});

  final String faceId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final face = ref.watch(faceByIdProvider(faceId));

    return Scaffold(
      appBar: AppBar(title: Text(face?.label ?? 'Editor Loomis')),
      body: Center(
        child: face == null
            ? Text(
                'Rostro no encontrado: $faceId',
                key: const Key('editor-face-id'),
                style: Theme.of(context).textTheme.titleLarge,
              )
            : Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child: AspectRatio(
                          aspectRatio: 3 / 4,
                          child: FaceImage(
                            imageUrl: face.imageUrl,
                            localPath: face.localPath,
                            semanticLabel: face.label,
                          ),
                        ),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                    child: Text(
                      '${face.category.label} · ${face.angle.label}',
                      key: const Key('editor-face-id'),
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}
