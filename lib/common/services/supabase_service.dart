import 'package:supabase_flutter/supabase_flutter.dart';

/// Supabase service for database operations
/// Handles all interactions with Supabase backend
class SupabaseService {
  final SupabaseClient _client;

  SupabaseService(this._client);

  SupabaseClient get client => _client;

  // ==================== AUTH ====================

  /// Get current user
  User? get currentUser => _client.auth.currentUser;

  /// Sign in with email and password
  Future<AuthResponse> signIn(String email, String password) async {
    return await _client.auth.signInWithPassword(
      email: email,
      password: password,
    );
  }

  /// Sign up with email and password
  Future<AuthResponse> signUp(String email, String password) async {
    return await _client.auth.signUp(
      email: email,
      password: password,
    );
  }

  /// Sign out
  Future<void> signOut() async {
    await _client.auth.signOut();
  }

  // ==================== PROFILES ====================

  /// Get user profile by ID
  Future<Map<String, dynamic>?> getProfile(String userId) async {
    final response = await _client
        .from('profiles')
        .select()
        .eq('id', userId)
        .maybeSingle();
    return response;
  }

  /// Create user profile
  Future<void> createProfile(Map<String, dynamic> profileData) async {
    await _client.from('profiles').insert(profileData);
  }

  /// Update user profile
  Future<void> updateProfile(String userId, Map<String, dynamic> updates) async {
    await _client.from('profiles').update(updates).eq('id', userId);
  }

  // ==================== LANGUAGES ====================

  /// Get all active languages
  Future<List<Map<String, dynamic>>> getLanguages() async {
    final response = await _client
        .from('languages')
        .select()
        .eq('is_active', true)
        .order('name_en');
    return List<Map<String, dynamic>>.from(response);
  }

  /// Get language by code
  Future<Map<String, dynamic>?> getLanguage(String code) async {
    final response =
        await _client.from('languages').select().eq('code', code).maybeSingle();
    return response;
  }

  // ==================== LEARNING PLANS ====================

  /// Create learning plan
  Future<String> createLearningPlan(Map<String, dynamic> planData) async {
    final response = await _client
        .from('learning_plans')
        .insert(planData)
        .select('id')
        .single();
    return response['id'];
  }

  /// Get active learning plan for user
  Future<Map<String, dynamic>?> getActiveLearningPlan(String userId) async {
    final response = await _client
        .from('learning_plans')
        .select()
        .eq('user_id', userId)
        .eq('is_active', true)
        .maybeSingle();
    return response;
  }

  /// Get all learning plans for user
  Future<List<Map<String, dynamic>>> getUserLearningPlans(String userId) async {
    final response = await _client
        .from('learning_plans')
        .select()
        .eq('user_id', userId)
        .order('created_at', ascending: false);
    return List<Map<String, dynamic>>.from(response);
  }

  /// Update learning plan
  Future<void> updateLearningPlan(
      String planId, Map<String, dynamic> updates) async {
    await _client.from('learning_plans').update(updates).eq('id', planId);
  }

  // ==================== COURSES ====================

  /// Create course
  Future<String> createCourse(Map<String, dynamic> courseData) async {
    final response = await _client
        .from('courses')
        .insert(courseData)
        .select('id')
        .single();
    return response['id'];
  }

  /// Get course by ID
  Future<Map<String, dynamic>?> getCourse(String courseId) async {
    final response =
        await _client.from('courses').select().eq('id', courseId).maybeSingle();
    return response;
  }

  /// Get courses for language pair
  Future<List<Map<String, dynamic>>> getCoursesForLanguagePair(
      String nativeLanguage, String targetLanguage) async {
    final response = await _client
        .from('courses')
        .select()
        .eq('native_language', nativeLanguage)
        .eq('target_language', targetLanguage)
        .eq('is_public', true);
    return List<Map<String, dynamic>>.from(response);
  }

  // ==================== UNITS ====================

