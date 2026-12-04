import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:cross_file/cross_file.dart';

import '../../catalog/domain/face_reference.dart';
import 'face_image_resolver.dart';

FaceImageResolver createFaceImageResolver() => _IoFaceImageResolver();

class _IoFaceImageResolver implements FaceImageResolver {
  @override
  Future<ResolvedFaceImage?> resolve(FaceReference face) async {
    File? targetFile;
    Uint8List? bytes;

    if (face.localPath != null && face.localPath!.isNotEmpty) {
      final candidate = File(face.localPath!);
      if (candidate.existsSync()) {
        targetFile = candidate;
        bytes = await candidate.readAsBytes();
      }
    } else if (face.imageUrl != null && face.imageUrl!.isNotEmpty) {
      final safeId = face.id.replaceAll(RegExp(r'[^a-zA-Z0-9_-]'), '_');
      final cachedFile = File(
        '${Directory.systemTemp.path}${Platform.pathSeparator}'
        'atelier_autofit_$safeId.jpg',
      );
      if (cachedFile.existsSync() && cachedFile.lengthSync() > 0) {
        targetFile = cachedFile;
        bytes = await cachedFile.readAsBytes();
      } else {
        bytes = await _downloadBytes(Uri.parse(face.imageUrl!));
        if (bytes != null && bytes.isNotEmpty) {
          await cachedFile.writeAsBytes(bytes, flush: true);
          targetFile = cachedFile;
        }
      }
    }

    if (targetFile == null || bytes == null || bytes.isEmpty) {
      return null;
    }

    final size = await _decodeImageSize(bytes);
    if (size == null) {
      return null;
    }

    return ResolvedFaceImage(
      file: XFile(targetFile.path),
      imageSize: size,
    );
  }

  Future<Uint8List?> _downloadBytes(Uri uri) async {
    final client = HttpClient();
    try {
      final request = await client.getUrl(uri);
      final response = await request.close();
      if (response.statusCode != HttpStatus.ok) {
        return null;
      }
      final builder = BytesBuilder(copy: false);
      await for (final chunk in response) {
        builder.add(chunk);
      }
      return builder.takeBytes();
    } on Object {
      return null;
    } finally {
      client.close(force: true);
    }
  }

  Future<ui.Size?> _decodeImageSize(Uint8List bytes) async {
    try {
      final codec = await ui.instantiateImageCodec(bytes);
      final frame = await codec.getNextFrame();
      final image = frame.image;
      final size = ui.Size(image.width.toDouble(), image.height.toDouble());
      image.dispose();
      codec.dispose();
      return size;
    } on Object {
      return null;
    }
  }
}
