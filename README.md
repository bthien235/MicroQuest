# 🚀 MicroQuest

Hệ thống học tập vi mô (microlearning) kết hợp trò chơi hóa (gamification) - ứng dụng mobile học tập hiệu quả và vui nhộn.

## 📱 Tính Năng Chính

- **📚 Học Tập Vi Mô**: Các bài học ngắn gọn, dễ tiêu hóa
- **🎮 Gamification**: Hệ thống XP, level, streak, và thành tích
- **🏆 Bảng Xếp Hạng**: Cạnh tranh với bạn bè và toàn cầu
- **👥 Xã Hội**: Kết bạn, xem tiến độ của bạn
- **📊 Theo Dõi Tiến Độ**: Thống kê chi tiết về học tập
- **⚡ Thử Thách Hàng Ngày**: Nhiệm vụ hàng ngày để duy trì streak

## 🛠️ Công Nghệ

- **Frontend**: Flutter (Dart)
- **Backend**: Firebase (Authentication, Firestore)
- **Database**: Firestore Real-time Database
- **Platform**: Android, iOS, Web

## 🏗️ Kiến Trúc

Dự án tuân theo **Clean Architecture** với phân tách rõ ràng giữa các tầng:

```
Presentation Layer (UI)
    ↓
State Management Layer (Providers)
    ↓
Repository Layer (Business Logic)
    ↓
API Layer (Firebase Wrapper)
    ↓
Firebase SDK
```

### Quyết Định Kiến Trúc Chính

#### 1. Firebase SDK Isolation (Cách ly Firebase SDK)
**Quyết định**: Tất cả Firebase SDK calls được giới hạn hoàn toàn trong API layer.

**Lý do**:
- Giảm coupling với Firebase - dễ dàng chuyển sang backend khác nếu cần
- Dễ test - có thể mock API layer mà không cần Firebase
- Tránh Firebase types lan tỏa ra toàn bộ codebase
- Tăng maintainability - thay đổi Firebase chỉ ảnh hưởng API layer

**Implementation**: API layer trả về DTOs (Data Transfer Objects) thay vì Firebase types như `DocumentSnapshot`, `QuerySnapshot`, `UserCredential`.

#### 2. Data Transfer Objects (DTOs)
**Quyết định**: API layer sử dụng DTOs để transfer data giữa API và Repository layer.

**Lý do**:
- Decoupling hoàn toàn khỏi Firebase types
- DTOs chỉ chứa data, không có behavior
- Dễ serialize/deserialize
- Repository layer không cần import Firebase

**Implementation**: Mỗi Firebase type có DTO tương ứng (UserDataDto, LessonDataDto, ClassDataDto).

#### 3. Business Logic Separation
**Quyết Định**: Tất cả business logic tập trung trong Repository layer.

**Lý do**:
- Single Responsibility Principle - mỗi layer có trách nhiệm rõ ràng
- Dễ test business logic độc lập
- Tránh duplicate logic giữa các Provider
- Centralized validation và data transformation

**Implementation**: Repository sử dụng Validators cho validation và Mappers cho data transformation.

#### 4. Design System
**Quyết Định**: Centralized design system với reusable components và constants.

**Lý do**:
- UI consistency across toàn bộ app
- Giảm code duplication
- Dễ maintain và update UI
- Faster development với pre-built components

**Implementation**: `lib/core/constants/` chứa colors, text styles, dimensions. `lib/widgets/` chứa reusable components.

#### 5. Type-Safe Navigation
**Quyết Định**: Centralized navigation service với type-safe methods và route guards.

**Lý do**:
- Tránh navigation errors do invalid arguments
- Type safety - compiler catch errors
- Centralized navigation logic
- Easier to refactor routes

**Implementation**: `NavigationService` với typed methods, `RouteGuards` validate arguments trước khi navigate.

#### 6. State Management với ProviderState
**Quyết Định**: Generic `ProviderState<T>` wrapper thay vì multiple loading flags.

**Lý do**:
- Consistent state management pattern
- Giảm boilerplate code
- Easier to handle loading/success/error states
- Type-safe state access

**Implementation**: `ProviderState<T>` với `LoadingState` enum và helper methods.