  /// Create unit
  Future<String> createUnit(Map<String, dynamic> unitData) async {
    final response =
        await _client.from('units').insert(unitData).select('id').single();
    return response['id'];
  }

  /// Get units for course
  Future<List<Map<String, dynamic>>> getUnitsForCourse(String courseId) async {
    final response = await _client
        .from('units')
        .select()
        .eq('course_id', courseId)
        .order('order_index');
    return List<Map<String, dynamic>>.from(response);
  }

  // ==================== LESSONS ====================

  /// Create lesson
  Future<String> createLesson(Map<String, dynamic> lessonData) async {
    final response =
        await _client.from('lessons').insert(lessonData).select('id').single();
    return response['id'];
  }

  /// Get lessons for unit
  Future<List<Map<String, dynamic>>> getLessonsForUnit(String unitId) async {
    final response = await _client
        .from('lessons')
        .select()
        .eq('unit_id', unitId)
        .order('order_index');
    return List<Map<String, dynamic>>.from(response);
  }

  /// Get lesson by ID
  Future<Map<String, dynamic>?> getLesson(String lessonId) async {
    final response =
        await _client.from('lessons').select().eq('id', lessonId).maybeSingle();
    return response;
  }

  // ==================== QUESTIONS ====================

  /// Create question
  Future<String> createQuestion(Map<String, dynamic> questionData) async {
    final response = await _client
        .from('questions')
        .insert(questionData)
        .select('id')
        .single();
    return response['id'];
  }

  /// Get questions for lesson
  Future<List<Map<String, dynamic>>> getQuestionsForLesson(
      String lessonId) async {
    final response = await _client
        .from('questions')
        .select()
        .eq('lesson_id', lessonId)
        .order('order_index');
    return List<Map<String, dynamic>>.from(response);
  }

  /// Create question option
  Future<void> createQuestionOption(Map<String, dynamic> optionData) async {
    await _client.from('question_options').insert(optionData);
  }

  /// Get options for question
  Future<List<Map<String, dynamic>>> getQuestionOptions(
      String questionId) async {
    final response = await _client
        .from('question_options')
        .select()
        .eq('question_id', questionId)
        .order('order_index');
    return List<Map<String, dynamic>>.from(response);
  }

  // ==================== AI CONVERSATIONS ====================

  /// Create AI conversation
  Future<String> createAIConversation(Map<String, dynamic> conversationData) async {
    final response = await _client
        .from('ai_conversations')
        .insert(conversationData)
        .select('id')
        .single();
    return response['id'];
  }

  /// Update AI conversation
  Future<void> updateAIConversation(
      String conversationId, Map<String, dynamic> updates) async {
    await _client
        .from('ai_conversations')
        .update(updates)
        .eq('id', conversationId);
  }

  /// Get user's AI conversations
  Future<List<Map<String, dynamic>>> getUserAIConversations(
      String userId) async {
    final response = await _client
        .from('ai_conversations')
        .select()
        .eq('user_id', userId)
        .order('created_at', ascending: false)
        .limit(20);
    return List<Map<String, dynamic>>.from(response);
  }

  // ==================== VOCABULARY ====================

  /// Get vocabulary for topic and language
  Future<List<Map<String, dynamic>>> getVocabulary(
      String targetLanguage, String topic) async {
    final response = await _client
        .from('vocabulary')
        .select()
        .eq('target_language', targetLanguage)
        .eq('topic', topic);
    return List<Map<String, dynamic>>.from(response);
  }

  /// Create vocabulary entries (bulk)
  Future<void> createVocabulary(List<Map<String, dynamic>> vocabularyData) async {
    await _client.from('vocabulary').insert(vocabularyData);
  }

  /// Get user's vocabulary progress
  Future<List<Map<String, dynamic>>> getUserVocabularyProgress(
      String userId) async {
    final response = await _client
        .from('user_vocabulary')
        .select('*, vocabulary(*)')
        .eq('user_id', userId)
        .order('last_practiced_at', ascending: false);
    return List<Map<String, dynamic>>.from(response);
  }

