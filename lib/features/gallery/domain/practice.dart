import 'package:freezed_annotation/freezed_annotation.dart';

part 'practice.freezed.dart';
part 'practice.g.dart';

/// An exported Loomis drawing practice saved locally in the user's gallery.
@freezed
abstract class Practice with _$Practice {
  const factory Practice({
    required String id,
    required String faceLabel,
    required DateTime createdAt,
    required String imagePath,
  }) = _Practice;

  factory Practice.fromJson(Map<String, dynamic> json) =>
      _$PracticeFromJson(json);
}
