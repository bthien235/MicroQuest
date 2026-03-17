# Widgets Organization

Thư mục này chứa tất cả các reusable widgets của ứng dụng MicroQuest.

## Cấu trúc thư mục

### `/buttons`
Các button components tái sử dụng:
- `fab_menu.dart` - Floating Action Button với menu
- `primary_button.dart` - Primary button style
- `secondary_button.dart` - Secondary button style

### `/cards`
Các card components để hiển thị dữ liệu:
- `class_card.dart` - Card hiển thị thông tin class
- `stat_card.dart` - Card hiển thị statistics
- `study_set_card.dart` - Card hiển thị study set
- `user_card.dart` - Card hiển thị user info

### `/class_details`
Widgets dành riêng cho ClassDetailsScreen:
- `class_actions_menu.dart` - Menu actions cho class (edit, delete, share, leave)
- `class_header.dart` - Header với gradient và thông tin class

### `/common`
Các common widgets được dùng xuyên suốt app:
- `app_scaffold.dart` - Scaffold chuẩn với AppBar
- `confirmation_dialog.dart` - Dialog xác nhận
- `empty_state_view.dart` - View khi không có dữ liệu
- `error_view.dart` - View hiển thị lỗi
- `loading_indicator.dart` - Loading spinner

### `/forms`
Các form components:
- `app_text_field.dart` - TextField chuẩn
- `form_section.dart` - Section wrapper cho forms

### `/home`
Widgets dành riêng cho HomeScreen:
- `streak_display.dart` - Hiển thị chuỗi ngày học
- `xp_badge.dart` - Badge hiển thị XP

### `/library`
Widgets dành riêng cho LibraryScreen:
- `filter_chip.dart` - Chip để filter (Mine/Discover/Saved)
- `section_header.dart` - Header cho sections với title và count
- `stats_badge.dart` - Badge hiển thị stats với icon

### Root level widgets
Các widgets tái sử dụng ở root level:
- `custom_bottom_nav.dart` - Bottom navigation bar
- `lesson_card.dart` - Card hiển thị lesson/study set
- `share_code_dialog.dart` - Dialog để share code

## Quy tắc tổ chức

1. **Reusable widgets** - Widgets được dùng ở nhiều nơi nên đặt trong thư mục phù hợp (`/common`, `/cards`, `/buttons`, etc.)

2. **Screen-specific widgets** - Widgets chỉ dùng cho 1 screen cụ thể nên đặt trong thư mục riêng (ví dụ: `/home`, `/library`, `/class_details`)

3. **Single responsibility** - Mỗi widget nên có 1 trách nhiệm duy nhất và rõ ràng

4. **Naming convention** - Tên file và class phải rõ ràng, mô tả chức năng của widget

## Khi tạo widget mới

1. Xác định widget có reusable không?
   - Nếu có → Đặt trong thư mục phù hợp (`/common`, `/cards`, etc.)
   - Nếu không → Đặt trong thư mục screen-specific

2. Đảm bảo widget tuân thủ Design System:
   - Sử dụng `AppColors` cho màu sắc
   - Sử dụng `AppTextStyles` cho text styles
   - Sử dụng `AppDimensions` cho spacing/padding

3. Document widget với comments rõ ràng về:
   - Mục đích của widget
   - Parameters required/optional
   - Ví dụ sử dụng (nếu cần)
