import 'package:freezed_annotation/freezed_annotation.dart';

part 'learning_plan.freezed.dart';
part 'learning_plan.g.dart';

@freezed
class LearningPlan with _$LearningPlan {
  const factory LearningPlan({
    required String id,
    required String userId,
    String? courseId,
    @Default([]) List<String> goals,
    required String currentLevel,
    String? targetLevel,
    required int timelineWeeks,
    @Default([]) List<String> topics,
    DateTime? generatedAt,
    @Default(true) bool isActive,
    @Default(1) int currentWeek,
    DateTime? createdAt,
  }) = _LearningPlan;

  factory LearningPlan.fromJson(Map<String, dynamic> json) =>
      _$LearningPlanFromJson(json);
}
