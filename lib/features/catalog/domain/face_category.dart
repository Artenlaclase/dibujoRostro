/// Demographic category for reference faces in the catalog.
enum FaceCategory {
  woman('Mujer'),
  man('Hombre'),
  child('Niño');

  const FaceCategory(this.label);

  /// User-facing Spanish label.
  final String label;
}
