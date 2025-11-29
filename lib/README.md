# MicroQuest Architecture Documentation

This document describes the clean architecture implementation for the MicroQuest application.

## Architecture Overview

The application follows **Clean Architecture** principles with strict layer separation and dependency inversion. The architecture consists of four main layers:

```
┌─────────────────────────────────────────────────────────┐
│                  Presentation Layer                      │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐  │
│  │   Screens    │  │   Widgets    │  │  Design Sys  │  │
│  └──────────────┘  └──────────────┘  └──────────────┘  │
└─────────────────────────────────────────────────────────┘
                         ↓
┌─────────────────────────────────────────────────────────┐
│              State Management Layer                      │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐  │
│  │AuthProvider  │  │LessonProvider│  │ ClassProvider│  │
│  └──────────────┘  └──────────────┘  └──────────────┘  │
└─────────────────────────────────────────────────────────┘
                         ↓
┌─────────────────────────────────────────────────────────┐
│                Repository Layer                          │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐  │
│  │AuthRepo      │  │LessonRepo    │  │  ClassRepo   │  │
│  └──────────────┘  └──────────────┘  └──────────────┘  │
└─────────────────────────────────────────────────────────┘
                         ↓
┌─────────────────────────────────────────────────────────┐
│                    API Layer                             │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐  │
│  │  AuthApi     │  │  LessonApi   │  │   ClassApi   │  │
│  └──────────────┘  └──────────────┘  └──────────────┘  │
└─────────────────────────────────────────────────────────┘
                         ↓
                   Firebase SDK
```

### Key Architectural Decisions

1. **Firebase SDK Isolation**: All Firebase SDK calls are contained exclusively in the API layer. No other layer imports Firebase types.

2. **Data Transfer Objects (DTOs)**: API layer returns DTOs instead of Firebase types, ensuring complete decoupling from Firebase.

3. **Business Logic Separation**: All business logic, validation, and data transformation happens in the Repository layer.

4. **State Management**: Providers only manage UI state and delegate all business operations to Repositories.

5. **Design System**: Centralized design system with reusable components ensures UI consistency.

6. **Type-Safe Navigation**: Centralized navigation service with route guards prevents navigation errors.

## Layer Components

### 1. API Layer (`lib/api/`)
**Responsibility**: Wrapper for Firebase SDK, returns DTOs instead of Firebase types.

**Structure**:
```
lib/api/
├── dtos/                      # Data Transfer Objects
│   ├── auth_dto.dart         # UserDataDto, UserCredentialDto
│   ├── lesson_dto.dart       # LessonDataDto, LessonListDto
│   ├── user_dto.dart         # UserProgressDto
│   └── class_dto.dart        # ClassDataDto
├── auth_api.dart             # Firebase Auth operations
├── lesson_api.dart           # Firestore lesson operations
├── user_api.dart             # User data operations
└── class_api.dart            # Class data operations
```

**Key Points**:
- Only layer that imports Firebase SDK
- Converts Firebase types to DTOs before returning
- Handles Firebase-specific error codes
- No business logic, only data access

### 2. Repository Layer (`lib/repositories/`)
**Responsibility**: Business logic, validation, and data transformation.

**Structure**:
```
lib/repositories/
├── mappers/                   # DTO to Model conversion
│   ├── user_mapper.dart
│   ├── lesson_mapper.dart
│   └── class_mapper.dart
├── validators/                # Business validation rules
│   ├── auth_validator.dart
│   ├── lesson_validator.dart
│   └── class_validator.dart
├── auth_repository.dart       # Auth business logic
├── lesson_repository.dart     # Lesson business logic
├── user_repository.dart       # User business logic
└── class_repository.dart      # Class business logic
```

**Key Points**:
- No Firebase imports
- Receives DTOs from API layer
- Uses mappers to convert DTOs to domain models
- Uses validators for business rules
- Throws domain-specific exceptions

### 3. State Management Layer (`lib/providers/`)
**Responsibility**: UI state management and coordination.

**Structure**:
```
lib/providers/
├── base/
│   ├── base_provider.dart     # Common provider functionality
│   ├── provider_state.dart    # Generic state wrapper
│   └── error_handler.dart     # Centralized error handling
├── auth_provider.dart         # Auth state
├── lesson_provider.dart       # Lesson state
├── user_provider.dart         # User state
└── class_provider.dart        # Class state
```