Chi tiết kiến trúc: Xem [lib/README.md](lib/README.md)

## 📁 Cấu Trúc Dự Án

```
lib/
├── main.dart                    # Entry point
├── api/                         # Firebase wrapper layer
│   ├── dtos/                   # Data Transfer Objects
│   ├── auth_api.dart
│   ├── lesson_api.dart
│   ├── user_api.dart
│   └── class_api.dart
├── repositories/                # Business logic layer
│   ├── mappers/                # DTO to Model conversion
│   ├── validators/             # Business validation
│   ├── auth_repository.dart
│   ├── lesson_repository.dart
│   ├── user_repository.dart
│   └── class_repository.dart
├── providers/                   # State management layer
│   ├── base/                   # Base provider classes
│   ├── auth_provider.dart
│   ├── lesson_provider.dart
│   ├── user_provider.dart
│   └── class_provider.dart
├── screens/                     # UI screens
│   ├── auth/                   # Authentication screens
│   ├── home/                   # Home screen
│   ├── profile/                # User profile
│   ├── leaderboard/            # Rankings
│   ├── learning/               # Learning modes
│   ├── library/                # Lesson library
│   ├── quest/                  # Daily quests
│   └── welcome/                # Onboarding
├── widgets/                     # Reusable UI components
│   ├── common/                 # Common widgets
│   ├── buttons/                # Button components
│   ├── cards/                  # Card components
│   ├── forms/                  # Form components
│   └── dialogs/                # Dialog components
├── routes/                      # Navigation
│   ├── app_router.dart
│   ├── route_names.dart
│   ├── navigation_service.dart
│   └── route_guards.dart
├── core/                        # Core utilities
│   ├── constants/              # Design system constants
│   └── errors/                 # Error handling
├── models/                      # Domain models
└── services/                    # Additional services
```

## 🗄️ Cấu Trúc Firestore

### Users
```json
{
  "displayName": "string",
  "email": "string",
  "photoURL": "string",
  "totalXP": "number",
  "level": "number",
  "currentStreak": "number",
  "longestStreak": "number",
  "lastActiveDate": "timestamp",
  "createdAt": "timestamp",
  "achievements": { "achievementId": "timestamp" }
}
```

### Lessons
```json
{
  "title": "string",
  "description": "string",
  "creatorId": "string",
  "category": "string",
  "isPublic": "boolean",
  "createdAt": "timestamp",
  "updatedAt": "timestamp",
  "totalCards": "number",
  "studyCount": "number",
  "tags": ["string"]
}
```

### Lesson Cards
```json
{
  "front": "string",
  "back": "string",
  "imageURL": "string",
  "order": "number",
  "difficulty": "string"
}
```

### User Progress
```json
{
  "lessons": {
    "lessonId": {
      "completedCards": "number",
      "totalCards": "number",
      "lastStudied": "timestamp",
      "masteryLevel": "number",
      "xpEarned": "number"
    }
  },
  "cardStats": {
    "cardId": {
      "correctCount": "number",
      "incorrectCount": "number",
      "lastReviewed": "timestamp",
      "nextReviewDate": "timestamp",
      "easeFactor": "number"
    }
  }
}
```

### Leaderboards
```json
{
  "leagueName": "string",
  "weekStartDate": "timestamp",
  "weekEndDate": "timestamp",
  "status": "string",
  "participants": {
    "userId": {
      "displayName": "string",
      "photoURL": "string",
      "weeklyXP": "number",
      "rank": "number",
      "isPromoted": "boolean",
      "isDemoted": "boolean"
    }
  }
}
```

### Global Leaderboard
```json
{
  "displayName": "string",
  "photoURL": "string",
  "totalXP": "number",
  "level": "number",
  "lastUpdated": "timestamp"
}
```

### Friendships
```json
{
  "friends": {
    "friendId": {
      "displayName": "string",
      "photoURL": "string",
      "totalXP": "number",
      "addedAt": "timestamp"
    }
  }
}
```

### Achievements
```json
{
  "title": "string",
  "description": "string",
  "icon": "string",
  "requiredCount": "number",
  "xpReward": "number",
  "category": "string"
}
```

