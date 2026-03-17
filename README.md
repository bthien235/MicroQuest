# 🚀 MicroQuest

<p align="center">
  <img src="assets/images/1_logo_MicroQuest.png" alt="MicroQuest Logo" width="120"/>
</p>

<p align="center">
  <strong>Học tập vi mô kết hợp trò chơi hóa</strong><br>
  Ứng dụng học tập thông minh giúp bạn chinh phục kiến thức mỗi ngày
</p>

<p align="center">
  <img src="https://img.shields.io/badge/Flutter-3.9.2-blue?logo=flutter" alt="Flutter"/>
  <img src="https://img.shields.io/badge/Dart-3.9.2-blue?logo=dart" alt="Dart"/>
  <img src="https://img.shields.io/badge/Firebase-Backend-orange?logo=firebase" alt="Firebase"/>
  <img src="https://img.shields.io/badge/Platform-Android%20%7C%20iOS%20%7C%20Web-green" alt="Platform"/>
</p>

---

## 📖 Giới Thiệu

**MicroQuest** là ứng dụng học tập vi mô (microlearning) kết hợp trò chơi hóa (gamification), giúp người dùng học tập hiệu quả thông qua các bài học ngắn gọn và các chế độ học tập đa dạng.

Ứng dụng được thiết kế cho cả **học sinh** và **giáo viên**, với hệ thống lớp học, bài học, và các công cụ quản lý toàn diện.

---

## ✨ Tính Năng Chính

### 📚 Học Tập
- **Flashcard Learning** - Học với thẻ ghi nhớ, lật thẻ và đánh giá độ khó
- **Quiz Mode** - Trắc nghiệm với nhiều lựa chọn
- **Match Game** - Ghép cặp từ vựng theo thời gian
- **Laser Game** - Bắn laser chọn đáp án đúng
- **Test Mode** - Kiểm tra kiến thức với phòng thi online

### 🎮 Gamification
- **Hệ thống XP & Level** - Tích lũy điểm kinh nghiệm và thăng cấp
- **Streak** - Duy trì chuỗi ngày học liên tục
- **Nhiệm vụ hàng ngày** - Hoàn thành quest để nhận thưởng
- **Bảng xếp hạng** - Cạnh tranh với bạn bè và toàn cầu

### 👨‍🏫 Dành Cho Giáo Viên
- **Tạo lớp học** - Quản lý học sinh theo lớp
- **Tạo bài học** - Tạo flashcard với hình ảnh và âm thanh
- **AI Suggestion** - Gợi ý nội dung bài học bằng AI (Gemini)
- **Phòng thi/Match** - Tạo phòng thi và match game cho học sinh
- **Chia sẻ mã QR** - Học sinh tham gia lớp qua mã QR

### 👤 Cá Nhân Hóa
- **Hồ sơ cá nhân** - Xem thống kê học tập chi tiết
- **Lịch sử XP** - Theo dõi tiến độ tích lũy điểm
- **Lộ trình học tập** - Gợi ý bài học tiếp theo

### 🔐 Admin Dashboard
- **Quản lý người dùng** - Xem và quản lý tài khoản
- **Quản lý nhiệm vụ** - Tạo và chỉnh sửa quest
- **Quản lý cấp độ** - Cấu hình hệ thống level
- **Seed Data** - Khởi tạo dữ liệu mẫu

---

## 🛠️ Công Nghệ Sử Dụng

| Công nghệ | Mục đích |
|-----------|----------|
| **Flutter** | Framework phát triển đa nền tảng |
| **Firebase Auth** | Xác thực người dùng |
| **Cloud Firestore** | Cơ sở dữ liệu realtime |
| **Firebase Storage** | Lưu trữ hình ảnh |
| **Provider** | Quản lý state |
| **Google Generative AI** | AI gợi ý nội dung (Gemini) |
| **QR Flutter** | Tạo mã QR |
| **Mobile Scanner** | Quét mã QR |
| **Flutter TTS** | Text-to-Speech |

---

## 🏗️ Kiến Trúc

Dự án tuân theo **Clean Architecture** với 4 layer chính:

```
┌─────────────────────────────────────┐
│     Presentation (Screens/Widgets)  │  ← UI Components
├─────────────────────────────────────┤
│     Providers (State Management)    │  ← Quản lý state
├─────────────────────────────────────┤
│     Repositories (Business Logic)   │  ← Logic nghiệp vụ
├─────────────────────────────────────┤
│     APIs (Firebase Wrapper)         │  ← Giao tiếp Firebase
└─────────────────────────────────────┘
```

