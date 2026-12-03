import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../catalog/domain/catalog_providers.dart';
import '../../catalog/domain/face_angle.dart';
import '../../catalog/domain/face_category.dart';
import '../data/photo_upload_service_impl.dart';
import '../domain/photo_upload_service.dart';

/// Floating action button that picks a photo from the user's device, asks for
/// category/angle/label metadata, compresses and saves it to the catalog.
class UploadFaceFab extends ConsumerStatefulWidget {
  const UploadFaceFab({super.key});

  @override
  ConsumerState<UploadFaceFab> createState() => _UploadFaceFabState();
}

class _UploadFaceFabState extends ConsumerState<UploadFaceFab> {
  bool _isUploading = false;

  Future<void> _handleUpload() async {
    if (_isUploading) {
      return;
    }
    setState(() => _isUploading = true);
    try {
      final uploadService = ref.read(photoUploadServiceProvider);
      final picked = await uploadService.pickFromGallery();
      if (picked == null || !mounted) {
        return;
      }

      setState(() => _isUploading = false);

      final metadata = await showModalBottomSheet<_UploadMetadata>(
        context: context,
        isScrollControlled: true,
        showDragHandle: true,
        builder: (context) => _UploadMetadataSheet(picked: picked),
      );
      if (metadata == null || !mounted) {
        return;
      }

      setState(() => _isUploading = true);

      final face = await uploadService.saveCompressedPhoto(
        photo: picked,
        category: metadata.category,
        angle: metadata.angle,
        label: metadata.label,
      );
      await ref.read(catalogFacesProvider.notifier).addUserFace(face);

      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Foto "${face.label}" añadida al catálogo')),
      );
    } on Object {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No se pudo subir la foto')),
      );
    } finally {
      if (mounted) {
        setState(() => _isUploading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return FloatingActionButton.extended(
      key: const Key('upload-face-fab'),
      onPressed: _isUploading ? null : _handleUpload,
      icon: _isUploading
          ? const SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : const Icon(Icons.add_a_photo_outlined),
      label: Text(_isUploading ? 'Subiendo…' : 'Subir foto'),
    );
  }
}

class _UploadMetadata {
  const _UploadMetadata({
    required this.label,
    required this.category,
    required this.angle,
  });

  final String label;
  final FaceCategory category;
  final FaceAngle angle;
}

class _UploadMetadataSheet extends StatefulWidget {
  const _UploadMetadataSheet({required this.picked});

  final PickedPhoto picked;

  @override
  State<_UploadMetadataSheet> createState() => _UploadMetadataSheetState();
}

class _UploadMetadataSheetState extends State<_UploadMetadataSheet> {
  late final TextEditingController _labelController;
  FaceCategory _category = FaceCategory.woman;
  FaceAngle _angle = FaceAngle.frontal;

  @override
  void initState() {
    super.initState();
    _labelController = TextEditingController(
      text: widget.picked.suggestedLabel,
    );
  }

  @override
  void dispose() {
    _labelController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 0, 20, bottomInset + 24),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Detalles de la foto', style: textTheme.titleLarge),
            const SizedBox(height: 16),
            TextField(
              key: const Key('upload-label-field'),
              controller: _labelController,
              decoration: const InputDecoration(
                labelText: 'Etiqueta',
                border: OutlineInputBorder(),
              ),
              textInputAction: TextInputAction.done,
            ),
            const SizedBox(height: 16),
            Text('Categoría', style: textTheme.labelLarge),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [
                for (final category in FaceCategory.values)
                  ChoiceChip(
                    label: Text(category.label),
                    selected: _category == category,
                    onSelected: (_) => setState(() => _category = category),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            Text('Ángulo', style: textTheme.labelLarge),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [
                for (final angle in FaceAngle.values)
                  ChoiceChip(
                    label: Text(angle.label),
                    selected: _angle == angle,
                    onSelected: (_) => setState(() => _angle = angle),
                  ),
              ],
            ),
            const SizedBox(height: 24),
            FilledButton(
              key: const Key('confirm-upload-button'),
              onPressed: () => Navigator.of(context).pop(
                _UploadMetadata(
                  label: _labelController.text,
                  category: _category,
                  angle: _angle,
                ),
              ),
              child: const Text('Guardar en el catálogo'),
            ),
          ],
        ),
      ),
    );
  }
}