### Daily Challenges
```json
{
  "challengeType": "string",
  "description": "string",
  "xpReward": "number",
  "targetCount": "number",
  "startDate": "timestamp",
  "endDate": "timestamp"
}
```

### User Challenges
```json
{
  "challenges": {
    "challengeId": {
      "progress": "number",
      "completed": "boolean",
      "completedAt": "timestamp | null"
    }
  }
}
```

### Activities
```json
{
  "userId": "string",
  "type": "string",
  "xpGained": "number",
  "timestamp": "timestamp",
  "metadata": { "key": "any" }
}
```

## 🧪 Testing

Dự án có comprehensive test coverage:

### Unit Tests
- **Repository Tests**: Test business logic, validation, và data mapping
- **Provider Tests**: Test state management và coordination
- **Validator Tests**: Test validation rules
- **Mapper Tests**: Test DTO to Model conversion

### Widget Tests
- **Component Tests**: Test reusable widgets (buttons, cards, forms)
- **Screen Tests**: Test screen rendering và user interactions
- **State Tests**: Test loading, error, và empty states

### Integration Tests
- **Flow Tests**: Test complete user flows (signup, create class, learning)
- **Navigation Tests**: Test navigation giữa screens
- **End-to-End Tests**: Test toàn bộ feature từ UI đến data

### Chạy Tests
```bash
# Chạy tất cả tests
flutter test

# Chạy specific test file
flutter test test/repositories/auth_repository_test.dart

# Chạy với coverage
flutter test --coverage
```

## 🚀 Bắt Đầu

### Yêu Cầu
- Flutter SDK >= 3.9.2
- Dart >= 3.9.2
- Firebase Project

### Cài Đặt

1. Clone repository
```bash
git clone https://github.com/bthien235/microquest.git
cd microquest
```

2. Cài đặt dependencies
```bash
flutter pub get
```

3. Configure Firebase
```bash
flutterfire configure --project=microquest-d9eca
```

4. Chạy ứng dụng
```bash
adb connect 127.0.0.1:7555
flutter run -d 127.0.0.1:7555

```

## 📦 Dependencies Chính

- `firebase_core` - Firebase initialization
- `firebase_auth` - Authentication
- `cloud_firestore` - Database
- `provider` - State management
- `device_preview` - UI preview
- `flutter_launcher_icons` - App icons

## 📝 Code Quality

### Code Standards
- **Dart Analysis**: Chạy `dart analyze` để check code issues
- **Code Formatting**: Chạy `dart format lib/` để format code
- **Documentation**: Tất cả public APIs có documentation comments
- **Testing**: Maintain test coverage > 80% cho business logic

### Best Practices
- **Layer Separation**: Không import Firebase ngoài API layer
- **Single Responsibility**: Mỗi class có một trách nhiệm duy nhất
- **DRY Principle**: Sử dụng reusable components, tránh duplicate code
- **Type Safety**: Sử dụng strong typing, tránh dynamic
- **Error Handling**: Consistent error handling ở mọi layer
- **Immutability**: Prefer immutable data structures

### Code Review Checklist
- [ ] Không có Firebase imports ngoài API layer
- [ ] Business logic trong Repository, không trong Provider hay UI
- [ ] Sử dụng design system components thay vì hardcode styles
- [ ] Sử dụng NavigationService thay vì Navigator.pushNamed
- [ ] Có tests cho new features
- [ ] Code đã được format với `dart format`
- [ ] Không có warnings từ `dart analyze`
- [ ] Documentation comments cho public APIs

## 🔐 Bảo Mật

- Firebase sensitive files được lưu trong `.gitignore`
- API keys được quản lý qua Firebase Console
- Không commit `firebase_options.dart`, `google-services.json`, `GoogleService-Info.plist`

## 👨‍💻 Tác Giả

**Bạn Thiên** - [GitHub](https://github.com/bthien235)

## 📄 License

Dự án này là mã nguồn riêng. Không được sử dụng vào mục đích thương mại.

## 📞 Liên Hệ

Nếu có bất kỳ câu hỏi, vui lòng mở một issue trên GitHub.

---

**Made with ❤️ by Bạn Thiên**
