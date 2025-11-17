# 🌍 LinguaBridge Universal

**AI-Powered Language Learning for ANY Language**

LinguaBridge Universal is a revolutionary language learning platform that uses AI to generate personalized learning paths for any language pair. No more waiting for manual content creation - start learning any language immediately with AI-generated lessons, conversation practice, and instant feedback.

## ✨ Key Features

### 🤖 AI-Powered Content Generation
- **Dynamic Lesson Creation**: AI generates lessons tailored to your interests and proficiency level
- **Personalized Learning Plans**: Custom curriculum based on your goals, timeline, and preferred topics
- **Smart Feedback**: Detailed, context-aware feedback on your answers with grammar explanations
- **Conversation Practice**: Chat with AI tutor in your target language at appropriate difficulty level

### 🌐 Universal Language Support
- **45+ Languages**: Support for major world languages and growing
- **Any Language Pair**: Learn from any native language to any target language
- **Multi-Language Learning**: Track progress in multiple languages simultaneously
- **Text-to-Speech**: Native pronunciation for all supported languages

### 📚 Comprehensive Learning
- **Varied Question Types**: MCQ, fill-in-blank, translation, audio comprehension, speaking practice
- **Vocabulary Builder**: AI-generated vocabulary lists organized by topic
- **Grammar Explanations**: On-demand grammar help with examples
- **Cultural Context**: Learn cultural nuances and usage notes

### 📊 Progress Tracking
- **XP System**: Earn experience points for completing lessons
- **Streak Tracking**: Build daily learning habits
- **Statistics Dashboard**: Visualize your learning progress
- **Leaderboard**: Compete with other learners

## 🏗️ Architecture

### Tech Stack
- **Frontend**: Flutter (Dart)
- **Backend**: Supabase (PostgreSQL + Auth + Storage)
- **AI**: OpenAI GPT-4 for content generation
- **State Management**: Riverpod 2.x with code generation
- **Navigation**: GoRouter
- **Text-to-Speech**: flutter_tts
- **Speech Recognition**: speech_to_text

### Project Structure
```
lib/
├── common/
│   ├── models/           # Data models (Language, Profile, etc.)
│   ├── services/         # Services (OpenAI, TTS, Supabase)
│   ├── widgets/          # Reusable widgets
│   ├── utils/            # Utility functions
│   └── constants/        # App constants
├── features/
│   ├── auth/             # Authentication
│   ├── profile/          # User profile & settings
│   ├── home/             # Home screen
│   ├── language_selector/# Language selection
│   ├── lesson_generator/ # AI lesson generation
│   ├── lesson/           # Lesson UI
│   ├── ai_tutor/         # AI conversation
│   ├── quiz/             # Quiz/assessment
│   ├── leaderboard/      # Leaderboard
│   └── settings/         # App settings
└── main.dart
```

## 🚀 Getting Started

### Prerequisites
- Flutter SDK (>=3.0.0)
- Dart (>=3.0.0)
- Supabase account
- OpenAI API key

### Installation

1. **Clone the repository**
   ```bash
   git clone https://github.com/yourusername/linguabridge.git
   cd linguabridge
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Set up Supabase**
   - Create a new project at [supabase.com](https://supabase.com)
   - Run the SQL schema from `supabase_schema.sql` in your Supabase SQL editor
   - Get your project URL and anon key

4. **Configure environment variables**
   - Copy `.env` file and fill in your credentials:
   ```env
   SUPABASE_URL=your_supabase_project_url
   SUPABASE_ANON_KEY=your_supabase_anon_key
   OPENAI_API_KEY=your_openai_api_key
   OPENAI_MODEL=gpt-4
   ```

5. **Generate code**
   ```bash
   flutter pub run build_runner build --delete-conflicting-outputs
   ```

6. **Run the app**
   ```bash
   flutter run
   ```

## 📱 Features Walkthrough

### 1. Onboarding Flow
- **Language Selection**: Choose your native language and target language from 45+ options
- **Proficiency Assessment**: Select your current level (Beginner to Advanced)
- **Goal Setting**: Define learning goals (Travel, Work, Education, etc.)
- **Interest Selection**: Choose topics you're interested in (Food, Sports, Technology, etc.)
- **Timeline**: Set your desired learning timeline (4-52 weeks)

### 2. AI Learning Plan Generation
The app uses OpenAI GPT-4 to generate a personalized learning plan:
- Weekly themes aligned with your goals
- 5-7 topics per week
- 20-30 vocabulary words per week
- Grammar points to cover
- Cultural notes and context

### 3. Lessons
Each lesson includes:
- Multiple question types (MCQ, input, translation, audio)
- Real-time feedback
- XP rewards
- Progress tracking

### 4. AI Conversation Practice
- Natural conversation with AI tutor
- Appropriate difficulty level
- Gentle error correction
- Follow-up questions to continue conversation
- Voice input/output support

### 5. Vocabulary Builder
- AI-generated vocabulary lists by topic
- Pronunciation guides
- Example sentences
- Usage notes
- Flashcard practice mode

## 🎨 Customization

### Adding New Languages
To add a new language to the database:

```sql
INSERT INTO languages (code, name_en, name_native, difficulty_score) VALUES
  ('language_code', 'English Name', 'Native Name', difficulty_1_to_10);
