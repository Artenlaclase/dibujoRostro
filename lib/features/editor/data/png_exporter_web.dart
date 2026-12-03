import 'dart:js_interop';
import 'dart:typed_data';

import 'package:web/web.dart' as web;

import 'png_exporter.dart';

PngExporter createPngExporter() => _WebPngExporter();

class _WebPngExporter implements PngExporter {
  @override
  Future<String> exportPng({
    required Uint8List bytes,
    required String filename,
  }) async {
    final blob = web.Blob(
      <JSUint8Array>[bytes.toJS].toJS,
      web.BlobPropertyBag(type: 'image/png'),
    );
    final url = web.URL.createObjectURL(blob);
    final anchor = web.HTMLAnchorElement()
      ..href = url
      ..download = filename;
    anchor.click();
    web.URL.revokeObjectURL(url);
    return filename;
  }
}
