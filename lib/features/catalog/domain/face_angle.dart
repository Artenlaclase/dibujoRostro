/// Head orientation angle for reference faces in the catalog.
enum FaceAngle {
  frontal('Frontal'),
  threeQuarter('3/4'),
  profile('Perfil');

  const FaceAngle(this.label);

  /// User-facing Spanish label.
  final String label;
}