**Key Points**:
- Extends BaseProvider for common functionality
- Uses ProviderState<T> for consistent state management
- No business logic, only state coordination
- Delegates all operations to Repository layer
- Notifies listeners on state changes

### 4. Presentation Layer (`lib/screens/` & `lib/widgets/`)
**Responsibility**: UI rendering and user interaction.

**Structure**:
```
lib/
├── screens/                   # Feature screens
│   ├── auth/                 # Login, Signup
│   ├── home/                 # Home screen
│   ├── library/              # Library, Create Class/Lesson
│   ├── learning/             # Learning modes, Flashcards
│   ├── profile/              # User profile
│   ├── leaderboard/          # Rankings
│   └── quest/                # Daily quests
├── widgets/                   # Reusable components
│   ├── common/               # AppScaffold, LoadingIndicator, ErrorView
│   ├── buttons/              # PrimaryButton, SecondaryButton, FabMenu
│   ├── cards/                # LessonCard, ClassCard, UserCard
│   ├── forms/                # AppTextField, AppTextArea
│   └── dialogs/              # ConfirmationDialog, ShareCodeDialog
└── core/
    ├── constants/            # Design system constants
    │   ├── app_colors.dart
    │   ├── app_text_styles.dart
    │   └── app_dimensions.dart
    └── errors/               # Error handling
        ├── app_exception.dart
        ├── error_handler.dart
        └── error_messages.dart
```

**Key Points**:
- Consumes Provider state via Consumer widgets
- Uses design system components for consistency
- No business logic or Firebase code
- Delegates actions to Providers

### 5. Navigation (`lib/routes/`)
**Responsibility**: Type-safe navigation and routing.

**Structure**:
```
lib/routes/
├── app_router.dart           # Route generation
├── route_names.dart          # Route constants
├── navigation_service.dart   # Navigation helper methods
└── route_guards.dart         # Argument validation
```

**Key Points**:
- Centralized route management
- Type-safe navigation methods
- Route guards prevent invalid navigation
- Global navigator key for programmatic navigation

### 6. Models (`lib/models/`)
**Responsibility**: Domain models with JSON serialization.

**Models**:
- **user_model.dart**: User data and profile
- **lesson_model.dart**: Lesson content
- **card_model.dart**: Flashcard data
- **class_model.dart**: Class/group data
- **user_progress_model.dart**: Learning progress tracking

**Key Points**:
- Immutable data classes
- JSON serialization support
- No business logic
- Used across all layers except API (which uses DTOs)

## Data Flow

### Authentication Flow Example
```
User taps "Sign In" button
    ↓
Screen calls authProvider.signIn(email, password)
    ↓
AuthProvider sets state to loading
    ↓
AuthProvider calls authRepository.signInWithEmail(email, password)
    ↓
AuthRepository validates email and password format (AuthValidator)
    ↓
AuthRepository calls authApi.signInWithEmail(email, password)
    ↓
AuthApi calls Firebase Auth SDK
    ↓
Firebase returns UserCredential
    ↓
AuthApi converts to UserDataDto
    ↓
AuthApi returns UserDataDto to Repository
    ↓
AuthRepository uses UserMapper to convert DTO to UserModel
    ↓
AuthRepository returns UserModel to Provider
    ↓
AuthProvider updates state with user data
    ↓
AuthProvider notifies listeners
    ↓
Screen rebuilds with new state
```

### Data Fetching Flow Example
```
Screen initializes and calls lessonProvider.fetchPublicLessons()
    ↓
LessonProvider sets state to loading
    ↓
LessonProvider calls lessonRepository.getPublicLessons()
    ↓
LessonRepository calls lessonApi.getPublicLessons()
    ↓
LessonApi queries Firestore
    ↓
Firestore returns QuerySnapshot
    ↓
LessonApi converts to LessonListDto
    ↓
LessonApi returns LessonListDto to Repository
    ↓
LessonRepository uses LessonMapper to convert DTOs to LessonModels
    ↓
LessonRepository returns List<LessonModel> to Provider
    ↓
LessonProvider updates state with lessons
    ↓
LessonProvider notifies listeners
    ↓
Screen rebuilds with lesson list
```

