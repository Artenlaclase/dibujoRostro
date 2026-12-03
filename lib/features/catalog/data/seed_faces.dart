import '../domain/face_angle.dart';
import '../domain/face_category.dart';
import '../domain/face_reference.dart';

String _unsplashFace(String photoId) =>
    'https://images.unsplash.com/photo-$photoId?w=600&h=800&fit=crop&crop=faces';

/// Built-in seed catalog of 12 reference portraits (4 per category,
/// covering frontal, 3/4 and profile angles).
final List<FaceReference> seedFaces = List<FaceReference>.unmodifiable([
  // Women
  FaceReference(
    id: 'seed-woman-frontal-1',
    category: FaceCategory.woman,
    angle: FaceAngle.frontal,
    label: 'Retrato femenino frontal',
    imageUrl: _unsplashFace('1494790108377-be9c29b29330'),
  ),
  FaceReference(
    id: 'seed-woman-34-1',
    category: FaceCategory.woman,
    angle: FaceAngle.threeQuarter,
    label: 'Retrato femenino 3/4',
    imageUrl: _unsplashFace('1534528741775-53994a69daeb'),
  ),
  FaceReference(
    id: 'seed-woman-profile-1',
    category: FaceCategory.woman,
    angle: FaceAngle.profile,
    label: 'Perfil femenino',
    imageUrl: _unsplashFace('1544005313-94ddf0286df2'),
  ),
  FaceReference(
    id: 'seed-woman-34-2',
    category: FaceCategory.woman,
    angle: FaceAngle.threeQuarter,
    label: 'Estudio femenino 3/4',
    imageUrl: _unsplashFace('1531746020798-e6953c6e8e04'),
  ),

  // Men
  FaceReference(
    id: 'seed-man-frontal-1',
    category: FaceCategory.man,
    angle: FaceAngle.frontal,
    label: 'Retrato masculino frontal',
    imageUrl: _unsplashFace('1507003211169-0a1dd7228f2d'),
  ),
  FaceReference(
    id: 'seed-man-34-1',
    category: FaceCategory.man,
    angle: FaceAngle.threeQuarter,
    label: 'Retrato masculino 3/4',
    imageUrl: _unsplashFace('1500648767791-00dcc994a43e'),
  ),
  FaceReference(
    id: 'seed-man-profile-1',
    category: FaceCategory.man,
    angle: FaceAngle.profile,
    label: 'Perfil masculino',
    imageUrl: _unsplashFace('1506794778202-cad84cf45f1d'),
  ),
  FaceReference(
    id: 'seed-man-frontal-2',
    category: FaceCategory.man,
    angle: FaceAngle.frontal,
    label: 'Estudio masculino frontal',
    imageUrl: _unsplashFace('1552058544-f2b08422138a'),
  ),

  // Children
  FaceReference(
    id: 'seed-child-frontal-1',
    category: FaceCategory.child,
    angle: FaceAngle.frontal,
    label: 'Retrato infantil frontal',
    imageUrl: _unsplashFace('1503454537195-1dcabb73ffb9'),
  ),
  FaceReference(
    id: 'seed-child-34-1',
    category: FaceCategory.child,
    angle: FaceAngle.threeQuarter,
    label: 'Retrato infantil 3/4',
    imageUrl: _unsplashFace('1519689680058-324335c77eba'),
  ),
  FaceReference(
    id: 'seed-child-profile-1',
    category: FaceCategory.child,
    angle: FaceAngle.profile,
    label: 'Perfil infantil',
    imageUrl: _unsplashFace('1471286174890-9c112ffca5b4'),
  ),
  FaceReference(
    id: 'seed-child-34-2',
    category: FaceCategory.child,
    angle: FaceAngle.threeQuarter,
    label: 'Estudio infantil 3/4',
    imageUrl: _unsplashFace('1503919545889-aef636e10ad4'),
  ),
]);