### Nguyên Tắc Chính
- ✅ **Firebase SDK chỉ được import trong API layer**
- ✅ **Business logic tập trung trong Repository**
- ✅ **Provider chỉ quản lý state, không chứa logic**
- ✅ **UI sử dụng Design System (AppColors, AppTextStyles)**

---

## 📁 Cấu Trúc Thư Mục

```
lib/
├── api/                    # Firebase wrapper
│   └── dtos/              # Data Transfer Objects
├── core/
│   ├── constants/         # AppColors, AppTextStyles, AppDimensions
│   ├── errors/            # Error handling
│   ├── config/            # App configuration
│   └── helpers/           # Utility functions
├── models/                # Domain models
├── providers/             # State management
│   └── base/             # BaseProvider, ProviderState
├── repositories/          # Business logic
│   ├── mappers/          # DTO ↔ Model mapping
│   └── validators/       # Validation logic
├── routes/               # Navigation
├── screens/              # UI Screens
│   ├── admin/            # Admin dashboard
│   ├── auth/             # Login, Signup
│   ├── home/             # Trang chủ
│   ├── leaderboard/      # Bảng xếp hạng
│   ├── learning/         # Các chế độ học
│   ├── library/          # Thư viện bài học
│   ├── mission/          # Nhiệm vụ hàng ngày
│   ├── profile/          # Hồ sơ cá nhân
│   └── welcome/          # Onboarding
├── services/             # External services
└── widgets/              # Reusable components
    ├── admin/            # Admin widgets
    ├── ai_suggestion/    # AI suggestion widgets
    ├── buttons/          # Button components
    ├── cards/            # Card components
    ├── common/           # Common widgets
    ├── dialogs/          # Dialog components
    ├── forms/            # Form components
    ├── home/             # Home widgets
    ├── learning/         # Learning widgets
    └── library/          # Library widgets
```

---

## 🚀 Cài Đặt & Chạy

### Yêu Cầu
- Flutter SDK >= 3.9.2
- Dart >= 3.9.2
- Firebase Project đã cấu hình

### Các Bước

1. **Clone repository**
```bash
git clone https://github.com/bthien235/microquest.git
cd microquest
```

2. **Cài đặt dependencies**
```bash
flutter pub get
```

3. **Cấu hình Firebase**
```bash
flutterfire configure --project=microquest-d9eca
```

4. **Tạo file .env** (copy từ .env.example)
```bash
cp .env.example .env
# Thêm GEMINI_API_KEY vào file .env
```

5. **Chạy ứng dụng**
```bash
# Android
flutter run

# Web
flutter run -d chrome

# iOS
flutter run -d ios
```

---

## 📦 Dependencies Chính

```yaml
# Core
flutter: sdk
firebase_core: ^4.2.1
firebase_auth: ^6.1.2
cloud_firestore: ^6.1.0
firebase_storage: ^13.0.4
provider: ^6.1.2

# UI
lucide_icons: ^0.257.0
font_awesome_flutter: ^10.12.0
cached_network_image: ^3.4.1

# Features
google_generative_ai: ^0.4.6    # AI Suggestion
qr_flutter: ^4.1.0              # QR Code
mobile_scanner: ^5.2.3          # QR Scanner
flutter_tts: ^4.2.0             # Text-to-Speech
image_picker: ^1.1.2            # Image Picker
file_picker: ^8.0.0+1           # File Picker

# Document Parsing
syncfusion_flutter_pdf: ^31.2.18
excel: ^4.0.6
xml: ^6.5.0
```

---

## 🔐 Bảo Mật

Các file nhạy cảm được bảo vệ trong `.gitignore`:
- `firebase_options.dart`
- `google-services.json`
- `GoogleService-Info.plist`
- `.env`
- `service-account-key.json`

---

## 📱 Screenshots

| Trang Chủ | Học Flashcard | Bảng Xếp Hạng |
|:---------:|:-------------:|:-------------:|
| Home Screen | Flashcard Learning | Leaderboard |

| Thư Viện | Quiz Mode | Profile |
|:--------:|:---------:|:-------:|
| Library | Quiz Learning | Profile Screen |

---

## 👨‍💻 Tác Giả

**Bạn Thiên**
- GitHub: [@bthien235](https://github.com/bthien235)

---

## 📄 License

Dự án này là mã nguồn riêng. Không được sử dụng vào mục đích thương mại khi chưa có sự cho phép.

---

<p align="center">
  <strong>Made with ❤️ using Flutter</strong>
</p>
