/// Centralised route paths and names.
abstract final class Routes {
  static const catalog = '/';
  static const catalogName = 'catalog';

  static const editorPattern = '/editor/:faceId';
  static const editorName = 'editor';
  static const faceIdParam = 'faceId';

  /// Builds the concrete editor location for [faceId].
  static String editor(String faceId) =>
      '/editor/${Uri.encodeComponent(faceId)}';
}