### Error Handling Flow
```
Error occurs at any layer
    ↓
Layer catches exception
    ↓
API Layer: Converts Firebase errors to DTOs with error info
Repository Layer: Validates and throws domain exceptions
Provider Layer: Catches exceptions and updates error state
    ↓
ErrorHandler provides user-friendly messages
    ↓
Provider notifies listeners with error state
    ↓
Screen displays ErrorView widget with message and retry option
```

## Design System

The application uses a centralized design system for UI consistency:

### Colors (`lib/core/constants/app_colors.dart`)
- **Background colors**: Primary, secondary, card backgrounds
- **Primary colors**: Blue theme with light/dark variants
- **Text colors**: Primary, secondary, hint text
- **Status colors**: Success, error, warning, info
- **Border colors**: Light and dark borders

### Typography (`lib/core/constants/app_text_styles.dart`)
- **Heading1**: 24px, bold - Main titles
- **Heading2**: 20px, bold - Section titles
- **Body1**: 16px - Primary text
- **Body2**: 14px - Secondary text
- **Caption**: 12px - Small text, hints

### Dimensions (`lib/core/constants/app_dimensions.dart`)
- **Padding**: Small (8), Medium (16), Large (24)
- **Border radius**: Small (8), Medium (12), Large (16)
- **Icon sizes**: Small (20), Medium (24), Large (32)

### Reusable Components

**Common Widgets**:
- `AppScaffold`: Consistent screen structure with AppBar
- `LoadingIndicator`: Standardized loading UI
- `ErrorView`: Error display with retry functionality
- `EmptyStateView`: Empty state with icon and message
- `ConfirmationDialog`: Reusable confirmation dialogs

**Buttons**:
- `PrimaryButton`: Main action buttons with loading state
- `SecondaryButton`: Secondary actions with outlined style
- `FabMenu`: Floating action button with menu options

**Cards**:
- `LessonCard`: Display lesson information
- `ClassCard`: Display class information
- `UserCard`: Display user/member information
- `StatCard`: Display statistics

**Forms**:
- `AppTextField`: Styled text input with validation
- `AppTextArea`: Multi-line text input
- `FormSection`: Section wrapper for forms

## Usage Examples

### Using Providers with ProviderState

```dart
class LoginScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Consumer<AuthProvider>(
      builder: (context, authProvider, child) {
        // Access state through ProviderState wrapper
        final authState = authProvider.authState;
        
        return AppScaffold(
          title: 'Đăng Nhập',
          body: Column(
            children: [
              AppTextField(
                controller: emailController,
                labelText: 'Email',
                keyboardType: TextInputType.emailAddress,
              ),
              AppTextField(
                controller: passwordController,
                labelText: 'Mật khẩu',
                obscureText: true,
              ),
              PrimaryButton(
                text: 'Đăng Nhập',
                isLoading: authState.isLoading,
                onPressed: () async {
                  await authProvider.signIn(
                    email: emailController.text,
                    password: passwordController.text,
                  );
                  
                  if (authState.isSuccess) {
                    NavigationService.pushReplacement(RouteNames.home);
                  }
                },
              ),
              if (authState.isError)
                ErrorView(
                  message: authState.errorMessage ?? 'Đã xảy ra lỗi',
                  onRetry: () => authProvider.clearError(),
                ),
            ],
          ),
        );
      },
    );
  }
}
```

### Using Reusable Widgets

