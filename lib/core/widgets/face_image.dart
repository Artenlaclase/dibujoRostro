import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../storage/storage_providers.dart';

/// Displays either a locally stored user photo or a cached network image,
/// falling back to the local Loomis SVG placeholder on load error.
class FaceImage extends ConsumerWidget {
  const FaceImage({
    this.imageUrl,
    this.localPath,
    this.fit = BoxFit.cover,
    this.semanticLabel,
    super.key,
  });

  static const String placeholderAsset =
      'assets/placeholders/face_placeholder.svg';

  final String? imageUrl;
  final String? localPath;
  final BoxFit fit;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (localPath != null && localPath!.isNotEmpty) {
      final bytesAsync = ref.watch(localPhotoBytesProvider(localPath!));
      return bytesAsync.when(
        data: (bytes) {
          if (bytes == null || bytes.isEmpty) {
            return _Placeholder(fit: fit, semanticLabel: semanticLabel);
          }
          return Image.memory(
            bytes,
            fit: fit,
            semanticLabel: semanticLabel,
            errorBuilder: (context, error, stackTrace) =>
                _Placeholder(fit: fit, semanticLabel: semanticLabel),
          );
        },
        loading: () => const _LoadingBox(),
        error: (error, stackTrace) =>
            _Placeholder(fit: fit, semanticLabel: semanticLabel),
      );
    }

    if (imageUrl != null && imageUrl!.isNotEmpty) {
      return CachedNetworkImage(
        imageUrl: imageUrl!,
        fit: fit,
        placeholder: (context, url) => const _LoadingBox(),
        errorWidget: (context, url, error) =>
            _Placeholder(fit: fit, semanticLabel: semanticLabel),
      );
    }

    return _Placeholder(fit: fit, semanticLabel: semanticLabel);
  }
}

class _LoadingBox extends StatelessWidget {
  const _LoadingBox();

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      child: const Center(
        child: SizedBox(
          width: 24,
          height: 24,
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
      ),
    );
  }
}

class _Placeholder extends StatelessWidget {
  const _Placeholder({required this.fit, this.semanticLabel});

  final BoxFit fit;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    return SvgPicture.asset(
      FaceImage.placeholderAsset,
      fit: fit,
      semanticsLabel: semanticLabel ?? 'Imagen no disponible',
    );
  }
}
