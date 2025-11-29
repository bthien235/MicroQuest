/// Enum đại diện cho các bộ lọc trong màn hình thư viện
enum LibraryFilter {
  /// Hiển thị các bộ thẻ của người dùng hiện tại
  mine,

  /// Hiển thị các bộ thẻ đã lưu
  saved,

  /// Hiển thị các bộ thẻ công khai để khám phá
  discover,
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
      case LibraryFilter.discover:
        return 'discover';
    }
  }

  /// Lấy tên hiển thị tiếng Việt cho UI
  String get displayName {
    switch (this) {
      case LibraryFilter.mine:
        return 'Của tôi';
      case LibraryFilter.saved:
        return 'Đã lưu';
      case LibraryFilter.discover:
        return 'Khám phá';
    }
  }

  /// Convert string sang enum
  static LibraryFilter fromJson(String json) {
    switch (json.toLowerCase()) {
      case 'mine':
        return LibraryFilter.mine;
      case 'saved':
        return LibraryFilter.saved;
      case 'discover':
        return LibraryFilter.discover;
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
      case 'Khám phá':
        return LibraryFilter.discover;
      default:
        throw ArgumentError('Unknown display name: $displayName');
    }
  }
}
