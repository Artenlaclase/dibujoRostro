import 'package:freezed_annotation/freezed_annotation.dart';

import 'face_angle.dart';
import 'face_category.dart';
import 'face_reference.dart';

part 'face_filter.freezed.dart';

/// Active catalog filters. A `null` field means "all".
@freezed
abstract class FaceFilter with _$FaceFilter {
  const factory FaceFilter({
    FaceCategory? category,
    FaceAngle? angle,
  }) = _FaceFilter;

  const FaceFilter._();

  /// Returns `true` when [face] matches all active filter criteria.
  bool matches(FaceReference face) {
    if (category != null && face.category != category) {
      return false;
    }
    if (angle != null && face.angle != angle) {
      return false;
    }
    return true;
  }

  /// Whether at least one filter criterion is active.
  bool get hasActiveFilters => category != null || angle != null;
}
