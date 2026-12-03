import 'dart:io';
import 'dart:typed_data';

import 'package:path_provider/path_provider.dart';

import 'png_exporter.dart';

PngExporter createPngExporter() => _IoPngExporter();

class _IoPngExporter implements PngExporter {
  @override
  Future<String> exportPng({
    required Uint8List bytes,
    required String filename,
  }) async {
    final docsDir = await getApplicationDocumentsDirectory();
    final exportsDir = Directory(
      '${docsDir.path}${Platform.pathSeparator}exports',
    );
    if (!exportsDir.existsSync()) {
      await exportsDir.create(recursive: true);
    }
    final file = File('${exportsDir.path}${Platform.pathSeparator}$filename');
    await file.writeAsBytes(bytes, flush: true);
    return file.path;
  }
}
