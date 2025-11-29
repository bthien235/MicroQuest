import 'package:flutter/material.dart';
import 'package:microquest/core/constants/app_colors.dart';
import 'package:microquest/core/constants/app_dimensions.dart';
import 'package:microquest/core/constants/app_text_styles.dart';
import 'package:microquest/widgets/common/app_scaffold.dart';
import 'package:microquest/widgets/buttons/primary_button.dart';

class QuestScreen extends StatefulWidget {
  const QuestScreen({super.key});

  @override
  State<QuestScreen> createState() => _QuestScreenState();
}

class _QuestScreenState extends State<QuestScreen> {
  String selectedTab = 'Tuần này';

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      title: 'Nhiệm vụ',
      showBackButton: true,
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Today Section
            _buildSectionTitle('Hôm nay'),
            _buildQuestCard(
              icon: Icons.play_arrow,
              title: 'Hoàn thành 1 bài học',
              subtitle: '+20 XP • Tiến độ 0/1',
              progress: 0.0,
              progressText: '0/1',
              buttonText: 'Bắt đầu',
              buttonColor: AppColors.success,
              onPressed: () {},
            ),
            _buildQuestCard(
              icon: Icons.timer,
              title: 'Học 10 phút',
              subtitle: '+15 XP • Tiến độ 6/10',
              progress: 0.6,
              progressText: '6/10',
              buttonText: null,
              buttonColor: null,
              onPressed: null,
            ),
            _buildQuestCard(
              icon: Icons.local_fire_department,
              title: 'Giữ chuỗi ngày',
              subtitle: '+10 XP • Hôm nay chưa điểm danh',
              progress: null,
              progressText: null,
              buttonText: 'Điểm danh',
              buttonColor: AppColors.success,
              onPressed: () {},
            ),
            const SizedBox(height: 16),

            // This Week Section
            _buildSectionTitle('Tuần này'),
            _buildQuestCard(
              icon: Icons.track_changes,
              title: 'Đạt mục tiêu XP tuần',
              subtitle: '+50 XP • 180/300 XP',
              progress: 0.6,
              progressText: '180/300',
              buttonText: null,
              buttonColor: null,
              onPressed: null,
            ),
            _buildQuestCard(
              icon: Icons.book,
              title: 'Hoàn thành 3 bài học',
              subtitle: '+70 XP • 2/3',
              progress: 0.66,
              progressText: '2/3',
              buttonText: null,
              buttonColor: null,
              onPressed: null,
            ),
            _buildQuestCard(
              icon: Icons.emoji_events,
              title: 'Vào Top 3 bảng xếp hạng',
              subtitle: '+100 XP • Hạng hiện tại: 3',
              progress: null,
              progressText: null,
              buttonText: 'Xem BXH',
              buttonColor: AppColors.success,
              onPressed: () {},
            ),
            const SizedBox(height: 16),

            // Special Quests Section
            _buildSectionTitle('Nhiệm vụ đặc biệt'),
            _buildSpecialQuestCard(
              icon: Icons.card_giftcard,
              title: 'Mở khóa huy hiệu "Tân thủ"',
              subtitle: '+30 XP • Hoàn thành bài đầu tiên',
              status: 'Chưa nhận',
            ),
            const SizedBox(height: 16),

            // Tips
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Container(
                padding: const EdgeInsets.all(AppDimensions.paddingMedium),
                decoration: BoxDecoration(
                  color: AppColors.cardBackground,
                  borderRadius: BorderRadius.circular(
                    AppDimensions.radiusMedium,
                  ),
                  border: Border.all(color: AppColors.borderLight, width: 1),
                ),
                child: const Text(
                  'Mẹo: Hoàn thành nhiệm vụ mỗi ngày để giữ chuỗi và nhận thêm XP.',
                  style: AppTextStyles.caption,
                ),
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
      child: Text(
        title,
        style: AppTextStyles.heading3.copyWith(
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildQuestCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required double? progress,
    required String? progressText,
    required String? buttonText,
    required Color? buttonColor,
    required VoidCallback? onPressed,
  }) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
      padding: const EdgeInsets.all(AppDimensions.paddingMedium),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
        border: Border.all(color: AppColors.borderLight, width: 1),
      ),
      child: Row(
        children: [
          // Icon
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: AppColors.secondaryBackground,
              borderRadius: BorderRadius.circular(AppDimensions.radiusSmall),
            ),
            child: Icon(icon, color: AppColors.textPrimary, size: 24),
          ),
          const SizedBox(width: 16),
          // Content
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTextStyles.body1.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: AppTextStyles.caption,
                ),
                if (progress != null) ...[
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: progress,
                      minHeight: 6,
                      backgroundColor: AppColors.secondaryBackground,
                      valueColor: const AlwaysStoppedAnimation<Color>(
                        AppColors.success,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 12),
          // Progress or Button
          if (buttonText != null)
            PrimaryButton(
              text: buttonText,
              backgroundColor: buttonColor,
              onPressed: onPressed,
            )
          else if (progressText != null)
            Text(
              progressText,
              style: AppTextStyles.body1.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildSpecialQuestCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required String status,
  }) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
      padding: const EdgeInsets.all(AppDimensions.paddingMedium),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.primary.withValues(alpha: 0.2),
            AppColors.info.withValues(alpha: 0.1),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
        border: Border.all(
          color: AppColors.primary.withValues(alpha: 0.5),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          // Icon
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.3),
              borderRadius: BorderRadius.circular(AppDimensions.radiusSmall),
            ),
            child: Icon(icon, color: AppColors.primaryLight, size: 24),
          ),
          const SizedBox(width: 16),
          // Content
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTextStyles.body1.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: AppTextStyles.caption,
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          // Status
          Text(
            status,
            style: AppTextStyles.caption.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
