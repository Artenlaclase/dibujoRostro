import 'package:flutter/material.dart';

/// Loomis editor. Phase 0 placeholder; guide and drawing arrive in Phase 2.
class EditorScreen extends StatelessWidget {
  const EditorScreen({required this.faceId, super.key});

  final String faceId;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Editor Loomis')),
      body: Center(
        child: Text(
          'Rostro: $faceId',
          key: const Key('editor-face-id'),
          style: Theme.of(context).textTheme.titleLarge,
        ),
      ),
    );
  }
}
