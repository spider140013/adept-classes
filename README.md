# Adept Classes - Flutter Android App

A Flutter-based Android app for the Adept Classes e-learning platform.

## Features

- User Authentication (Login/Register)
- Browse Courses
- My Enrolled Courses
- Video Player with Progress Tracking
- Quiz System with Results
- User Profile Management
- Push Notifications
- Hindi Language Support

## Setup Instructions

### Prerequisites

1. Flutter SDK (3.16.0 or higher)
2. Android Studio with Flutter plugin
3. Android SDK

### Configuration

1. Open `lib/utils/constants.dart`
2. Update the `baseUrl` to point to your PHP backend:
   ```dart
   static const String baseUrl = 'https://your-domain.com';
   ```

### Running the App

1. Open the project in Android Studio
2. Run `flutter pub get` to install dependencies
3. Connect an Android device or start an emulator
4. Run the app using `flutter run`

### Building APK

```bash
flutter build apk --release
```

The APK will be available at `build/app/outputs/flutter-apk/app-release.apk`

## API Endpoints

The app uses the following API endpoints:

- `/api/auth.php` - Authentication (login, register, profile)
- `/api/courses.php` - Course listing and details
- `/api/videos.php` - Video content and progress
- `/api/quiz.php` - Quiz questions and submissions
- `/api/notifications.php` - User notifications

## Project Structure

```
lib/
├── main.dart              # App entry point
├── models/               # Data models
│   ├── user.dart
│   └── course.dart
├── providers/            # State management
│   ├── auth_provider.dart
│   └── course_provider.dart
├── screens/              # UI screens
│   ├── splash_screen.dart
│   ├── login_screen.dart
│   ├── home_screen.dart
│   ├── course_list_screen.dart
│   ├── course_detail_screen.dart
│   ├── my_courses_screen.dart
│   ├── watch_screen.dart
│   ├── quiz_screen.dart
│   └── profile_screen.dart
├── services/             # API services
│   └── api_service.dart
├── utils/               # Utilities
│   └── constants.dart
└── widgets/             # Reusable widgets
    ├── app_drawer.dart
    └── course_card.dart
```

## Notes

- Google Authentication and Payment features are not implemented yet
- Update the base URL in constants.dart before building
- The app uses Provider for state management
- Video playback uses video_player package with Chewie UI
