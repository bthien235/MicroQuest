/// Enum đại diện cho các bộ lọc trong màn hình thư viện
enum LibraryFilter {
  /// Hiển thị các lớp và bộ thẻ do người dùng tạo
  mine,

  /// Hiển thị các lớp và bộ thẻ đã tham gia bằng mã
  saved,

  /// Hiển thị tất cả (cả tạo và tham gia)
  all,
}

/// Extension methods cho LibraryFilter enum
extension LibraryFilterExtension on LibraryFilter {
  /// Convert enum sang string để lưu trữ hoặc truyền dữ liệu
  String toJson() {
    switch (this) {
      case LibraryFilter.mine:
        return 'mine';
      case LibraryFilter.saved:
        return 'saved';
      case LibraryFilter.all:
        return 'all';
    }
  }

  /// Lấy tên hiển thị tiếng Việt cho UI
  String get displayName {
    switch (this) {
      case LibraryFilter.mine:
        return 'Của tôi';
      case LibraryFilter.saved:
        return 'Đã lưu';
      case LibraryFilter.all:
        return 'Tất cả';
    }
  }

  /// Convert string sang enum
  static LibraryFilter fromJson(String json) {
    switch (json.toLowerCase()) {
      case 'mine':
        return LibraryFilter.mine;
      case 'saved':
        return LibraryFilter.saved;
      case 'all':
        return LibraryFilter.all;
      default:
        throw ArgumentError('Unknown library filter: $json');
    }
  }

  /// Convert từ display name (tiếng Việt) sang enum
  static LibraryFilter fromDisplayName(String displayName) {
    switch (displayName) {
      case 'Của tôi':
        return LibraryFilter.mine;
      case 'Đã lưu':
        return LibraryFilter.saved;
      case 'Tất cả':
        return LibraryFilter.all;
      default:
        throw ArgumentError('Unknown display name: $displayName');
    }
  }
}
