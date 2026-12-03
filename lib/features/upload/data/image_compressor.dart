import 'dart:typed_data';

import 'package:flutter_image_compress/flutter_image_compress.dart';

/// Compresses raw image bytes to a maximum dimension of 1280 px at ~80% JPEG
/// quality. Falls back to the original bytes on platforms where native
/// compression is unavailable (e.g. desktop tests).
class ImageCompressor {
  const ImageCompressor({
    this.maxDimension = 1280,
    this.quality = 80,
  });

  final int maxDimension;
  final int quality;

  Future<Uint8List> compress(Uint8List input) async {
    if (input.isEmpty) {
      return input;
    }
    try {
      final compressed = await FlutterImageCompress.compressWithList(
        input,
        minWidth: maxDimension,
        minHeight: maxDimension,
        quality: quality,
      );
      if (compressed.isNotEmpty) {
        return compressed;
      }
      return input;
    } on Object {
      return input;
    }
  }
}
