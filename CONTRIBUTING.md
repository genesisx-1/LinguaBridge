# Contributing to LinguaBridge Universal

Thank you for your interest in contributing to LinguaBridge! We welcome contributions from everyone.

## Code of Conduct

By participating in this project, you agree to maintain a respectful and inclusive environment for all contributors.

## How to Contribute

### Reporting Bugs

If you find a bug, please create an issue with:
- A clear, descriptive title
- Steps to reproduce the issue
- Expected behavior vs actual behavior
- Screenshots (if applicable)
- Device/platform information
- Flutter and Dart versions

### Suggesting Features

We love feature suggestions! Please create an issue with:
- A clear description of the feature
- Use cases and benefits
- Any implementation ideas you have

### Pull Requests

1. **Fork the repository**
   ```bash
   git clone https://github.com/yourusername/linguabridge.git
   cd linguabridge
   ```

2. **Create a feature branch**
   ```bash
   git checkout -b feature/your-feature-name
   ```

3. **Make your changes**
   - Write clean, readable code
   - Follow the existing code style
   - Add comments for complex logic
   - Update documentation as needed

4. **Test your changes**
   ```bash
   flutter test
   flutter analyze
   ```

5. **Commit your changes**
   ```bash
   git commit -m "Add: descriptive commit message"
   ```

   Use conventional commit messages:
   - `Add: ` for new features
   - `Fix: ` for bug fixes
   - `Update: ` for updates to existing features
   - `Remove: ` for removing code/features
   - `Refactor: ` for code refactoring
   - `Docs: ` for documentation changes

6. **Push to your fork**
   ```bash
   git push origin feature/your-feature-name
   ```

7. **Create a Pull Request**
   - Provide a clear description of the changes
   - Reference any related issues
   - Include screenshots for UI changes

## Development Setup

### Prerequisites
- Flutter SDK (>=3.0.0)
- Dart (>=3.0.0)
- Git
- A code editor (VS Code, Android Studio, or IntelliJ IDEA)

### Local Setup

1. **Clone the repository**
   ```bash
   git clone https://github.com/yourusername/linguabridge.git
   cd linguabridge
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Set up environment variables**
   - Copy `.env` and add your credentials
   - See README.md for required environment variables

4. **Generate code**
   ```bash
   flutter pub run build_runner build --delete-conflicting-outputs
   ```

5. **Run the app**
   ```bash
   flutter run
   ```

## Coding Standards

### Dart Style Guide
- Follow the [official Dart style guide](https://dart.dev/guides/language/effective-dart/style)
- Use `flutter format` before committing
- Run `flutter analyze` and fix all warnings

### Code Organization
```
lib/
├── common/           # Shared code
├── features/         # Feature modules
│   └── feature_name/
│       ├── data/     # Data layer
│       ├── domain/   # Business logic
│       └── presentation/  # UI
└── main.dart
```

### Naming Conventions
- **Files**: `snake_case.dart`
- **Classes**: `PascalCase`
- **Variables/Functions**: `camelCase`
- **Constants**: `SCREAMING_SNAKE_CASE`
- **Private members**: `_leadingUnderscore`

### State Management
- Use Riverpod for state management
- Use code generation with `@riverpod` annotation
- Keep providers in separate files

### Comments
- Use `///` for public API documentation
- Use `//` for implementation comments
- Write comments for complex logic
- Update comments when code changes

### Testing
- Write tests for new features
- Maintain test coverage above 80%
- Use descriptive test names
- Group related tests

```dart
void main() {
  group('FeatureName', () {
    test('should do something', () {
      // Arrange
      // Act
      // Assert
    });
  });
}
```

## Project Structure Guidelines

### Adding a New Feature

1. Create feature folder structure:
   ```
   lib/features/feature_name/
   ├── data/
   │   ├── models/
   │   └── repositories/
   ├── domain/
   │   ├── entities/
   │   └── use_cases/
   └── presentation/
       ├── providers/
       ├── screens/
       └── widgets/
   ```

2. Create data models using Freezed:
   ```dart
   @freezed
   class ModelName with _$ModelName {
     const factory ModelName({
       required String id,
       required String name,
     }) = _ModelName;

     factory ModelName.fromJson(Map<String, dynamic> json) =>
         _$ModelNameFromJson(json);
   }
   ```

3. Create providers using Riverpod:
   ```dart
   @riverpod
   class FeatureNotifier extends _$FeatureNotifier {
     @override
     FutureOr<State> build() async {
       // Initial state
     }
   }
   ```

### Adding a New Service

1. Create service in `lib/common/services/`
2. Document all public methods
3. Add error handling
4. Create provider for the service
5. Add tests

## Database Changes

When modifying the database schema:

1. Update `supabase_schema.sql`
2. Document the changes in your PR
3. Provide migration scripts if needed
4. Update related models and services

## Documentation

- Update README.md for major changes
- Add inline documentation for public APIs
- Update CHANGELOG.md with your changes
- Include examples for new features

## Review Process

1. All PRs require at least one review
2. Address review feedback promptly
3. Keep PRs focused and reasonably sized
4. Update your PR based on feedback
5. Once approved, a maintainer will merge

## Getting Help

- **Issues**: Check existing issues first
- **Discussions**: Use GitHub Discussions for questions
- **Discord**: Join our community server
- **Email**: contact@linguabridge.app

## Recognition

Contributors will be:
- Listed in README.md
- Acknowledged in release notes
- Invited to our contributors Discord channel

Thank you for contributing to LinguaBridge! 🎉
