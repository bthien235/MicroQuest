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

## 📁 Cấu Trúc Dự Án

```
lib/
├── main.dart                    # Entry point
├── routes/
│   └── app_router.dart         # Routing configuration
├── screens/
│   ├── auth/                   # Authentication screens
│   ├── home/                   # Home screen
│   ├── profile/                # User profile
│   ├── leaderboard/            # Rankings
│   ├── learning/               # Learning modes
│   ├── library/                # Lesson library
│   ├── quest/                  # Daily quests
│   └── welcome/                # Onboarding
├── services/
│   └── auth_service.dart       # Firebase auth logic
├── models/                      # Data models
├── widgets/                     # Reusable widgets
└── utils/                       # Utilities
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
flutter run
```

## 📦 Dependencies Chính

- `firebase_core` - Firebase initialization
- `firebase_auth` - Authentication
- `cloud_firestore` - Database
- `device_preview` - UI preview
- `flutter_launcher_icons` - App icons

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
