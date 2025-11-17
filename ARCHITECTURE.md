# 🏗️ LinguaBridge Architecture

This document describes the technical architecture of LinguaBridge Universal.

## Table of Contents
1. [Overview](#overview)
2. [System Architecture](#system-architecture)
3. [Frontend Architecture](#frontend-architecture)
4. [Backend Architecture](#backend-architecture)
5. [AI Integration](#ai-integration)
6. [Data Flow](#data-flow)
7. [Security](#security)

## Overview

LinguaBridge uses a modern, scalable architecture:
- **Frontend**: Flutter (cross-platform)
- **Backend**: Supabase (PostgreSQL + Auth + Storage + Realtime)
- **AI**: OpenAI GPT-4 for content generation
- **State Management**: Riverpod with code generation
- **Navigation**: GoRouter

## System Architecture

```
┌─────────────────────────────────────────────────────────────┐
│                     Flutter Application                      │
│  ┌────────────┐  ┌────────────┐  ┌────────────────────────┐ │
│  │    UI      │  │  Business  │  │   Data Layer           │ │
│  │  Widgets   │←→│   Logic    │←→│  (Repositories)        │ │
│  │  Screens   │  │  Providers │  │                        │ │
│  └────────────┘  └────────────┘  └────────────────────────┘ │
└─────────────────────────────────────────────────────────────┘
                           ↓
         ┌─────────────────┴─────────────────┐
         ↓                                   ↓
┌─────────────────┐              ┌──────────────────┐
│    Supabase     │              │   OpenAI API     │
│  ┌───────────┐  │              │                  │
│  │PostgreSQL │  │              │  GPT-4 Engine    │
│  ├───────────┤  │              │                  │
│  │   Auth    │  │              │  Content         │
│  ├───────────┤  │              │  Generation      │
│  │  Storage  │  │              │                  │
│  ├───────────┤  │              └──────────────────┘
│  │ Realtime  │  │
│  └───────────┘  │
└─────────────────┘
```

## Frontend Architecture

### Layer Structure

```
lib/
├── common/                 # Shared across features
│   ├── models/            # Data models (Freezed)
│   ├── services/          # Core services
│   ├── widgets/           # Reusable widgets
│   ├── utils/             # Utility functions
│   └── constants/         # App constants
│
└── features/              # Feature modules
    └── feature_name/
        ├── data/
        │   ├── models/           # Feature-specific models
        │   └── repositories/     # Data access layer
        │
        ├── domain/
        │   ├── entities/         # Business objects
        │   └── use_cases/        # Business logic
        │
        └── presentation/
            ├── providers/        # State management
            ├── screens/          # Screen widgets
            └── widgets/          # Feature widgets
```

### State Management (Riverpod)

#### Provider Types

1. **Provider** - For immutable values
```dart
@riverpod
String apiKey(ApiKeyRef ref) => dotenv.env['OPENAI_API_KEY'] ?? '';
```

2. **FutureProvider** - For async operations
```dart
@riverpod
Future<List<Language>> languages(LanguagesRef ref) async {
  return await ref.read(supabaseServiceProvider).getLanguages();
}
```

3. **StreamProvider** - For streams
```dart
@riverpod
Stream<User?> authState(AuthStateRef ref) {
  return Supabase.instance.client.auth.onAuthStateChange.map((data) => data.session?.user);
}
```

4. **NotifierProvider** - For mutable state
```dart
@riverpod
class Counter extends _$Counter {
  @override
  int build() => 0;

  void increment() => state++;
}
```

### Navigation (GoRouter)

```dart
final router = GoRouter(
  routes: [
    GoRoute(
      path: '/',
      builder: (context, state) => const SplashScreen(),
    ),
    GoRoute(
      path: '/onboarding',
      builder: (context, state) => const OnboardingScreen(),
      routes: [
        GoRoute(
          path: 'native-language',
          builder: (context, state) => const LanguageSelectionScreen(isNative: true),
        ),
        GoRoute(
          path: 'target-language',
          builder: (context, state) => const LanguageSelectionScreen(isNative: false),
        ),
      ],
    ),
    GoRoute(
      path: '/home',
      builder: (context, state) => const HomeScreen(),
    ),
  ],
);
```

## Backend Architecture

### Supabase Services

#### 1. Authentication
- Email/password authentication
- OAuth providers (Google, Apple, etc.)
- JWT-based sessions
- Automatic token refresh

#### 2. Database (PostgreSQL)
- Row Level Security (RLS) for data isolation
- Foreign key constraints
- Indexes for performance
- JSONB for flexible data

#### 3. Storage
- Audio file storage
- Image storage (avatars, assets)
- Public/private buckets

#### 4. Realtime
- Subscribe to database changes
- Live leaderboard updates
- Real-time collaboration features

### Database Schema

```sql
-- Core tables
languages          -- Master list of supported languages
profiles           -- User profiles
learning_plans     -- AI-generated learning paths
courses            -- Course structures
units              -- Course units
lessons            -- Individual lessons
questions          -- Lesson questions
question_options   -- MCQ options

-- AI features
ai_conversations   -- Chat history
ai_feedback        -- Detailed feedback
vocabulary         -- Vocabulary lists
user_vocabulary    -- User's vocabulary progress

-- Progress tracking
user_progress      -- Lesson completion
activity_log       -- Daily activity
language_pair_stats -- Analytics
```

### Row Level Security (RLS)

Every table has RLS policies:

```sql
-- Example: Users can only see their own profile
CREATE POLICY "Users can view own profile"
ON profiles FOR SELECT
USING (auth.uid() = id);

-- Example: Public courses are viewable by everyone
CREATE POLICY "Public courses are viewable"
ON courses FOR SELECT
USING (is_public = true);
```

## AI Integration

### OpenAI Service Architecture

```
┌──────────────────────────────────────────────────────┐
│             OpenAI Service                            │
├──────────────────────────────────────────────────────┤
│                                                       │
│  generateLearningPlan()   ──→  GPT-4                │
│  generateLesson()         ──→  GPT-4                │
│  getChatResponse()        ──→  GPT-4                │
│  evaluateAnswer()         ──→  GPT-4                │
│  generateVocabulary()     ──→  GPT-4                │
│  translate()              ──→  GPT-3.5-Turbo        │
│  explainGrammar()         ──→  GPT-4                │
│                                                       │
└──────────────────────────────────────────────────────┘
```

### AI Prompts

#### Learning Plan Generation
```
Input:
- Native language
- Target language
- Proficiency level
- Goals
- Interests
- Timeline

Output (JSON):
{
  "weeks": [
    {
      "week_number": 1,
      "theme": "Basics and Greetings",
      "topics": [...],
      "vocabulary": [...],
      "grammar": [...]
    }
  ]
}
```

#### Lesson Generation
```
Input:
- Language pair
- Topic
- Difficulty level
- Lesson type

Output (JSON):
{
  "lesson_title": "...",
  "questions": [
    {
      "type": "mcq",
      "prompt": "...",
      "options": [...],
      "correct_answer": "...",
      "explanation": "..."
    }
  ]
}
```

### Caching Strategy

To reduce API costs and improve performance:

1. **Database Caching**
   - Store generated lessons in database
   - Mark with `is_ai_generated` flag
   - Reuse for similar requests

2. **In-Memory Caching**
   ```dart
   @riverpod
   class VocabularyCache extends _$VocabularyCache {
     final _cache = <String, List<VocabularyWord>>{};

     List<VocabularyWord>? get(String topic, String language) {
       return _cache['$language:$topic'];
     }

     void save(String topic, String language, List<VocabularyWord> words) {
       _cache['$language:$topic'] = words;
     }
   }
   ```

3. **Progressive Generation**
   - Generate first lesson immediately
   - Generate remaining lessons in background
   - Show loading state for unavailable content

## Data Flow

### Example: Starting a Lesson

```
1. User taps lesson
   ↓
2. LessonScreen loads
   ↓
3. Provider fetches lesson data
   ↓
4. Check if lesson exists in database
   ↓
5. If not, generate with AI
   ↓
6. Store in database
   ↓
7. Display lesson UI
   ↓
8. User answers questions
   ↓
9. Evaluate with AI (for open-ended questions)
   ↓
10. Save progress to database
    ↓
11. Update XP and streak
    ↓
12. Show results screen
```

### Example: AI Conversation

```
1. User opens conversation screen
   ↓
2. AI sends greeting in target language
   ↓
3. User types/speaks response
   ↓
4. Send to OpenAI API with conversation history
   ↓
5. Receive AI response
   ↓
6. Display response with TTS option
   ↓
7. User can translate or hear pronunciation
   ↓
8. Conversation continues...
   ↓
9. Save conversation history to database
```

## Security

### API Key Protection

1. **Environment Variables**
   - Store in `.env` file
   - Never commit to version control
   - Use different keys for dev/prod

2. **Server-Side Calls**
   - Use Supabase Edge Functions for sensitive operations
   - Proxy OpenAI calls through backend
   - Implement rate limiting

3. **Row Level Security**
   - PostgreSQL RLS on all tables
   - Users can only access their own data
   - Public content explicitly marked

### Authentication Flow

```
1. User signs up/signs in
   ↓
2. Supabase Auth generates JWT
   ↓
3. JWT stored securely on device
   ↓
4. JWT sent with every API request
   ↓
5. Supabase validates JWT
   ↓
6. RLS policies enforce access control
   ↓
7. Auto-refresh before expiry
```

### Data Privacy

- User data encrypted at rest
- Conversations stored securely
- Option to delete all data
- GDPR compliant

## Performance Optimization

### 1. Lazy Loading
```dart
// Load lessons on demand
@riverpod
Future<List<Lesson>> lessonsForUnit(LessonsForUnitRef ref, String unitId) async {
  return await ref.read(supabaseServiceProvider).getLessonsForUnit(unitId);
}
```

### 2. Pagination
```dart
// Load leaderboard in pages
Future<List<Profile>> getLeaderboard(int page, int pageSize) async {
  return await supabase
    .from('profiles')
    .select()
    .order('xp_total', ascending: false)
    .range(page * pageSize, (page + 1) * pageSize - 1);
}
```

### 3. Image Optimization
- Use `cached_network_image` for remote images
- Compress images before upload
- Use appropriate image formats (WebP)

### 4. Code Splitting
- Lazy load feature modules
- Use deferred loading for large packages

### 5. Database Indexing
```sql
-- Index frequently queried columns
CREATE INDEX idx_user_progress_user ON user_progress(user_id);
CREATE INDEX idx_activity_log_user_date ON activity_log(user_id, activity_date DESC);
```

## Testing Strategy

### Unit Tests
- Test business logic
- Test utility functions
- Test data models

### Widget Tests
- Test UI components
- Test user interactions
- Test state changes

### Integration Tests
- Test complete user flows
- Test API integration
- Test database operations

### Example Test Structure
```dart
void main() {
  group('OpenAIService', () {
    late OpenAIService service;

    setUp(() {
      service = OpenAIService(apiKey: 'test-key');
    });

    test('generates learning plan', () async {
      final plan = await service.generateLearningPlan(
        nativeLanguage: 'en',
        targetLanguage: 'es',
        proficiencyLevel: 'beginner',
        goals: ['travel'],
        interests: ['food'],
        weeksToLearn: 12,
      );

      expect(plan, isA<Map<String, dynamic>>());
      expect(plan['weeks'], isNotEmpty);
    });
  });
}
```

## Deployment

### Build Process

**Android:**
```bash
flutter build appbundle --release
```

**iOS:**
```bash
flutter build ipa --release
```

**Web:**
```bash
flutter build web --release
```

### Environment Configuration

```dart
enum Environment { development, staging, production }

class Config {
  static Environment get environment {
    const env = String.fromEnvironment('ENV', defaultValue: 'development');
    return Environment.values.byName(env);
  }

  static String get apiUrl {
    switch (environment) {
      case Environment.development:
        return 'http://localhost:54321';
      case Environment.staging:
        return 'https://staging.linguabridge.app';
      case Environment.production:
        return 'https://api.linguabridge.app';
    }
  }
}
```

## Monitoring and Analytics

### Error Tracking
- Sentry for crash reporting
- Custom error boundaries
- Detailed error logs

### Analytics
- Track user engagement
- Monitor AI generation costs
- Track completion rates
- A/B testing for features

### Performance Monitoring
- Track app startup time
- Monitor API response times
- Track memory usage
- Monitor battery impact

## Future Enhancements

### Technical Improvements
1. **Offline Mode**
   - Cache lessons locally
   - Sync when online
   - Queue AI requests

2. **Real-time Collaboration**
   - Study groups
   - Live tutoring sessions
   - Peer review

3. **Advanced AI**
   - Fine-tuned models for specific languages
   - Voice recognition and pronunciation feedback
   - Image recognition for vocabulary

4. **Scalability**
   - Microservices architecture
   - Distributed caching (Redis)
   - CDN for static assets

---

**Architecture Version**: 1.0
**Last Updated**: 2024