```dart
class LibraryScreen extends StatefulWidget {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<LessonProvider>(context, listen: false)
          .fetchPublicLessons();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<LessonProvider>(
      builder: (context, lessonProvider, child) {
        final lessonsState = lessonProvider.publicLessonsState;
        
        return AppScaffold(
          title: 'Thư Viện',
          body: _buildBody(lessonsState),
          floatingActionButton: FabMenu(
            items: [
              FabMenuItem(
                icon: Icons.add,
                label: 'Tạo Bài Học',
                onTap: () => NavigationService.toCreateStudySet(),
              ),
              FabMenuItem(
                icon: Icons.class_,
                label: 'Tạo Lớp Học',
                onTap: () => NavigationService.toCreateClass(),
              ),
            ],
          ),
        );
      },
    );
  }
  
  Widget _buildBody(ProviderState<List<LessonModel>> state) {
    if (state.isLoading) {
      return const LoadingIndicator();
    }
    
    if (state.isError) {
      return ErrorView(
        message: state.errorMessage ?? 'Không thể tải dữ liệu',
        onRetry: () => lessonProvider.fetchPublicLessons(),
      );
    }
    
    if (!state.hasData || state.data!.isEmpty) {
      return EmptyStateView(
        icon: Icons.library_books,
        message: 'Chưa có bài học nào',
      );
    }
    
    return ListView.builder(
      itemCount: state.data!.length,
      itemBuilder: (context, index) {
        final lesson = state.data![index];
        return LessonCard(
          lesson: lesson,
          onTap: () => NavigationService.toLearningModes(lesson),
        );
      },
    );
  }
}
```

### Using Type-Safe Navigation

```dart
// Navigate to class details
NavigationService.toClassDetails(classModel);

// Navigate to learning modes
NavigationService.toLearningModes(lessonModel);

// Navigate to flashcard learning
NavigationService.toFlashcardLearning(
  lesson: lessonModel,
  cards: cardsList,
);

// Go back
NavigationService.pop();

// Replace current route
NavigationService.pushReplacement(RouteNames.home);
```

### Creating Custom Validators

```dart
// In lib/repositories/validators/lesson_validator.dart
class LessonValidator {
  static String? validateTitle(String title) {
    if (title.trim().isEmpty) {
      return ErrorMessages.emptyTitle;
    }
    if (title.trim().length < 3) {
      return ErrorMessages.shortTitle;
    }
    return null;
  }
  
  static String? validateDescription(String description) {
    if (description.trim().isEmpty) {
      return ErrorMessages.emptyDescription;
    }
    return null;
  }
}
```

### Creating Custom Mappers

```dart
// In lib/repositories/mappers/lesson_mapper.dart
class LessonMapper {
  static LessonModel fromDto(LessonDataDto dto) {
    return LessonModel(
      id: dto.id,
      title: dto.data['title'] ?? '',
      description: dto.data['description'] ?? '',
      creatorId: dto.data['creatorId'] ?? '',
      category: dto.data['category'] ?? '',
      isPublic: dto.data['isPublic'] ?? false,
      createdAt: _parseTimestamp(dto.data['createdAt']),
      updatedAt: _parseTimestamp(dto.data['updatedAt']),
      totalCards: dto.data['totalCards'] ?? 0,
      studyCount: dto.data['studyCount'] ?? 0,
      tags: List<String>.from(dto.data['tags'] ?? []),
    );
  }
  
  static DateTime _parseTimestamp(dynamic timestamp) {
    if (timestamp == null) return DateTime.now();
    if (timestamp is Timestamp) return timestamp.toDate();
    if (timestamp is DateTime) return timestamp;
    return DateTime.now();
  }
}
```

## Error Handling

### Multi-Layer Error Handling Strategy

**API Layer**:
- Catches Firebase exceptions
- Converts to DTOs with error information
- No error message formatting

**Repository Layer**:
- Validates business rules
- Throws domain-specific exceptions (AuthException, ValidationException, DataException)
- Uses ErrorHandler to convert Firebase errors to user-friendly messages

**Provider Layer**:
- Catches all exceptions
- Updates ProviderState with error information
- Notifies listeners to update UI

**Presentation Layer**:
- Displays ErrorView widget with user-friendly messages
- Provides retry functionality
- Shows appropriate error states

### Error Messages

All error messages are centralized in `lib/core/errors/error_messages.dart` with Vietnamese localization:
- Authentication errors (weak password, email in use, wrong password)
- Validation errors (empty fields, format issues)
- Data errors (permission denied, not found)
- Network errors (no internet, timeout)

## Best Practices

### Layer Separation
- **Never import Firebase in Repository, Provider, or UI layers**
- **Use DTOs to transfer data between API and Repository**
- **Keep business logic only in Repository layer**
- **Providers should only coordinate state, not contain logic**

### State Management
- Extend BaseProvider for common functionality
- Use ProviderState<T> wrapper for consistent state handling
- Always check disposal state before notifying listeners
- Use executeWithLoading helper for async operations

