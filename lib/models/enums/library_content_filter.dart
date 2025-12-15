/// Enum đại diện cho bộ lọc loại nội dung trong thư viện
enum LibraryContentFilter {
  /// Hiển thị bộ thẻ
  studySets,

  /// Hiển thị lớp học
  classes,
}

/// Extension methods cho LibraryContentFilter enum
extension LibraryContentFilterExtension on LibraryContentFilter {
  /// Lấy tên hiển thị tiếng Việt cho UI
  String get displayName {
    switch (this) {
      case LibraryContentFilter.studySets:
        return 'Bộ thẻ';
      case LibraryContentFilter.classes:
        return 'Lớp học';
    }
  }
}