  /// Update vocabulary progress
  Future<void> updateVocabularyProgress(
      String userId, String vocabularyId, Map<String, dynamic> updates) async {
    final existing = await _client
        .from('user_vocabulary')
        .select()
        .eq('user_id', userId)
        .eq('vocabulary_id', vocabularyId)
        .maybeSingle();

    if (existing == null) {
      await _client.from('user_vocabulary').insert({
        'user_id': userId,
        'vocabulary_id': vocabularyId,
        ...updates,
      });
    } else {
      await _client
          .from('user_vocabulary')
          .update(updates)
          .eq('user_id', userId)
          .eq('vocabulary_id', vocabularyId);
    }
  }

  // ==================== USER PROGRESS ====================

  /// Get user's progress for lesson
  Future<Map<String, dynamic>?> getUserProgress(
      String userId, String lessonId) async {
    final response = await _client
        .from('user_progress')
        .select()
        .eq('user_id', userId)
        .eq('lesson_id', lessonId)
        .maybeSingle();
    return response;
  }

  /// Update user's lesson progress
  Future<void> updateLessonProgress(
      String userId, String lessonId, Map<String, dynamic> updates) async {
    final existing = await getUserProgress(userId, lessonId);

    if (existing == null) {
      await _client.from('user_progress').insert({
        'user_id': userId,
        'lesson_id': lessonId,
        ...updates,
      });
    } else {
      await _client
          .from('user_progress')
          .update(updates)
          .eq('user_id', userId)
          .eq('lesson_id', lessonId);
    }
  }

  /// Get all user progress
  Future<List<Map<String, dynamic>>> getAllUserProgress(String userId) async {
    final response = await _client
        .from('user_progress')
        .select('*, lessons(*)')
        .eq('user_id', userId)
        .order('created_at', ascending: false);
    return List<Map<String, dynamic>>.from(response);
  }

  // ==================== ACTIVITY LOG ====================

  /// Log daily activity
  Future<void> logActivity(String userId, int xpEarned, int lessonsCompleted,
      int timeSpentMinutes) async {
    final today = DateTime.now().toIso8601String().split('T')[0];

    final existing = await _client
        .from('activity_log')
        .select()
        .eq('user_id', userId)
        .eq('activity_date', today)
        .maybeSingle();

    if (existing == null) {
      await _client.from('activity_log').insert({
        'user_id': userId,
        'activity_date': today,
        'xp_earned': xpEarned,
        'lessons_completed': lessonsCompleted,
        'time_spent_minutes': timeSpentMinutes,
      });
    } else {
      await _client
          .from('activity_log')
          .update({
            'xp_earned': existing['xp_earned'] + xpEarned,
            'lessons_completed': existing['lessons_completed'] + lessonsCompleted,
            'time_spent_minutes':
                existing['time_spent_minutes'] + timeSpentMinutes,
          })
          .eq('user_id', userId)
          .eq('activity_date', today);
    }
  }

  /// Get user's activity log
  Future<List<Map<String, dynamic>>> getActivityLog(
      String userId, int days) async {
    final response = await _client
        .from('activity_log')
        .select()
        .eq('user_id', userId)
        .order('activity_date', ascending: false)
        .limit(days);
    return List<Map<String, dynamic>>.from(response);
  }

  // ==================== AI FEEDBACK ====================

  /// Save AI feedback
  Future<void> saveAIFeedback(Map<String, dynamic> feedbackData) async {
    await _client.from('ai_feedback').insert(feedbackData);
  }

  /// Get AI feedback for user
  Future<List<Map<String, dynamic>>> getUserAIFeedback(
      String userId, int limit) async {
    final response = await _client
        .from('ai_feedback')
        .select()
        .eq('user_id', userId)
        .order('created_at', ascending: false)
        .limit(limit);
    return List<Map<String, dynamic>>.from(response);
  }
}
