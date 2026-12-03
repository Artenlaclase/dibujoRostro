import '../domain/face_angle.dart';
import '../domain/face_category.dart';
import '../domain/face_reference.dart';

String _unsplashFace(String photoId) =>
    'https://images.unsplash.com/photo-$photoId?w=600&h=800&fit=facearea&facepad=2.2&q=85';

/// Built-in seed catalog of 12 shoulders-up reference portraits (4 per
/// category, covering frontal, 3/4 and profile angles).
final List<FaceReference> seedFaces = List<FaceReference>.unmodifiable([
  // Women
  FaceReference(
    id: 'seed-woman-frontal-1',
    category: FaceCategory.woman,
    angle: FaceAngle.frontal,
    label: 'Retrato femenino frontal',
    imageUrl: _unsplashFace('1531746020798-e6953c6e8e04'),
  ),
  FaceReference(
    id: 'seed-woman-34-1',
    category: FaceCategory.woman,
    angle: FaceAngle.threeQuarter,
    label: 'Retrato femenino 3/4',
    imageUrl: _unsplashFace('1531123897727-8f129e1688ce'),
  ),
  FaceReference(
    id: 'seed-woman-profile-1',
    category: FaceCategory.woman,
    angle: FaceAngle.profile,
    label: 'Perfil femenino',
    imageUrl: _unsplashFace('1517841905240-472988babdf9'),
  ),
  FaceReference(
    id: 'seed-woman-34-2',
    category: FaceCategory.woman,
    angle: FaceAngle.threeQuarter,
    label: 'Estudio femenino 3/4',
    imageUrl: _unsplashFace('1544005313-94ddf0286df2'),
  ),

  // Men
  FaceReference(
    id: 'seed-man-frontal-1',
    category: FaceCategory.man,
    angle: FaceAngle.frontal,
    label: 'Retrato masculino frontal',
    imageUrl: _unsplashFace('1506794778202-cad84cf45f1d'),
  ),
  FaceReference(
    id: 'seed-man-34-1',
    category: FaceCategory.man,
    angle: FaceAngle.threeQuarter,
    label: 'Retrato masculino 3/4',
    imageUrl: _unsplashFace('1521119989659-a83eee488004'),
  ),
  FaceReference(
    id: 'seed-man-profile-1',
    category: FaceCategory.man,
    angle: FaceAngle.profile,
    label: 'Perfil masculino',
    imageUrl: _unsplashFace('1519085360753-af0119f7cbe7'),
  ),
  FaceReference(
    id: 'seed-man-frontal-2',
    category: FaceCategory.man,
    angle: FaceAngle.frontal,
    label: 'Estudio masculino frontal',
    imageUrl: _unsplashFace('1507003211169-0a1dd7228f2d'),
  ),

  // Children
  FaceReference(
    id: 'seed-child-frontal-1',
    category: FaceCategory.child,
    angle: FaceAngle.frontal,
    label: 'Retrato infantil frontal',
    imageUrl: _unsplashFace('1471286174890-9c112ffca5b4'),
  ),
  FaceReference(
    id: 'seed-child-34-1',
    category: FaceCategory.child,
    angle: FaceAngle.threeQuarter,
    label: 'Retrato infantil 3/4',
    imageUrl: _unsplashFace('1596870230751-ebdfce98ec42'),
  ),
  FaceReference(
    id: 'seed-child-profile-1',
    category: FaceCategory.child,
    angle: FaceAngle.profile,
    label: 'Perfil infantil',
    imageUrl: _unsplashFace('1503454537195-1dcabb73ffb9'),
  ),
  FaceReference(
    id: 'seed-child-34-2',
    category: FaceCategory.child,
    angle: FaceAngle.frontal,
    label: 'Estudio infantil frontal',
    imageUrl: _unsplashFace('1519238263530-99bdd11df2ea'),
  ),
]);
