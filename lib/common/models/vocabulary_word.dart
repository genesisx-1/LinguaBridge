import 'package:freezed_annotation/freezed_annotation.dart';

part 'vocabulary_word.freezed.dart';
part 'vocabulary_word.g.dart';

@freezed
class VocabularyWord with _$VocabularyWord {
  const factory VocabularyWord({
    required String id,
    required String targetLanguage,
    required String topic,
    required String word,
    required String translation,
    String? pronunciation,
    String? exampleSentence,
    String? notes,
    String? difficultyLevel,
    @Default(true) bool isAiGenerated,
    DateTime? createdAt,
  }) = _VocabularyWord;

  factory VocabularyWord.fromJson(Map<String, dynamic> json) =>
      _$VocabularyWordFromJson(json);
}
