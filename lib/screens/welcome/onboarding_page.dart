import 'package:flutter/material.dart';
import 'package:microquest/routes/route_names.dart';
import 'package:microquest/core/constants/app_colors.dart';
import 'package:microquest/core/constants/app_text_styles.dart';
import 'package:microquest/core/constants/app_dimensions.dart';

class OnboardingPage extends StatelessWidget {
  const OnboardingPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primaryBackground,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isSmallScreen = constraints.maxHeight < 650;
            final verticalSpacing = isSmallScreen ? 12.0 : 16.0;
            final iconSize = isSmallScreen ? 120.0 : 140.0;
            final innerIconSize = isSmallScreen ? 75.0 : 90.0;

            return SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: constraints.maxHeight,
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Top Section
                      Column(
                        children: [
                          SizedBox(height: verticalSpacing),

                          // Header
                          Row(
                            children: [
                              ClipOval(
                                child: Container(
                                  width: 40,
                                  height: 40,
                                  color: AppColors.textPrimary,
                                  child: Image.asset(
                                    'assets/images/1_logo_MicroQuest.png',
                                    fit: BoxFit.cover,
                                    width: 40,
                                    height: 40,
                                  ),
                                ),
                              ),
                              const SizedBox(width: AppDimensions.paddingSmall),
                              Text(
                                'Chào mừng',
                                style: AppTextStyles.heading2.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),

                          SizedBox(height: verticalSpacing),

                          // Badge
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppDimensions.paddingMedium,
                              vertical: AppDimensions.paddingSmall,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.secondaryBackground,
                              borderRadius: BorderRadius.circular(AppDimensions.radiusLarge),
                            ),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.speed, color: AppColors.textPrimary, size: 16),
                                SizedBox(width: AppDimensions.paddingSmall),
                                Text(
                                  'Học nhanh mỗi ngày',
                                  style: AppTextStyles.caption,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),

                      // Middle Section - Main Icon & Text
                      Padding(
                        padding: EdgeInsets.symmetric(vertical: isSmallScreen ? 16 : 24),
                        child: Column(
                          children: [
                            // Main Icon
                            Container(
                              width: iconSize,
                              height: iconSize,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: RadialGradient(
                                  colors: [
                                    AppColors.success.withValues(alpha: 0.3),
                                    Colors.transparent,
                                  ],
                                ),
                              ),
                              child: Center(
                                child: Container(
                                  width: innerIconSize,
                                  height: innerIconSize,
                                  decoration: BoxDecoration(
                                    color: AppColors.success.withValues(alpha: 0.2),
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(
                                    Icons.school,
                                    size: isSmallScreen ? 38 : 45,
                                    color: AppColors.success,
                                  ),
                                ),
                              ),
                            ),

                            SizedBox(height: isSmallScreen ? 16 : 24),

                            // Title
                            Text(
                              'Bắt đầu hành trình học của bạn',
                              style: AppTextStyles.heading2.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                              textAlign: TextAlign.center,
                            ),

                            const SizedBox(height: AppDimensions.paddingMedium),

                            // Description
                            const Text(
                              'Các nhiệm vụ ngắn gọn, nhận XP và phần thưởng khi hoàn thành. Theo dõi tiến trình ở Đã Học và Đang Học.',
                              style: AppTextStyles.body2,
                              textAlign: TextAlign.center,
                            ),

                            SizedBox(height: verticalSpacing),

                            // Page Indicators (static)
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Container(
                                  width: 20,
                                  height: 6,
                                  decoration: BoxDecoration(
                                    color: AppColors.success,
                                    borderRadius: BorderRadius.circular(AppDimensions.radiusSmall),
                                  ),
                                ),
                                const SizedBox(width: AppDimensions.paddingSmall),
                                Container(
                                  width: 6,
                                  height: 6,
                                  decoration: BoxDecoration(
                                    color: AppColors.borderLight,
                                    borderRadius: BorderRadius.circular(AppDimensions.radiusSmall),
                                  ),
                                ),
                                const SizedBox(width: AppDimensions.paddingSmall),
                                Container(
                                  width: 6,
                                  height: 6,
                                  decoration: BoxDecoration(
                                    color: AppColors.borderLight,
                                    borderRadius: BorderRadius.circular(AppDimensions.radiusSmall),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),

                      // Bottom Section - Features & Buttons
                      Column(
                        children: [
                          // Features List
                          Container(
                            padding: const EdgeInsets.all(AppDimensions.paddingMedium),
                            decoration: BoxDecoration(
                              color: AppColors.secondaryBackground.withValues(alpha: 0.5),
                              borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
                              border: Border.all(color: AppColors.borderLight, width: 1),
                            ),
                            child: Column(
                              children: [
                                _buildFeatureItem(
                                  Icons.check_circle_outline,
                                  'Cá nhân hóa',
                                  'Chọn mục tiêu học 5-10 phút/ngày',
                                ),
                                const SizedBox(height: 8),
                                _buildFeatureItem(
                                  Icons.gamepad_outlined,
                                  'Gamified',
                                  'Mở khóa huy hiệu, duy trì streak',
                                ),
                                const SizedBox(height: 8),
                                _buildFeatureItem(
                                  Icons.book_outlined,
                                  'Lộ trình rõ ràng',
                                  'Bài học từng bước với phần hồi ngay',
                                ),
                              ],
                            ),
                          ),

                          SizedBox(height: isSmallScreen ? 16 : 20),

                          // Login Button
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              onPressed: () {
                                Navigator.pushNamed(context, RouteNames.login);
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.success,
                                padding: const EdgeInsets.symmetric(vertical: AppDimensions.paddingMedium),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
                                ),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Icon(Icons.login, size: 18),
                                  const SizedBox(width: AppDimensions.paddingSmall),
                                  Text(
                                    'Đăng nhập',
                                    style: AppTextStyles.body1.copyWith(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),

                          const SizedBox(height: 10),

                          // Signup Button
                          SizedBox(
                            width: double.infinity,
                            child: OutlinedButton(
                              onPressed: () {
                                Navigator.pushNamed(context, RouteNames.signup);
                              },
                              style: OutlinedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(vertical: AppDimensions.paddingMedium),
                                side: const BorderSide(color: AppColors.borderLight),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
                                ),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Icon(Icons.person_add, size: 18, color: AppColors.textPrimary),
                                  const SizedBox(width: AppDimensions.paddingSmall),
                                  Text(
                                    'Tạo tài khoản',
                                    style: AppTextStyles.body1.copyWith(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),

                          const SizedBox(height: 12),

                          // Terms
                          const Text(
                            'Bằng cách tiếp tục, bạn đồng ý với Điều khoản & Chính sách',
                            style: AppTextStyles.caption,
                            textAlign: TextAlign.center,
                          ),

                          SizedBox(height: verticalSpacing),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildFeatureItem(IconData icon, String title, String subtitle) {
    return Row(
      children: [
        Icon(icon, color: AppColors.textSecondary, size: 20),
        const SizedBox(width: AppDimensions.paddingMedium),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: AppTextStyles.caption.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                subtitle,
                style: AppTextStyles.caption,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
