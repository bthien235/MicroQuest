/// Enum định nghĩa vai trò của user trong hệ thống
enum UserRole {
  /// Người dùng thông thường
  user('user', 'Người dùng'),
  
  /// Quản trị viên
  admin('admin', 'Quản trị viên');

  final String value;
  final String displayName;

  const UserRole(this.value, this.displayName);

  /// Parse từ string sang enum
  static UserRole fromString(String value) {
    switch (value.toLowerCase()) {
      case 'admin':
        return UserRole.admin;
      case 'user':
      default:
        return UserRole.user;
    }
  }

  /// Kiểm tra có phải admin không
  bool get isAdmin => this == UserRole.admin;

  /// Kiểm tra có phải user không
  bool get isUser => this == UserRole.user;

  @override
  String toString() => value;
}
