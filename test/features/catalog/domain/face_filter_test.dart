import 'package:atelier_loomis/features/catalog/domain/face_angle.dart';
import 'package:atelier_loomis/features/catalog/domain/face_category.dart';
import 'package:atelier_loomis/features/catalog/domain/face_filter.dart';
import 'package:atelier_loomis/features/catalog/domain/face_reference.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const womanFrontal = FaceReference(
    id: 'w1',
    category: FaceCategory.woman,
    angle: FaceAngle.frontal,
    label: 'Mujer frontal',
  );
  const manProfile = FaceReference(
    id: 'm1',
    category: FaceCategory.man,
    angle: FaceAngle.profile,
    label: 'Hombre perfil',
  );

  group('FaceFilter', () {
    test('empty filter matches every face', () {
      const filter = FaceFilter();
      expect(filter.hasActiveFilters, isFalse);
      expect(filter.matches(womanFrontal), isTrue);
      expect(filter.matches(manProfile), isTrue);
    });

    test('filters by category only', () {
      const filter = FaceFilter(category: FaceCategory.woman);
      expect(filter.hasActiveFilters, isTrue);
      expect(filter.matches(womanFrontal), isTrue);
      expect(filter.matches(manProfile), isFalse);
    });

    test('filters by angle only', () {
      const filter = FaceFilter(angle: FaceAngle.profile);
      expect(filter.matches(womanFrontal), isFalse);
      expect(filter.matches(manProfile), isTrue);
    });

    test('combines category and angle filters', () {
      const filter = FaceFilter(
        category: FaceCategory.man,
        angle: FaceAngle.profile,
      );
      expect(filter.matches(womanFrontal), isFalse);
      expect(filter.matches(manProfile), isTrue);
    });
  });

  group('FaceReference JSON', () {
    test('round-trips through toJson and fromJson', () {
      const original = FaceReference(
        id: 'u-1',
        category: FaceCategory.child,
        angle: FaceAngle.threeQuarter,
        label: 'Foto propia',
        localPath: '/tmp/u-1.jpg',
        isUserUploaded: true,
      );
      final restored = FaceReference.fromJson(original.toJson());
      expect(restored, equals(original));
    });
  });
}