```

### Customizing AI Prompts
AI prompts can be customized in `lib/common/services/openai_service.dart`:
- Learning plan generation
- Lesson creation
- Conversation responses
- Answer evaluation
- Vocabulary generation

### Theme Customization
Modify the theme in `lib/main.dart`:
```dart
ThemeData(
  colorScheme: ColorScheme.fromSeed(
    seedColor: const Color(0xFF6366F1), // Change primary color
  ),
  // ... other theme properties
)
```

## 💰 Cost Considerations

### OpenAI API Costs (GPT-4)
Approximate costs per operation:
- Learning plan generation: ~$0.10
- Lesson generation: ~$0.05
- Conversation exchange: ~$0.02
- Answer evaluation: ~$0.01

**Estimated cost per user per month**: $5-10

### Cost Optimization Strategies
1. **Caching**: Store AI-generated content to avoid regeneration
2. **Model Selection**: Use GPT-3.5-turbo for simpler tasks
3. **Batch Requests**: Combine multiple requests where possible
4. **Rate Limiting**: Implement per-user limits
5. **Progressive Disclosure**: Generate content on-demand rather than all at once

## 🔐 Security & Privacy

### Row Level Security (RLS)
All database tables use Supabase RLS policies to ensure:
- Users can only access their own data
- Public content is accessible to all
- Private learning plans remain private

### API Key Protection
- Never commit `.env` file to version control
- Use Supabase Edge Functions for sensitive operations
- Implement rate limiting on API calls

## 🧪 Testing

### Run Tests
```bash
flutter test
```

### Test Coverage
```bash
flutter test --coverage
```

## 📦 Building for Production

### Android
```bash
flutter build apk --release
# or
flutter build appbundle --release
```

### iOS
```bash
flutter build ios --release
```

### Web
```bash
flutter build web --release
```

## 🗺️ Roadmap

### Phase 1: Core Features (Current)
- ✅ AI-powered lesson generation
- ✅ Universal language support
- ✅ Personalized learning plans
- ✅ Basic conversation practice
- ✅ Vocabulary builder

### Phase 2: Enhanced Features
- [ ] Advanced speaking practice with pronunciation analysis
- [ ] Collaborative learning (study groups)
- [ ] Offline mode
- [ ] Native mobile apps (currently Flutter)
- [ ] More question types (matching, ordering, etc.)

### Phase 3: Monetization
- [ ] Premium subscription tier
- [ ] Unlimited AI conversations
- [ ] Advanced analytics
- [ ] Certificate generation
- [ ] Corporate/enterprise plans

### Phase 4: Community
- [ ] User-generated content
- [ ] Community lessons sharing
- [ ] Native speaker tutoring marketplace
- [ ] Language exchange matching

## 🤝 Contributing

Contributions are welcome! Please follow these steps:

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

## 📄 License

This project is licensed under the MIT License - see the LICENSE file for details.

## 🙏 Acknowledgments

- OpenAI for GPT-4 API
- Supabase for backend infrastructure
- Flutter team for the amazing framework
- Contributors and testers

## 📧 Contact

- **Email**: support@linguabridge.app
- **Website**: https://linguabridge.app
- **Twitter**: @linguabridge
- **Discord**: [Join our community](https://discord.gg/linguabridge)

## 🌟 Star History

If you find this project useful, please consider giving it a star on GitHub!

---

**Built with ❤️ by the LinguaBridge team**

*Making language learning accessible to everyone, everywhere.*
