import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../features/catalog/presentation/catalog_screen.dart';
import '../../features/editor/presentation/editor_screen.dart';
import '../../features/gallery/presentation/gallery_screen.dart';
import '../../features/upload/presentation/upload_face_fab.dart';
import 'routes.dart';

part 'app_router.g.dart';

/// Application router. Kept alive for the whole app lifetime.
@Riverpod(keepAlive: true)
GoRouter appRouter(Ref ref) {
  final router = GoRouter(
    initialLocation: Routes.catalog,
    routes: [
      GoRoute(
        path: Routes.catalog,
        name: Routes.catalogName,
        builder: (context, state) => const CatalogScreen(
          floatingActionButton: UploadFaceFab(),
        ),
      ),
      GoRoute(
        path: Routes.editorPattern,
        name: Routes.editorName,
        builder: (context, state) => EditorScreen(
          faceId: state.pathParameters[Routes.faceIdParam]!,
        ),
      ),
      GoRoute(
        path: Routes.gallery,
        name: Routes.galleryName,
        builder: (context, state) => const GalleryScreen(),
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      appBar: AppBar(title: const Text('Página no encontrada')),
      body: Center(child: Text(state.uri.toString())),
    ),
  );
  ref.onDispose(router.dispose);
  return router;
}
