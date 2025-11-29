/// Centralized error messages for the application
/// All messages are in Vietnamese for consistency
class ErrorMessages {
  // ============ Auth Errors ============
  static const String weakPassword =
      'Mật khẩu quá yếu. Vui lòng chọn mật khẩu mạnh hơn.';
  static const String emailInUse = 'Email này đã được sử dụng.';
  static const String invalidEmail = 'Email không hợp lệ.';
  static const String userNotFound = 'Không tìm thấy tài khoản với email này.';
  static const String wrongPassword = 'Mật khẩu không đúng.';
  static const String userDisabled = 'Tài khoản này đã bị vô hiệu hóa.';
  static const String tooManyRequests =
      'Quá nhiều yêu cầu. Vui lòng thử lại sau.';
  static const String operationNotAllowed =
      'Phương thức đăng nhập này chưa được kích hoạt.';
  static const String authError = 'Lỗi xác thực';
  static const String signOutFailed = 'Không thể đăng xuất';
  static const String userCancelledSignIn = 'Người dùng đã hủy đăng nhập';

  // ============ Validation Errors ============
  static const String emptyEmail = 'Email không được để trống';
  static const String emptyPassword = 'Mật khẩu không được để trống';
  static const String shortPassword = 'Mật khẩu phải có ít nhất 6 ký tự';
  static const String emptyDisplayName = 'Tên hiển thị không được để trống';
  static const String shortDisplayName = 'Tên hiển thị phải có ít nhất 3 ký tự';
  static const String emptyTitle = 'Tiêu đề không được để trống';
  static const String shortTitle = 'Tiêu đề phải có ít nhất 3 ký tự';
  static const String emptyDescription = 'Mô tả không được để trống';
  static const String emptyClassName = 'Tên lớp học không được để trống';
  static const String shortClassName = 'Tên lớp học phải có ít nhất 3 ký tự';
  static const String emptyUserId = 'ID người dùng không được để trống';
  static const String emptyLessonId = 'ID bài học không được để trống';
  static const String emptyClassId = 'ID lớp học không được để trống';
  static const String emptyMemberId = 'ID thành viên không được để trống';
  static const String emptyAchievementId = 'ID thành tựu không được để trống';
  static const String negativeXP = 'XP không thể là số âm';
  static const String negativeCards = 'Số thẻ không thể là số âm';
  static const String invalidMasteryLevel = 'Mức độ thành thạo phải từ 0 đến 1';
  static const String completedCardsExceedsTotal =
      'Số thẻ hoàn thành không thể lớn hơn tổng số thẻ';

  // ============ Data Errors ============
  static const String permissionDenied =
      'Bạn không có quyền truy cập dữ liệu này';
  static const String dataNotFound = 'Không tìm thấy dữ liệu';
  static const String serviceUnavailable = 'Dịch vụ tạm thời không khả dụng';
  static const String dataError = 'Lỗi dữ liệu';
  static const String userNotFoundData = 'Không tìm thấy người dùng';
  static const String lessonNotFound = 'Không tìm thấy bài học';
  static const String classNotFound = 'Không tìm thấy lớp học';
  static const String noCurrentUser = 'Không có người dùng hiện tại';

  // ============ Network Errors ============
  static const String noInternet = 'Không có kết nối internet';
  static const String timeout = 'Yêu cầu hết thời gian chờ';
  static const String networkError = 'Lỗi kết nối mạng';

  // ============ Generic Errors ============
  static const String unknownError = 'Đã xảy ra lỗi không xác định';
  static const String operationFailed = 'Thao tác thất bại';
}
