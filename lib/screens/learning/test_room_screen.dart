import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_dimensions.dart';
import '../../core/constants/app_text_styles.dart';
import '../../models/test_room_model.dart';
import '../../models/card_model.dart';
import '../../providers/test_room_provider.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/common/app_scaffold.dart';
import '../../widgets/common/loading_indicator.dart';
import '../../widgets/dialogs/share_code_dialog.dart';
import '../../routes/navigation_service.dart';
import 'test_question_screen.dart';

/// Màn hình phòng chờ test nhiều người
class TestRoomScreen extends StatefulWidget {
  final List<CardModel> cards;
  final bool isHost;

  const TestRoomScreen({
    super.key,
    required this.cards,
    this.isHost = false,
  });

  @override
  State<TestRoomScreen> createState() => _TestRoomScreenState();
}

class _TestRoomScreenState extends State<TestRoomScreen> {
  bool _hasNavigated = false;

  @override
  Widget build(BuildContext context) {
    return Consumer<TestRoomProvider>(
      builder: (context, provider, _) {
        final roomState = provider.roomState;

        if (roomState.isLoading) {
          return const AppScaffold(
            title: 'Phòng kiểm tra',
            body: Center(child: LoadingIndicator()),
          );
        }

        if (roomState.isError) {
          return AppScaffold(
            title: 'Phòng kiểm tra',
            showBackButton: true,
            body: Center(
              child: Text(roomState.errorMessage ?? 'Có lỗi xảy ra'),
            ),
          );
        }

        final room = roomState.data;
        if (room == null) {
          return const AppScaffold(
            title: 'Phòng kiểm tra',
            body: Center(child: Text('Không tìm thấy phòng')),
          );
        }

        // Navigate to test when started
        if (room.isStarted && !_hasNavigated) {
          _hasNavigated = true;
          WidgetsBinding.instance.addPostFrameCallback((_) {
            Navigator.of(context).pushReplacement(
              MaterialPageRoute(
                builder: (_) => TestQuestionScreen(
                  cards: widget.cards,
                  questionCount: room.questionCount,
                  timePerQuestion: room.timePerQuestion,
                  isMultiplayer: true,
                ),
              ),
            );
          });
        }

        final currentUserId = context.read<AuthProvider>().user?.uid;
        final isHost = room.hostId == currentUserId;

        return AppScaffold(
          title: 'Phòng kiểm tra',
          showBackButton: true,
          onBack: () => _handleLeave(context, provider, isHost),
          body: SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final isSmallScreen = constraints.maxWidth < 360;
                return Column(
                  children: [
                    _buildRoomInfo(room, isSmallScreen),
                    const SizedBox(height: AppDimensions.spaceDefault),
                    _buildParticipantsList(provider.participants),
                    const Spacer(),
                    if (isHost) _buildHostControls(context, provider, room),
                    const SizedBox(height: AppDimensions.spaceLarge),
                  ],
                );
              },
            ),
          ),
        );
      },
    );
  }

  Widget _buildRoomInfo(TestRoomModel room, bool isSmallScreen) {
    final qrSize = isSmallScreen ? 60.0 : 80.0;
    final padding = isSmallScreen 
        ? AppDimensions.paddingMedium 
        : AppDimensions.paddingLarge;
    
    return Container(
      margin: EdgeInsets.all(padding),
      padding: EdgeInsets.all(padding),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(AppDimensions.radiusLarge),
      ),
      child: Column(
        children: [
          Text(
            room.lessonTitle, 
            style: AppTextStyles.heading2,
            textAlign: TextAlign.center,
            overflow: TextOverflow.ellipsis,
            maxLines: 2,
          ),
          const SizedBox(height: AppDimensions.spaceDefault),
          // QR Code nhỏ với nút phóng to
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // QR Code nhỏ
              GestureDetector(
                onTap: () => _showQRCodeDialog(room.roomCode),
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(AppDimensions.radiusSmall),
                  ),
                  child: QrImageView(
                    data: room.roomCode,
                    version: QrVersions.auto,
                    size: qrSize,
                    backgroundColor: Colors.white,
                    errorCorrectionLevel: QrErrorCorrectLevel.M,
                  ),
                ),
              ),
              const SizedBox(width: AppDimensions.spaceDefault),
              // Mã phòng và các nút
              Flexible(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Mã phòng', style: AppTextStyles.caption),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Flexible(
                          child: Text(
                            room.roomCode,
                            style: AppTextStyles.heading1.copyWith(
                              color: AppColors.primary,
                              letterSpacing: isSmallScreen ? 2 : 4,
                              fontSize: isSmallScreen ? 20 : null,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.copy, size: AppDimensions.iconSmall),
                          color: AppColors.textSecondary,
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                          onPressed: () {
                            Clipboard.setData(ClipboardData(text: room.roomCode));
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Đã sao chép mã phòng')),
                            );
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    GestureDetector(
                      onTap: () => _showQRCodeDialog(room.roomCode),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.qr_code,
                            size: 14,
                            color: AppColors.primary,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            'Phóng to QR',
                            style: AppTextStyles.caption.copyWith(
                              color: AppColors.primary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppDimensions.spaceDefault),
          Text(
            '${room.questionCount} câu • ${room.timePerQuestion}s/câu',
            style: AppTextStyles.body2,
          ),
        ],
      ),
    );
  }

  void _showQRCodeDialog(String roomCode) {
    ShareCodeDialog.show(
      context: context,
      code: roomCode,
      title: 'Mã phòng kiểm tra',
      description: 'Quét mã QR hoặc nhập mã để tham gia phòng:',
    );
  }

  Widget _buildParticipantsList(List<TestParticipant> participants) {
    return Expanded(
      child: Container(
        margin: const EdgeInsets.symmetric(
          horizontal: AppDimensions.paddingLarge,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Người tham gia (${participants.length})',
              style: AppTextStyles.heading3,
            ),
            const SizedBox(height: AppDimensions.spaceDefault),
            Expanded(
              child: ListView.builder(
                itemCount: participants.length,
                itemBuilder: (context, index) {
                  final participant = participants[index];
                  return Container(
                    margin: const EdgeInsets.only(
                      bottom: AppDimensions.paddingSmall,
                    ),
                    padding: const EdgeInsets.all(AppDimensions.paddingMedium),
                    decoration: BoxDecoration(
                      color: AppColors.cardBackground,
                      borderRadius: BorderRadius.circular(
                        AppDimensions.radiusMedium,
                      ),
                    ),
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 20,
                          backgroundColor: AppColors.primary,
                          backgroundImage: participant.avatarUrl != null
                              ? NetworkImage(participant.avatarUrl!)
                              : null,
                          child: participant.avatarUrl == null
                              ? Text(
                                  participant.displayName[0].toUpperCase(),
                                  style: AppTextStyles.body1,
                                )
                              : null,
                        ),
                        const SizedBox(width: AppDimensions.spaceDefault),
                        Expanded(
                          child: Text(
                            participant.displayName,
                            style: AppTextStyles.body1,
                          ),
                        ),
                        if (index == 0)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppDimensions.paddingSmall,
                              vertical: AppDimensions.paddingXSmall,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.primary.withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(
                                AppDimensions.radiusSmall,
                              ),
                            ),
                            child: const Text(
                              'Host',
                              style: TextStyle(
                                color: AppColors.primary,
                                fontSize: 12,
                              ),
                            ),
                          ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHostControls(
    BuildContext context,
    TestRoomProvider provider,
    TestRoomModel room,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.paddingLarge,
      ),
      child: SizedBox(
        width: double.infinity,
        child: ElevatedButton(
          onPressed: provider.participants.isNotEmpty
              ? () => provider.startTest()
              : null,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.success,
            padding: const EdgeInsets.symmetric(
              vertical: AppDimensions.paddingMedium,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
            ),
          ),
          child: const Text('Bắt đầu kiểm tra', style: AppTextStyles.button),
        ),
      ),
    );
  }

  void _handleLeave(
    BuildContext context,
    TestRoomProvider provider,
    bool isHost,
  ) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.cardBackground,
        title: Text(
          isHost ? 'Đóng phòng?' : 'Rời phòng?',
          style: AppTextStyles.heading3,
        ),
        content: Text(
          isHost
              ? 'Phòng sẽ bị xóa và tất cả người chơi sẽ bị đuổi ra.'
              : 'Bạn có chắc muốn rời khỏi phòng?',
          style: AppTextStyles.body2,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Hủy'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              if (isHost) {
                provider.deleteRoom();
              } else {
                provider.leaveRoom();
              }
              NavigationService.pop();
            },
            child: Text(
              isHost ? 'Đóng phòng' : 'Rời phòng',
              style: const TextStyle(color: AppColors.error),
            ),
          ),
        ],
      ),
    );
  }
}
