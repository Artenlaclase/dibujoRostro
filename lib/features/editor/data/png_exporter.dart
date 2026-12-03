import 'dart:typed_data';

import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'png_exporter_web.dart'
    if (dart.library.io) 'png_exporter_io.dart'
    as impl;

part 'png_exporter.g.dart';

/// Contract for exporting a rendered PNG composition to the user's device.
abstract interface class PngExporter {
  /// Saves or downloads [bytes] as [filename] and returns a user-facing
  /// location description (e.g. file path on mobile or filename on web).
  Future<String> exportPng({
    required Uint8List bytes,
    required String filename,
  });
}

@Riverpod(keepAlive: true)
PngExporter pngExporter(Ref ref) => impl.createPngExporter();
