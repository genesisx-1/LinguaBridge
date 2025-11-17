import 'dart:convert';
import 'package:http/http.dart' as http;

/// OpenAI Service for AI-powered language learning features
/// Provides methods for generating learning plans, lessons, conversations, and feedback
class OpenAIService {
  final String apiKey;
  static const String baseUrl = 'https://api.openai.com/v1';

  OpenAIService({required this.apiKey});

  /// Generate a personalized learning plan based on user preferences
  ///
  /// Returns a structured learning plan with weekly themes, topics, vocabulary, and grammar points
  Future<Map<String, dynamic>> generateLearningPlan({
    required String nativeLanguage,
    required String targetLanguage,
    required String proficiencyLevel,
    required List<String> goals,
    required List<String> interests,
    int weeksToLearn = 12,
  }) async {
    final prompt = '''
You are a language learning curriculum designer. Create a comprehensive learning plan for:

Native Language: $nativeLanguage
Target Language: $targetLanguage
Current Level: $proficiencyLevel
Goals: ${goals.join(', ')}
Interests: ${interests.join(', ')}
Timeline: $weeksToLearn weeks

Generate a structured learning plan with:
1. Weekly themes ($weeksToLearn weeks)
2. Topics per week (5-7 topics)
3. Key vocabulary (20-30 words per week)
4. Grammar points to cover
5. Cultural notes

Return as JSON with structure:
{
  "title": "Learning Plan Title",
  "description": "Plan overview",
  "weeks": [
    {
      "week_number": 1,
      "theme": "Week theme",
      "topics": ["topic1", "topic2"],
      "vocabulary": ["word1", "word2"],
      "grammar": ["point1", "point2"],
      "cultural_notes": "Cultural context"
    }
  ]
}
''';

    try {
      final response = await http.post(
        Uri.parse('$baseUrl/chat/completions'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $apiKey',
        },
        body: jsonEncode({
          'model': 'gpt-4',
          'messages': [
            {
              'role': 'system',
              'content': 'You are an expert language learning curriculum designer.'
            },
            {'role': 'user', 'content': prompt}
          ],
          'response_format': {'type': 'json_object'},
          'temperature': 0.7,
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final content = data['choices'][0]['message']['content'];
        return jsonDecode(content);
      } else {
        throw Exception('Failed to generate learning plan: ${response.body}');
      }
    } catch (e) {
      throw Exception('OpenAI API Error: $e');
    }
  }

  /// Generate lesson content for a specific topic
  ///
  /// Returns a lesson with questions in various formats (MCQ, fill-in-blank, translation, etc.)
  Future<Map<String, dynamic>> generateLesson({
    required String nativeLanguage,
    required String targetLanguage,
    required String topic,
    required String difficulty,
    required String lessonType,
  }) async {
    final prompt = '''
Create a $lessonType lesson for learning $targetLanguage (native: $nativeLanguage).

Topic: $topic
Difficulty: $difficulty

Generate 8-12 questions with mix of:
- Multiple choice (4 options)
- Fill in the blank
- Translation exercises
- Audio comprehension prompts

Return as JSON:
{
  "lesson_title": "Title",
  "description": "Brief description",
  "questions": [
    {
      "type": "mcq",
      "prompt_native": "Question in native language",
      "prompt_target": "Question in target language",
      "options": ["option1", "option2", "option3", "option4"],
      "correct_answer": "correct option",
      "explanation": "Why this is correct",
      "audio_text": "Text to convert to speech"
    }
  ]
}
''';

    try {
      final response = await http.post(
        Uri.parse('$baseUrl/chat/completions'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $apiKey',
        },
        body: jsonEncode({
          'model': 'gpt-4',
          'messages': [
            {
              'role': 'system',
              'content':
                  'You are an expert language teacher creating engaging lessons.'
            },
            {'role': 'user', 'content': prompt}
          ],
          'response_format': {'type': 'json_object'},
          'temperature': 0.8,
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final content = data['choices'][0]['message']['content'];
        return jsonDecode(content);
      } else {
        throw Exception('Failed to generate lesson: ${response.body}');
      }
    } catch (e) {
      throw Exception('OpenAI API Error: $e');
    }
  }

  /// Get AI chat response for conversation practice
  ///
  /// Returns a natural response in the target language appropriate for the difficulty level
  Future<String> getChatResponse({
    required String targetLanguage,
    required String userMessage,
    required List<Map<String, String>> conversationHistory,
    required String difficulty,
  }) async {
    final systemPrompt = '''
You are a friendly language tutor teaching $targetLanguage at $difficulty level.
- Respond naturally in $targetLanguage
- Keep responses appropriate for $difficulty level
- Gently correct mistakes
- Ask follow-up questions to keep conversation flowing
- Use common, everyday vocabulary
''';

    final messages = [
      {'role': 'system', 'content': systemPrompt},
      ...conversationHistory,
      {'role': 'user', 'content': userMessage}
    ];

    try {
      final response = await http.post(
        Uri.parse('$baseUrl/chat/completions'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $apiKey',
        },
        body: jsonEncode({
          'model': 'gpt-4',
          'messages': messages,
          'temperature': 0.9,
          'max_tokens': 150,
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['choices'][0]['message']['content'];
      } else {
        throw Exception('Failed to get chat response: ${response.body}');
      }
    } catch (e) {
      throw Exception('OpenAI API Error: $e');
    }
  }

  /// Evaluate user's answer with detailed feedback
  ///
  /// Returns evaluation with correctness, score, feedback, and corrections
  Future<Map<String, dynamic>> evaluateAnswer({
    required String targetLanguage,
    required String question,
    required String userAnswer,
    required String correctAnswer,
  }) async {
    final prompt = '''
Evaluate this language learning answer:

Question: $question
User's Answer: $userAnswer
Correct Answer: $correctAnswer
Language: $targetLanguage

Provide:
1. Is the answer correct? (true/false)
2. Detailed feedback explaining why
3. Grammar corrections if needed
4. Alternative correct answers
5. Encouragement

Return as JSON:
{
  "is_correct": boolean,
  "score": 0-100,
  "feedback": "Detailed explanation",
  "corrections": ["grammar point 1", "grammar point 2"],
  "alternatives": ["other correct answer"],
  "encouragement": "Positive message"
}
''';

    try {
      final response = await http.post(
        Uri.parse('$baseUrl/chat/completions'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $apiKey',
        },
        body: jsonEncode({
          'model': 'gpt-4',
          'messages': [
            {
              'role': 'system',
              'content':
                  'You are a patient language teacher providing helpful feedback.'
            },
            {'role': 'user', 'content': prompt}
          ],
          'response_format': {'type': 'json_object'},
          'temperature': 0.7,
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final content = data['choices'][0]['message']['content'];
        return jsonDecode(content);
      } else {
        throw Exception('Failed to evaluate answer: ${response.body}');
      }
    } catch (e) {
      throw Exception('OpenAI API Error: $e');
    }
  }

  /// Generate vocabulary list for a specific topic
  ///
  /// Returns a list of vocabulary words with translations, pronunciations, and examples
  Future<Map<String, dynamic>> generateVocabulary({
    required String targetLanguage,
    required String topic,
    required String difficulty,
    int wordCount = 20,
  }) async {
    final prompt = '''
Generate $wordCount most useful vocabulary words for learning $targetLanguage about: $topic

Difficulty: $difficulty

Return as JSON:
{
  "vocabulary": [
    {
      "word": "word in target language",
      "translation": "English translation",
      "pronunciation": "phonetic or romanization",
      "example_sentence": "Example using the word",
      "notes": "Usage notes or cultural context"
    }
  ]
}
''';

    try {
      final response = await http.post(
        Uri.parse('$baseUrl/chat/completions'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $apiKey',
        },
        body: jsonEncode({
          'model': 'gpt-4',
          'messages': [
            {'role': 'user', 'content': prompt}
          ],
          'response_format': {'type': 'json_object'},
          'temperature': 0.7,
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final content = data['choices'][0]['message']['content'];
        return jsonDecode(content);
      } else {
        throw Exception('Failed to generate vocabulary: ${response.body}');
      }
    } catch (e) {
      throw Exception('OpenAI API Error: $e');
    }
  }

  /// Translate text from one language to another
  ///
  /// Returns the translated text
  Future<String> translate({
    required String text,
    required String sourceLanguage,
    required String targetLanguage,
  }) async {
    final prompt = '''
Translate the following text from $sourceLanguage to $targetLanguage:

"$text"

Provide only the translation, no explanation.
''';

    try {
      final response = await http.post(
        Uri.parse('$baseUrl/chat/completions'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $apiKey',
        },
        body: jsonEncode({
          'model': 'gpt-3.5-turbo',
          'messages': [
            {'role': 'user', 'content': prompt}
          ],
          'temperature': 0.3,
          'max_tokens': 200,
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['choices'][0]['message']['content'].trim();
      } else {
        throw Exception('Failed to translate: ${response.body}');
      }
    } catch (e) {
      throw Exception('OpenAI API Error: $e');
    }
  }

  /// Get grammar explanation for a language concept
  ///
  /// Returns detailed explanation with examples
  Future<Map<String, dynamic>> explainGrammar({
    required String targetLanguage,
    required String grammarPoint,
    required String difficulty,
  }) async {
    final prompt = '''
Explain the following grammar point in $targetLanguage for a $difficulty level learner:

Grammar Point: $grammarPoint

Provide:
1. Simple explanation
2. 3-5 examples with translations
3. Common mistakes to avoid
4. Practice tips

Return as JSON:
{
  "explanation": "Simple explanation",
  "examples": [
    {
      "sentence": "Example sentence in target language",
      "translation": "English translation",
      "notes": "Usage notes"
    }
  ],
  "common_mistakes": ["mistake 1", "mistake 2"],
  "practice_tips": ["tip 1", "tip 2"]
}
''';

    try {
      final response = await http.post(
        Uri.parse('$baseUrl/chat/completions'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $apiKey',
        },
        body: jsonEncode({
          'model': 'gpt-4',
          'messages': [
            {'role': 'user', 'content': prompt}
          ],
          'response_format': {'type': 'json_object'},
          'temperature': 0.7,
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final content = data['choices'][0]['message']['content'];
        return jsonDecode(content);
      } else {
        throw Exception('Failed to explain grammar: ${response.body}');
      }
    } catch (e) {
      throw Exception('OpenAI API Error: $e');
    }
  }
}
