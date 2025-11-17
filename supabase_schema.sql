-- LinguaBridge Universal - Enhanced Database Schema
-- Supports ANY language pair with AI-generated content

-- ============================================================================
-- LANGUAGES TABLE - Master list of all supported languages
-- ============================================================================
CREATE TABLE IF NOT EXISTS languages (
  code TEXT PRIMARY KEY,  -- ISO 639-1 or 639-3 code (e.g., 'en', 'zh', 'es')
  name_en TEXT NOT NULL,  -- English name (e.g., 'Spanish')
  name_native TEXT NOT NULL,  -- Native name (e.g., 'Español')
  is_active BOOLEAN DEFAULT true,
  tts_supported BOOLEAN DEFAULT true,
  ai_generation_supported BOOLEAN DEFAULT true,
  difficulty_score INTEGER CHECK (difficulty_score >= 1 AND difficulty_score <= 10),
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- ============================================================================
-- PROFILES TABLE - Enhanced user profiles
-- ============================================================================
CREATE TABLE IF NOT EXISTS profiles (
  id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
  email TEXT NOT NULL,
  display_name TEXT,
  native_language TEXT NOT NULL REFERENCES languages(code),
  target_language TEXT NOT NULL REFERENCES languages(code),
  avatar TEXT NOT NULL DEFAULT '1',
  xp_total INTEGER DEFAULT 0,
  current_streak INTEGER DEFAULT 0,
  longest_streak INTEGER DEFAULT 0,
  last_active_date DATE,
  proficiency_level TEXT DEFAULT 'beginner' CHECK (proficiency_level IN ('beginner', 'elementary', 'intermediate', 'advanced', 'fluent')),
  learning_goals JSONB DEFAULT '[]'::jsonb,
  preferred_topics JSONB DEFAULT '[]'::jsonb,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- ============================================================================
-- LEARNING PLANS - AI-generated personalized learning paths
-- ============================================================================
CREATE TABLE IF NOT EXISTS learning_plans (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES profiles(id) ON DELETE CASCADE,
  course_id UUID,  -- Will reference courses table
  goals JSONB DEFAULT '[]'::jsonb,
  current_level TEXT NOT NULL,
  target_level TEXT,
  timeline_weeks INTEGER NOT NULL,
  topics TEXT[] DEFAULT ARRAY[]::TEXT[],
  generated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  is_active BOOLEAN DEFAULT true,
  current_week INTEGER DEFAULT 1,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- ============================================================================
-- COURSES TABLE - AI-generated or manual courses
-- ============================================================================
CREATE TABLE IF NOT EXISTS courses (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  native_language TEXT NOT NULL REFERENCES languages(code),
  target_language TEXT NOT NULL REFERENCES languages(code),
  title TEXT NOT NULL,
  description TEXT,
  is_ai_generated BOOLEAN DEFAULT false,
  generation_prompt TEXT,
  difficulty_level TEXT CHECK (difficulty_level IN ('beginner', 'elementary', 'intermediate', 'advanced')),
  estimated_hours INTEGER,
  created_by UUID REFERENCES profiles(id),
  is_public BOOLEAN DEFAULT true,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- ============================================================================
-- UNITS TABLE - Course units/modules
-- ============================================================================
CREATE TABLE IF NOT EXISTS units (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  course_id UUID NOT NULL REFERENCES courses(id) ON DELETE CASCADE,
  title TEXT NOT NULL,
  description TEXT,
  order_index INTEGER NOT NULL,
  topic_category TEXT,
  is_ai_generated BOOLEAN DEFAULT false,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- ============================================================================
-- LESSONS TABLE - Individual lessons within units
-- ============================================================================
CREATE TABLE IF NOT EXISTS lessons (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  unit_id UUID NOT NULL REFERENCES units(id) ON DELETE CASCADE,
  title TEXT NOT NULL,
  description TEXT,
  order_index INTEGER NOT NULL,
  lesson_type TEXT DEFAULT 'standard' CHECK (lesson_type IN ('standard', 'conversation', 'grammar', 'vocabulary', 'pronunciation', 'culture')),
  is_ai_generated BOOLEAN DEFAULT false,
  ai_context JSONB,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- ============================================================================
-- QUESTIONS TABLE - Lesson questions with AI support
-- ============================================================================
CREATE TABLE IF NOT EXISTS questions (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  lesson_id UUID NOT NULL REFERENCES lessons(id) ON DELETE CASCADE,
  type TEXT NOT NULL CHECK (type IN ('mcq', 'match', 'input', 'audio_mcq', 'conversation', 'translation', 'speaking')),
  prompt_native TEXT,
  prompt_target TEXT,
  audio_url TEXT,
  correct_answer TEXT,
  metadata JSONB DEFAULT '{}'::jsonb,
  difficulty INTEGER DEFAULT 1 CHECK (difficulty >= 1 AND difficulty <= 5),
  order_index INTEGER NOT NULL,
  is_ai_generated BOOLEAN DEFAULT false,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- ============================================================================
-- QUESTION OPTIONS TABLE - MCQ options
-- ============================================================================
CREATE TABLE IF NOT EXISTS question_options (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  question_id UUID NOT NULL REFERENCES questions(id) ON DELETE CASCADE,
  text TEXT NOT NULL,
  is_correct BOOLEAN DEFAULT false,
  order_index INTEGER NOT NULL,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- ============================================================================
-- AI CONVERSATIONS - Chat practice history
-- ============================================================================
CREATE TABLE IF NOT EXISTS ai_conversations (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES profiles(id) ON DELETE CASCADE,
  target_language TEXT NOT NULL REFERENCES languages(code),
  topic TEXT,
  difficulty_level TEXT,
  messages JSONB DEFAULT '[]'::jsonb,
  duration_seconds INTEGER,
  words_practiced TEXT[] DEFAULT ARRAY[]::TEXT[],
  grammar_points TEXT[] DEFAULT ARRAY[]::TEXT[],
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- ============================================================================
-- AI FEEDBACK - Detailed feedback on answers
-- ============================================================================
CREATE TABLE IF NOT EXISTS ai_feedback (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES profiles(id) ON DELETE CASCADE,
  lesson_id UUID REFERENCES lessons(id),
  question_id UUID REFERENCES questions(id),
  user_answer TEXT,
  correct_answer TEXT,
  feedback_text TEXT,
  feedback_type TEXT CHECK (feedback_type IN ('grammar', 'vocabulary', 'pronunciation', 'cultural')),
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- ============================================================================
-- VOCABULARY - AI-generated vocabulary lists
-- ============================================================================
CREATE TABLE IF NOT EXISTS vocabulary (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  target_language TEXT NOT NULL REFERENCES languages(code),
  topic TEXT NOT NULL,
  word TEXT NOT NULL,
  translation TEXT NOT NULL,
  pronunciation TEXT,
  example_sentence TEXT,
  notes TEXT,
  difficulty_level TEXT,
  is_ai_generated BOOLEAN DEFAULT true,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  UNIQUE(target_language, topic, word)
);

-- ============================================================================
-- USER VOCABULARY PROGRESS - Track learned words
-- ============================================================================
CREATE TABLE IF NOT EXISTS user_vocabulary (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES profiles(id) ON DELETE CASCADE,
  vocabulary_id UUID NOT NULL REFERENCES vocabulary(id) ON DELETE CASCADE,
  mastery_level INTEGER DEFAULT 0 CHECK (mastery_level >= 0 AND mastery_level <= 5),
  times_practiced INTEGER DEFAULT 0,
  last_practiced_at TIMESTAMP WITH TIME ZONE,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  UNIQUE(user_id, vocabulary_id)
);

-- ============================================================================
-- USER PROGRESS - Track lesson completion
-- ============================================================================
CREATE TABLE IF NOT EXISTS user_progress (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES profiles(id) ON DELETE CASCADE,
  lesson_id UUID NOT NULL REFERENCES lessons(id) ON DELETE CASCADE,
  status TEXT DEFAULT 'not_started' CHECK (status IN ('not_started', 'in_progress', 'completed')),
  score INTEGER,
  xp_earned INTEGER DEFAULT 0,
  completed_at TIMESTAMP WITH TIME ZONE,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  UNIQUE(user_id, lesson_id)
);

-- ============================================================================
-- LANGUAGE PAIR STATISTICS - Analytics
-- ============================================================================
CREATE TABLE IF NOT EXISTS language_pair_stats (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  native_language TEXT NOT NULL REFERENCES languages(code),
  target_language TEXT NOT NULL REFERENCES languages(code),
  total_learners INTEGER DEFAULT 0,
  total_lessons_generated INTEGER DEFAULT 0,
  avg_completion_rate DECIMAL(5,2),
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  UNIQUE(native_language, target_language)
);

-- ============================================================================
-- ACTIVITY LOG - Track daily activity for streaks
-- ============================================================================
CREATE TABLE IF NOT EXISTS activity_log (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES profiles(id) ON DELETE CASCADE,
  activity_date DATE NOT NULL,
  xp_earned INTEGER DEFAULT 0,
  lessons_completed INTEGER DEFAULT 0,
  time_spent_minutes INTEGER DEFAULT 0,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  UNIQUE(user_id, activity_date)
);

-- ============================================================================
-- INDEXES for performance
-- ============================================================================
CREATE INDEX IF NOT EXISTS idx_profiles_target_language ON profiles(target_language);
CREATE INDEX IF NOT EXISTS idx_courses_languages ON courses(native_language, target_language);
CREATE INDEX IF NOT EXISTS idx_lessons_unit ON lessons(unit_id);
CREATE INDEX IF NOT EXISTS idx_questions_lesson ON questions(lesson_id);
CREATE INDEX IF NOT EXISTS idx_user_progress_user ON user_progress(user_id);
CREATE INDEX IF NOT EXISTS idx_user_progress_lesson ON user_progress(lesson_id);
CREATE INDEX IF NOT EXISTS idx_ai_conversations_user ON ai_conversations(user_id);
CREATE INDEX IF NOT EXISTS idx_vocabulary_language_topic ON vocabulary(target_language, topic);
CREATE INDEX IF NOT EXISTS idx_activity_log_user_date ON activity_log(user_id, activity_date DESC);

-- ============================================================================
-- ROW LEVEL SECURITY (RLS) POLICIES
-- ============================================================================

-- Profiles
ALTER TABLE profiles ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Users can view own profile" ON profiles FOR SELECT USING (auth.uid() = id);
CREATE POLICY "Users can update own profile" ON profiles FOR UPDATE USING (auth.uid() = id);
CREATE POLICY "Users can insert own profile" ON profiles FOR INSERT WITH CHECK (auth.uid() = id);

-- Learning Plans
ALTER TABLE learning_plans ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Users can view own learning plans" ON learning_plans FOR SELECT USING (auth.uid() = user_id);
CREATE POLICY "Users can create own learning plans" ON learning_plans FOR INSERT WITH CHECK (auth.uid() = user_id);
CREATE POLICY "Users can update own learning plans" ON learning_plans FOR UPDATE USING (auth.uid() = user_id);

-- Courses
ALTER TABLE courses ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Public courses are viewable by everyone" ON courses FOR SELECT USING (is_public = true);
CREATE POLICY "Users can view own courses" ON courses FOR SELECT USING (auth.uid() = created_by);
CREATE POLICY "Users can create courses" ON courses FOR INSERT WITH CHECK (auth.uid() = created_by);

-- Units (inherit from courses)
ALTER TABLE units ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Units are viewable if course is viewable" ON units FOR SELECT USING (
  EXISTS (
    SELECT 1 FROM courses WHERE courses.id = units.course_id AND courses.is_public = true
  )
);

-- Lessons (inherit from units/courses)
ALTER TABLE lessons ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Lessons are viewable if course is viewable" ON lessons FOR SELECT USING (
  EXISTS (
    SELECT 1 FROM units
    JOIN courses ON courses.id = units.course_id
    WHERE units.id = lessons.unit_id AND courses.is_public = true
  )
);

-- Questions (inherit from lessons)
ALTER TABLE questions ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Questions are viewable if lesson is viewable" ON questions FOR SELECT USING (
  EXISTS (
    SELECT 1 FROM lessons
    JOIN units ON units.id = lessons.unit_id
    JOIN courses ON courses.id = units.course_id
    WHERE lessons.id = questions.lesson_id AND courses.is_public = true
  )
);

-- Question Options
ALTER TABLE question_options ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Question options are viewable if question is viewable" ON question_options FOR SELECT USING (
  EXISTS (
    SELECT 1 FROM questions
    JOIN lessons ON lessons.id = questions.lesson_id
    JOIN units ON units.id = lessons.unit_id
    JOIN courses ON courses.id = units.course_id
    WHERE questions.id = question_options.question_id AND courses.is_public = true
  )
);

-- AI Conversations
ALTER TABLE ai_conversations ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Users can view own conversations" ON ai_conversations FOR SELECT USING (auth.uid() = user_id);
CREATE POLICY "Users can create own conversations" ON ai_conversations FOR INSERT WITH CHECK (auth.uid() = user_id);

-- AI Feedback
ALTER TABLE ai_feedback ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Users can view own feedback" ON ai_feedback FOR SELECT USING (auth.uid() = user_id);
CREATE POLICY "Users can create own feedback" ON ai_feedback FOR INSERT WITH CHECK (auth.uid() = user_id);

-- Vocabulary
ALTER TABLE vocabulary ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Vocabulary is viewable by everyone" ON vocabulary FOR SELECT USING (true);

-- User Vocabulary Progress
ALTER TABLE user_vocabulary ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Users can view own vocabulary progress" ON user_vocabulary FOR SELECT USING (auth.uid() = user_id);
CREATE POLICY "Users can create own vocabulary progress" ON user_vocabulary FOR INSERT WITH CHECK (auth.uid() = user_id);
CREATE POLICY "Users can update own vocabulary progress" ON user_vocabulary FOR UPDATE USING (auth.uid() = user_id);

-- User Progress
ALTER TABLE user_progress ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Users can view own progress" ON user_progress FOR SELECT USING (auth.uid() = user_id);
CREATE POLICY "Users can create own progress" ON user_progress FOR INSERT WITH CHECK (auth.uid() = user_id);
CREATE POLICY "Users can update own progress" ON user_progress FOR UPDATE USING (auth.uid() = user_id);

-- Activity Log
ALTER TABLE activity_log ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Users can view own activity" ON activity_log FOR SELECT USING (auth.uid() = user_id);
CREATE POLICY "Users can create own activity" ON activity_log FOR INSERT WITH CHECK (auth.uid() = user_id);
CREATE POLICY "Users can update own activity" ON activity_log FOR UPDATE USING (auth.uid() = user_id);

-- Languages (public read access)
ALTER TABLE languages ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Languages are viewable by everyone" ON languages FOR SELECT USING (true);

-- Language Pair Stats (public read access)
ALTER TABLE language_pair_stats ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Language pair stats are viewable by everyone" ON language_pair_stats FOR SELECT USING (true);

-- ============================================================================
-- SEED DATA - Popular Languages
-- ============================================================================
INSERT INTO languages (code, name_en, name_native, difficulty_score) VALUES
  ('en', 'English', 'English', 1),
  ('es', 'Spanish', 'Español', 2),
  ('fr', 'French', 'Français', 3),
  ('de', 'German', 'Deutsch', 4),
  ('it', 'Italian', 'Italiano', 2),
  ('pt', 'Portuguese', 'Português', 2),
  ('zh', 'Chinese (Mandarin)', '中文', 8),
  ('ja', 'Japanese', '日本語', 9),
  ('ko', 'Korean', '한국어', 7),
  ('ar', 'Arabic', 'العربية', 8),
  ('ru', 'Russian', 'Русский', 7),
  ('hi', 'Hindi', 'हिन्दी', 6),
  ('th', 'Thai', 'ภาษาไทย', 8),
  ('vi', 'Vietnamese', 'Tiếng Việt', 6),
  ('lo', 'Lao', 'ພາສາລາວ', 7),
  ('fil', 'Filipino', 'Filipino', 4),
  ('my', 'Burmese', 'မြန်မာဘာသာ', 8),
  ('id', 'Indonesian', 'Bahasa Indonesia', 3),
  ('tr', 'Turkish', 'Türkçe', 5),
  ('pl', 'Polish', 'Polski', 6),
  ('nl', 'Dutch', 'Nederlands', 3),
  ('sv', 'Swedish', 'Svenska', 3),
  ('no', 'Norwegian', 'Norsk', 3),
  ('da', 'Danish', 'Dansk', 3),
  ('fi', 'Finnish', 'Suomi', 6),
  ('cs', 'Czech', 'Čeština', 5),
  ('el', 'Greek', 'Ελληνικά', 6),
  ('he', 'Hebrew', 'עברית', 7),
  ('uk', 'Ukrainian', 'Українська', 6),
  ('ro', 'Romanian', 'Română', 4),
  ('hu', 'Hungarian', 'Magyar', 7),
  ('sk', 'Slovak', 'Slovenčina', 5),
  ('bg', 'Bulgarian', 'Български', 6),
  ('hr', 'Croatian', 'Hrvatski', 5),
  ('sr', 'Serbian', 'Српски', 5),
  ('bn', 'Bengali', 'বাংলা', 6),
  ('ta', 'Tamil', 'தமிழ்', 7),
  ('te', 'Telugu', 'తెలుగు', 7),
  ('mr', 'Marathi', 'मराठी', 6),
  ('ur', 'Urdu', 'اردو', 6),
  ('fa', 'Persian', 'فارسی', 7),
  ('sw', 'Swahili', 'Kiswahili', 4),
  ('am', 'Amharic', 'አማርኛ', 7),
  ('km', 'Khmer', 'ភាសាខ្មែរ', 8),
  ('ms', 'Malay', 'Bahasa Melayu', 3)
ON CONFLICT (code) DO NOTHING;

-- ============================================================================
-- FUNCTIONS for automatic updates
-- ============================================================================

-- Update updated_at timestamp
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$ language 'plpgsql';

-- Trigger for profiles
CREATE TRIGGER update_profiles_updated_at BEFORE UPDATE ON profiles
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

-- Trigger for language_pair_stats
CREATE TRIGGER update_language_pair_stats_updated_at BEFORE UPDATE ON language_pair_stats
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

-- ============================================================================
-- SCHEMA COMPLETE
-- ============================================================================
