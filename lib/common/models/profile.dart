import 'package:freezed_annotation/freezed_annotation.dart';

part 'profile.freezed.dart';
part 'profile.g.dart';

@freezed
class Profile with _$Profile {
  const factory Profile({
    required String id,
    required String email,
    String? displayName,
    required String nativeLanguage,
    required String targetLanguage,
    @Default('1') String avatar,
    @Default(0) int xpTotal,
    @Default(0) int currentStreak,
    @Default(0) int longestStreak,
    DateTime? lastActiveDate,
    @Default('beginner') String proficiencyLevel,
    @Default([]) List<String> learningGoals,
    @Default([]) List<String> preferredTopics,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) = _Profile;

  factory Profile.fromJson(Map<String, dynamic> json) =>
      _$ProfileFromJson(json);
}
