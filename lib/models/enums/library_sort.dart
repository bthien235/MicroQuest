import 'package:flutter/material.dart';

/// Enum đại diện cho các tùy chọn sắp xếp trong màn hình thư viện
enum LibrarySort {
  /// Sắp xếp theo bảng chữ cái (A-Z)
  alphabetical,

  /// Sắp xếp theo thời gian tạo (mới nhất)
  createdDate,

  /// Sắp xếp theo người tạo
  creator,
}

/// Extension methods cho LibrarySort enum
extension LibrarySortExtension on LibrarySort {
  /// Lấy tên hiển thị tiếng Việt cho UI
  String get displayName {
    switch (this) {
      case LibrarySort.alphabetical:
        return 'Theo bảng chữ cái';
      case LibrarySort.createdDate:
        return 'Theo thời gian tạo';
      case LibrarySort.creator:
        return 'Theo người tạo';
    }
  }

  /// Lấy icon cho từng loại sort
  IconData get icon {
    switch (this) {
      case LibrarySort.alphabetical:
        return Icons.sort_by_alpha;
      case LibrarySort.createdDate:
        return Icons.access_time;
      case LibrarySort.creator:
        return Icons.person;
    }
  }
}