### UI Development
- Use design system components (AppScaffold, PrimaryButton, etc.)
- Reference AppColors, AppTextStyles, AppDimensions constants
- Never hardcode colors or styles
- Use Consumer widgets for reactive UI

### Navigation
- Use NavigationService for type-safe navigation
- Validate arguments with RouteGuards before navigation
- Use RouteNames constants instead of string literals
- Handle navigation errors gracefully

### Validation
- Validate at Repository layer using Validator classes
- Throw ValidationException for business rule violations
- Provide clear, localized error messages
- Validate early to fail fast

### Data Mapping
- Use Mapper classes to convert DTOs to Models
- Handle null values and provide defaults
- Parse Timestamps correctly
- Keep mapping logic separate from business logic

## Testing Strategy

### Unit Tests
- **Repository Tests**: Test business logic, validation, and mapping
- **Provider Tests**: Test state management and coordination
- **Validator Tests**: Test validation rules
- **Mapper Tests**: Test DTO to Model conversion

### Widget Tests
- **Component Tests**: Test reusable widgets (buttons, cards, forms)
- **Screen Tests**: Test screen rendering and user interactions
- **Error State Tests**: Test loading, error, and empty states

### Integration Tests
- **Flow Tests**: Test complete user flows (signup, create class, learning)
- **Navigation Tests**: Test navigation between screens
- **State Persistence Tests**: Test data persistence across navigation

### Mocking Strategy
- Mock API layer for Repository tests
- Mock Repository layer for Provider tests
- Mock Provider for Widget tests
- Use real implementations for Integration tests

## Performance Optimization

### Widget Optimization
- Use const constructors where possible
- Minimize widget rebuilds with proper Consumer usage
- Extract static widgets to avoid rebuilds
- Use ListView.builder for long lists

### Data Optimization
- Implement pagination for large datasets
- Cache frequently accessed data in Providers
- Use Firestore offline persistence
- Optimize Firestore queries with proper indexes

### State Optimization
- Clear unused state when navigating away
- Dispose controllers and listeners properly
- Use ProviderState to avoid multiple loading flags
- Batch state updates when possible

## Security Considerations

### Input Validation
- Validate all user input at Repository layer
- Sanitize data before sending to Firebase
- Check for SQL injection patterns (even in NoSQL)
- Validate file uploads and sizes

### Authentication
- Never store passwords in plain text
- Use Firebase Auth for secure authentication
- Implement proper session management
- Handle token expiration gracefully

### Data Access
- Implement proper Firestore security rules
- Validate user permissions at API layer
- Never expose sensitive data in error messages
- Log security events for monitoring

## Troubleshooting

### Common Issues

**Firebase imports in Repository**:
- Solution: Remove Firebase imports, use DTOs from API layer

**Multiple loading states in Provider**:
- Solution: Use ProviderState<T> wrapper instead of individual flags

**Hardcoded colors/styles**:
- Solution: Use AppColors, AppTextStyles, AppDimensions constants

**Navigation with string literals**:
- Solution: Use NavigationService methods and RouteNames constants

**Duplicate widget code**:
- Solution: Extract to reusable components in lib/widgets/

**Business logic in UI**:
- Solution: Move to Repository layer, call via Provider

## Migration Guide

### For New Developers

1. **Read this document thoroughly**
2. **Understand the layer separation rules**
3. **Review existing code examples**
4. **Follow the established patterns**
5. **Ask questions when unsure**

### Adding New Features

1. **Create DTO in API layer** (if new data structure)
2. **Create Mapper in Repository layer**
3. **Create Validator in Repository layer**
4. **Implement Repository methods with business logic**
5. **Add Provider methods for state management**
6. **Create reusable widgets if needed**
7. **Implement screen using design system components**
8. **Add navigation routes if needed**
9. **Write tests for all layers**

### Refactoring Existing Code

1. **Identify Firebase imports outside API layer**
2. **Create DTOs for data transfer**
3. **Extract business logic to Repository**
4. **Move validation to Validator classes**
5. **Simplify Provider to use ProviderState**
6. **Replace duplicate UI code with reusable widgets**
7. **Update navigation to use NavigationService**
8. **Add tests for refactored code**

This architecture ensures maintainability, testability, and scalability while keeping the codebase clean and organized.