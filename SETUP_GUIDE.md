# 🚀 LinguaBridge Universal - Complete Setup Guide

This guide will walk you through setting up LinguaBridge Universal from scratch.

## Table of Contents
1. [Prerequisites](#prerequisites)
2. [Flutter Setup](#flutter-setup)
3. [Supabase Setup](#supabase-setup)
4. [OpenAI Setup](#openai-setup)
5. [Project Configuration](#project-configuration)
6. [Running the App](#running-the-app)
7. [Troubleshooting](#troubleshooting)

## Prerequisites

### Required Software
- **Flutter SDK** (>=3.0.0): [Install Flutter](https://flutter.dev/docs/get-started/install)
- **Git**: [Install Git](https://git-scm.com/downloads)
- **Code Editor**: VS Code, Android Studio, or IntelliJ IDEA
- **Android Studio** (for Android development)
- **Xcode** (for iOS development, macOS only)

### Required Accounts
- **Supabase Account**: [Sign up](https://supabase.com)
- **OpenAI Account**: [Sign up](https://platform.openai.com)

## Flutter Setup

### 1. Install Flutter

**macOS:**
```bash
# Download Flutter SDK
git clone https://github.com/flutter/flutter.git -b stable
export PATH="$PATH:`pwd`/flutter/bin"

# Add to ~/.zshrc or ~/.bash_profile permanently
echo 'export PATH="$PATH:$HOME/flutter/bin"' >> ~/.zshrc
```

**Windows:**
1. Download Flutter SDK from [flutter.dev](https://flutter.dev)
2. Extract to `C:\flutter`
3. Add `C:\flutter\bin` to PATH

**Linux:**
```bash
sudo snap install flutter --classic
```

### 2. Verify Flutter Installation

```bash
flutter doctor
```

Fix any issues reported by `flutter doctor`.

### 3. Install IDE Extensions

**VS Code:**
- Flutter extension
- Dart extension

**Android Studio:**
- Flutter plugin
- Dart plugin

## Supabase Setup

### 1. Create a New Project

1. Go to [supabase.com](https://supabase.com) and sign in
2. Click "New Project"
3. Fill in:
   - **Name**: LinguaBridge
   - **Database Password**: (save this securely)
   - **Region**: Choose closest to your users
4. Click "Create new project"
5. Wait for project to be ready (~2 minutes)

### 2. Set Up Database Schema

1. In Supabase dashboard, go to **SQL Editor**
2. Open the `supabase_schema.sql` file from this repository
3. Copy the entire content
4. Paste into SQL Editor
5. Click **Run** to execute
6. Verify all tables were created:
   - Go to **Table Editor**
   - You should see: languages, profiles, courses, units, lessons, questions, etc.

### 3. Get API Credentials

1. Go to **Settings** → **API**
2. Copy these values:
   - **Project URL** (e.g., `https://xxxxx.supabase.co`)
   - **anon public** key (under Project API keys)

### 4. Enable Email Authentication

1. Go to **Authentication** → **Providers**
2. Enable **Email** provider
3. Configure email settings (or use default)

### 5. (Optional) Set Up Storage

If you plan to store audio files:

1. Go to **Storage**
2. Create a new bucket: `audio`
3. Set bucket to **Public**
4. Create policy for public read access

## OpenAI Setup

### 1. Create OpenAI Account

1. Go to [platform.openai.com](https://platform.openai.com)
2. Sign up or sign in
3. Verify your email and phone number

### 2. Add Payment Method

1. Go to **Settings** → **Billing**
2. Add payment method
3. Set usage limits to prevent unexpected charges:
   - Recommended: $50/month soft limit
   - Hard limit: $100/month

### 3. Generate API Key

1. Go to **API Keys**
2. Click **Create new secret key**
3. Name it: "LinguaBridge Development"
4. Copy the key (you won't see it again!)
5. Store it securely

### 4. Choose Model

- **Development**: Use `gpt-3.5-turbo` (cheaper, faster)
- **Production**: Use `gpt-4` (better quality)
- **Best**: Use `gpt-4` for complex tasks, `gpt-3.5-turbo` for simple ones

## Project Configuration

### 1. Clone Repository

```bash
git clone https://github.com/yourusername/linguabridge.git
cd linguabridge
```

### 2. Install Dependencies

```bash
flutter pub get
```

### 3. Configure Environment Variables

Create a `.env` file in the root directory:

```env
# Supabase Configuration
SUPABASE_URL=https://your-project-id.supabase.co
SUPABASE_ANON_KEY=your-anon-key-here

# OpenAI Configuration
OPENAI_API_KEY=sk-your-api-key-here
OPENAI_MODEL=gpt-4
OPENAI_FALLBACK_MODEL=gpt-3.5-turbo
```

**Important**: Never commit the `.env` file to version control!

### 4. Generate Code

Generate Freezed and Riverpod code:

```bash
flutter pub run build_runner build --delete-conflicting-outputs
```

You may see warnings for missing `.freezed.dart` files - this is normal.

### 5. Verify Configuration

Create a test file to verify setup:

```dart
// test/setup_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

void main() {
  test('Environment variables are loaded', () async {
    await dotenv.load(fileName: '.env');
    expect(dotenv.env['SUPABASE_URL'], isNotNull);
    expect(dotenv.env['SUPABASE_ANON_KEY'], isNotNull);
    expect(dotenv.env['OPENAI_API_KEY'], isNotNull);
  });
}
```

Run: `flutter test test/setup_test.dart`

## Running the App

### Run on Emulator/Simulator

**Android:**
```bash
# Start Android emulator
flutter emulators --launch <emulator-id>

# Run app
flutter run
```

**iOS (macOS only):**
```bash
# Start iOS simulator
open -a Simulator

# Run app
flutter run
```

### Run on Physical Device

**Android:**
1. Enable Developer Options on device
2. Enable USB Debugging
3. Connect device via USB
4. Run: `flutter run`

**iOS:**
1. Open Xcode
2. Connect iPhone via USB
3. Trust computer on iPhone
4. Run: `flutter run`

### Run on Web

```bash
flutter run -d chrome
```

## Troubleshooting

### Common Issues

#### 1. "Unable to find suitable version for package"

**Solution:**
```bash
flutter clean
flutter pub get
flutter pub run build_runner build --delete-conflicting-outputs
```

#### 2. Supabase Connection Error

**Symptoms:** "Failed to connect to Supabase"

**Solutions:**
- Verify `.env` file has correct URL and key
- Check Supabase project is running (not paused)
- Verify internet connection
- Check Supabase dashboard for any issues

#### 3. OpenAI API Rate Limit

**Symptoms:** "Rate limit exceeded"

**Solutions:**
- Wait and retry
- Check OpenAI dashboard for usage
- Increase rate limits
- Implement request caching

#### 4. Code Generation Errors

**Symptoms:** "Missing .freezed.dart file"

**Solution:**
```bash
flutter pub run build_runner clean
flutter pub run build_runner build --delete-conflicting-outputs
```

#### 5. TTS Not Working

**Symptoms:** Text-to-speech doesn't play

**Solutions:**
- Android: Ensure Google TTS is installed
- iOS: Check system TTS settings
- Verify language is supported by device
- Check volume is not muted

#### 6. Build Failed on iOS

**Symptoms:** Build errors in Xcode

**Solutions:**
```bash
cd ios
pod deintegrate
pod install
cd ..
flutter clean
flutter run
```

#### 7. Database Schema Issues

**Symptoms:** "Table does not exist" or "Column not found"

**Solution:**
- Re-run `supabase_schema.sql` in SQL Editor
- Verify all tables were created
- Check RLS policies are enabled

### Performance Issues

#### App is Slow

**Solutions:**
1. Enable release mode: `flutter run --release`
2. Check for unnecessary rebuilds
3. Optimize images and assets
4. Use caching for AI responses
5. Implement pagination

#### High OpenAI Costs

**Solutions:**
1. Implement aggressive caching
2. Use `gpt-3.5-turbo` instead of `gpt-4`
3. Reduce max_tokens in API calls
4. Batch similar requests
5. Add request rate limiting

### Getting Help

If you're still stuck:

1. **Check Issues**: Search existing [GitHub issues](https://github.com/yourusername/linguabridge/issues)
2. **Create Issue**: Open a new issue with:
   - Error message
   - Steps to reproduce
   - Your environment (OS, Flutter version, etc.)
   - Screenshots if applicable
3. **Discord**: Join our [Discord community](https://discord.gg/linguabridge)
4. **Stack Overflow**: Tag questions with `linguabridge` and `flutter`

## Development Workflow

### Daily Development

```bash
# 1. Pull latest changes
git pull origin main

# 2. Install dependencies
flutter pub get

# 3. Generate code
flutter pub run build_runner watch

# 4. Run app
flutter run

# 5. Run tests
flutter test

# 6. Check code quality
flutter analyze
```

### Before Committing

```bash
# Format code
flutter format .

# Run tests
flutter test

# Check for issues
flutter analyze

# Commit
git add .
git commit -m "Your message"
git push
```

## Next Steps

Once setup is complete:

1. ✅ **Run the app** - Verify everything works
2. 📖 **Read the README** - Understand the architecture
3. 🎨 **Explore features** - Try creating a learning plan
4. 🔧 **Customize** - Modify themes, add languages
5. 🚀 **Deploy** - Build for production

## Additional Resources

- [Flutter Documentation](https://flutter.dev/docs)
- [Supabase Documentation](https://supabase.com/docs)
- [OpenAI API Reference](https://platform.openai.com/docs)
- [Riverpod Documentation](https://riverpod.dev)
- [Freezed Documentation](https://pub.dev/packages/freezed)

---

**Ready to start learning languages with AI?** 🌍

If you found this guide helpful, please star the repository! ⭐
