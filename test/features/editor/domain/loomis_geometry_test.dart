import 'dart:math' as math;

import 'package:atelier_loomis/features/editor/domain/loomis_geometry.dart';
import 'package:atelier_loomis/features/editor/domain/loomis_guide.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('LoomisGeometry', () {
    test('computes classic Loomis thirds with default guide parameters', () {
      const guide = LoomisGuide();
      final geom = LoomisGeometry.compute(
        centerX: guide.centerX,
        centerY: guide.centerY,
        radius: guide.radius,
        tiltDeg: guide.tiltDeg,
        eyeLineFactor: guide.eyeLineFactor,
        noseLineFactor: guide.noseLineFactor,
        chinLineFactor: guide.chinLineFactor,
        jawWidthFactor: guide.jawWidthFactor,
        canvasWidth: 300,
        canvasHeight: 400,
      );

      // Radius is 0.24 * min(300, 400) = 72 px.
      expect(geom.radiusPx, closeTo(72.0, 1e-6));
      expect(geom.center, equals(const LoomisPoint(150.0, 168.0)));
      expect(geom.tiltRad, closeTo(0.0, 1e-9));

      // Vertical ordering: hairline < brow < eye < nose < chin
      final hairY = geom.hairLine.start.y;
      final browY = geom.browLine.start.y;
      final eyeY = geom.eyeLine.start.y;
      final noseY = geom.noseLine.start.y;
      final chinY = geom.chinLine.start.y;

      expect(hairY, lessThan(browY));
      expect(browY, lessThan(eyeY));
      expect(eyeY, lessThan(noseY));
      expect(noseY, lessThan(chinY));

      // Classic thirds: (brow - hair) == (nose - brow) == (chin - nose)
      final upperThird = browY - hairY;
      final middleThird = noseY - browY;
      final lowerThird = chinY - noseY;
      expect(upperThird, closeTo(middleThird, 1e-6));
      expect(middleThird, closeTo(lowerThird, 1e-6));

      // Jaw symmetry around center X
      expect(
        geom.center.x - geom.jawLeftCorner.x,
        closeTo(geom.jawRightCorner.x - geom.center.x, 1e-6),
      );
      expect(geom.chinPoint.x, closeTo(geom.center.x, 1e-6));
      expect(geom.chinPoint.y, closeTo(chinY, 1e-6));
    });

    test('converts tilt degrees to radians accurately', () {
      final geom = LoomisGeometry.compute(
        centerX: 0.5,
        centerY: 0.5,
        radius: 0.25,
        tiltDeg: 30,
        eyeLineFactor: 0.22,
        noseLineFactor: 0.66,
        chinLineFactor: 1.32,
        jawWidthFactor: 0.78,
        canvasWidth: 400,
        canvasHeight: 400,
      );

      expect(geom.tiltRad, closeTo(math.pi / 6, 1e-9));
    });

    test('adjusts jaw width proportionally to jawWidthFactor', () {
      final narrow = LoomisGeometry.compute(
        centerX: 0.5,
        centerY: 0.5,
        radius: 0.25,
        tiltDeg: 0,
        eyeLineFactor: 0.22,
        noseLineFactor: 0.66,
        chinLineFactor: 1.32,
        jawWidthFactor: 0.5,
        canvasWidth: 400,
        canvasHeight: 400,
      );
      final wide = LoomisGeometry.compute(
        centerX: 0.5,
        centerY: 0.5,
        radius: 0.25,
        tiltDeg: 0,
        eyeLineFactor: 0.22,
        noseLineFactor: 0.66,
        chinLineFactor: 1.32,
        jawWidthFactor: 0.95,
        canvasWidth: 400,
        canvasHeight: 400,
      );

      final narrowWidth = narrow.jawRightCorner.x - narrow.jawLeftCorner.x;
      final wideWidth = wide.jawRightCorner.x - wide.jawLeftCorner.x;
      expect(wideWidth, greaterThan(narrowWidth));
      expect(narrowWidth, closeTo(100.0, 1e-6));
      expect(wideWidth, closeTo(190.0, 1e-6));
    });
  });

  group('LoomisGuide JSON', () {
    test('round-trips through JSON including viewType and profile offsets', () {
      const original = LoomisGuide(
        viewType: LoomisViewType.profile,
        centerX: 0.44,
        centerY: 0.39,
        radius: 0.3,
        tiltDeg: -12.5,
        eyeLineFactor: 0.25,
        noseLineFactor: 0.7,
        chinLineFactor: 1.4,
        jawWidthFactor: 0.82,
        noseOffsetX: 1.25,
        jawOffsetX: 0.9,
        earCenterX: -0.2,
      );
      expect(LoomisGuide.fromJson(original.toJson()), equals(original));
    });
  });

  group('LoomisGeometry view presets (3/4 and profile)', () {
    test('computes profile ear line, protruding nose tip, and jaw angle', () {
      final guide = LoomisGuide.forViewType(LoomisViewType.profile);
      final geom = LoomisGeometry.fromGuide(
        guide: guide,
        canvasWidth: 300,
        canvasHeight: 400,
      );

      expect(geom.viewType, LoomisViewType.profile);
      // Ear axis is behind cranial sphere center (earCenterX = -0.18)
      expect(geom.earLine.start.x, lessThan(geom.center.x));
      expect(geom.earLine.end.x, closeTo(geom.earLine.start.x, 1e-6));

      // Nose tip protrudes beyond the front edge of the cranial sphere
      expect(
        geom.profileNoseTip.x,
        greaterThan(geom.center.x + geom.radiusPx),
      );
      // Nose base and chin lie in front of center, behind nose tip
      expect(geom.profileNoseBase.x, lessThan(geom.profileNoseTip.x));
      expect(geom.profileChinPoint.x, greaterThan(geom.center.x));

      // Vertical order: forehead < nose < mouth < chin
      expect(geom.profileForehead.y, lessThan(geom.profileNoseTip.y));
      expect(geom.profileNoseTip.y, lessThan(geom.profileMouthPoint.y));
      expect(geom.profileMouthPoint.y, lessThan(geom.profileChinPoint.y));

      // Jaw angle sits directly below the ear axis
      expect(geom.profileJawAngle.x, closeTo(geom.earLine.start.x, 1e-6));
      expect(geom.profileJawAngle.y, greaterThan(geom.profileNoseBase.y));
      expect(geom.profileJawAngle.y, lessThan(geom.profileChinPoint.y));
    });

    test('computes 3/4 view with shifted center axis and flattened sphere', () {
      final guide = LoomisGuide.forViewType(LoomisViewType.threeQuarter);
      final geom = LoomisGeometry.fromGuide(
        guide: guide,
        canvasWidth: 300,
        canvasHeight: 400,
      );

      expect(geom.viewType, LoomisViewType.threeQuarter);
      expect(geom.sphereWidthScale, lessThan(1.0));
      expect(geom.centerLineOffsetX, greaterThan(0.0));
      expect(geom.centerLine.start.x, greaterThan(geom.center.x));
      expect(geom.chinPoint.x, closeTo(geom.centerLine.start.x, 1e-6));
    });
  });
}
