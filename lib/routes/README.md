# Routing Structure

This folder contains the routing configuration for the MicroQuest app.

## Files

### `app_router.dart`
Central router that contains all route constants and maps them to screen widgets. All navigation goes through this file.

**Example:**
```dart
// ✅ Good
import 'package:microquest/routes/app_router.dart';
Navigator.pushNamed(context, AppRouter.home);

// ❌ Bad
Navigator.pushNamed(context, '/home');
```

## Adding New Routes

1. Add the route constant to `AppRouter` class:
```dart
static const String myNewScreen = '/my-new-screen';
```

2. Add the route case in `generateRoute` method:
```dart
case myNewScreen:
  return MaterialPageRoute(builder: (_) => const MyNewScreen());
```

3. Import and use in your screen:
```dart
import 'package:microquest/routes/app_router.dart';

Navigator.pushNamed(context, AppRouter.myNewScreen);
```

## Current Routes

### Auth & Onboarding
- `/` - Onboarding page
- `/login` - Login screen
- `/signup` - Signup screen

### Main
- `/home` - Main screen with bottom navigation

### Quest
- `/quest` - Quest screen

### Learning
- `/learning-modes` - Learning modes selection
- `/flashcard-learning` - Flashcard learning screen

### Library
- `/create-studyset` - Create study set screen
- `/create-class` - Create class screen

## Navigation Methods

### Push (Navigate to new screen)
```dart
Navigator.pushNamed(context, RouteConstants.screenName);
```

### Push Replacement (Replace current screen)
```dart
Navigator.pushReplacementNamed(context, RouteConstants.screenName);
```

### Pop (Go back)
```dart
Navigator.pop(context);
```

### Pop with result
```dart
Navigator.pop(context, result);
```
