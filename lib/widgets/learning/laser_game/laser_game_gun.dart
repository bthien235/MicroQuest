import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../models/card_model.dart';

/// Widget hiển thị súng laser và hàng đạn
class LaserGameGun extends StatelessWidget {
  final double gameWidth;
  final List<CardModel> ammoQueue;

  const LaserGameGun({
    super.key,
    required this.gameWidth,
    required this.ammoQueue,
  });

  String get _currentAmmoText {
    if (ammoQueue.isEmpty) return 'TRỐNG';
    final front = ammoQueue.first.front;
    return front.length > 10 ? '${front.substring(0, 10)}..' : front;
  }

  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: gameWidth / 2 - AppDimensions.gameGunWidth / 2,
      bottom: 10,
      child: SizedBox(
        width: AppDimensions.gameGunWidth,
        child: Column(
          children: [
            if (ammoQueue.isNotEmpty) _buildCurrentAmmo(),
            _buildGunBody(),
            const SizedBox(height: AppDimensions.gameBulletWidth),
            _buildNextAmmoQueue(),
          ],
        ),
      ),
    );
  }

  Widget _buildCurrentAmmo() {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.headerItemPaddingH,
        vertical: AppDimensions.gameBulletWidth,
      ),
      margin: const EdgeInsets.only(bottom: AppDimensions.paddingSmall),
      decoration: BoxDecoration(
        color: AppColors.warning.withValues(alpha: 0.2),
        border: Border.all(color: AppColors.warning),
        borderRadius: BorderRadius.circular(AppDimensions.gameBulletWidth),
        boxShadow: [
          BoxShadow(
            color: AppColors.warning.withValues(alpha: 0.3),
            blurRadius: AppDimensions.paddingSmall,
          ),
        ],
      ),
      child: Text(
        _currentAmmoText,
        style: AppTextStyles.caption.copyWith(
          color: AppColors.warning,
          fontWeight: FontWeight.bold,
          letterSpacing: 1,
          fontSize: 11,
        ),
        textAlign: TextAlign.center,
      ),
    );
  }

  Widget _buildGunBody() {
    return Stack(
      alignment: Alignment.bottomCenter,
      children: [
        // Nòng súng
        Container(
          width: AppDimensions.gameGunBarrelWidth,
          height: AppDimensions.gameGunBarrelHeight,
          margin: const EdgeInsets.only(bottom: 25),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [AppColors.grey600, AppColors.grey500, AppColors.grey600],
            ),
            borderRadius: BorderRadius.circular(AppDimensions.borderThick),
          ),
        ),
        // Thân súng
        Container(
          width: AppDimensions.gameGunBodyWidth,
          height: AppDimensions.gameGunBodyHeight,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [AppColors.laserGameGunStart, AppColors.laserGameGunEnd],
            ),
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(30),
              topRight: Radius.circular(30),
            ),
            boxShadow: [
              BoxShadow(
                color: AppColors.cyanAccent.withValues(alpha: 0.3),
                blurRadius: 15,
                spreadRadius: 1,
              ),
            ],
            border: Border.all(
              color: AppColors.cyanAccent.withValues(alpha: 0.3),
              width: AppDimensions.borderThin,
            ),
          ),
          child: Center(
            child: Container(
              width: AppDimensions.gameCoreSize,
              height: AppDimensions.gameCoreSize,
              decoration: BoxDecoration(
                color: AppColors.warning,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: AppColors.warning.withValues(alpha: 0.8),
                    blurRadius: 10,
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildNextAmmoQueue() {
    if (ammoQueue.length <= 1) return const SizedBox.shrink();

    final nextAmmos = ammoQueue.skip(1).take(5).toList();

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.gameBulletWidth,
        vertical: AppDimensions.paddingXSmall,
      ),
      decoration: BoxDecoration(
        color: AppColors.shadowDark.withValues(alpha: 0.4),
        borderRadius: BorderRadius.circular(AppDimensions.gameBulletWidth),
        border: Border.all(color: AppColors.white12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: nextAmmos.asMap().entries.map((entry) {
          final index = entry.key;
          final ammo = entry.value;
          final opacity = 1.0 - (index * 0.15);
          return _buildAmmoItem(ammo, index, nextAmmos.length, opacity);
        }).toList(),
      ),
    );
  }

  Widget _buildAmmoItem(
    CardModel ammo,
    int index,
    int totalCount,
    double opacity,
  ) {
    final displayText = ammo.front.length > 3
        ? ammo.front.substring(0, 3)
        : ammo.front;

    return Container(
      margin: EdgeInsets.only(right: index < totalCount - 1 ? 3 : 0),
      child: Column(
        children: [
          Container(
            width: AppDimensions.gameAmmoIndicatorWidth,
            height: AppDimensions.gameAmmoIndicatorHeight,
            decoration: BoxDecoration(
              color: AppColors.warning.withValues(alpha: opacity * 0.7),
              borderRadius: BorderRadius.circular(AppDimensions.borderThick),
              boxShadow: [
                BoxShadow(
                  color: AppColors.warning.withValues(alpha: opacity * 0.3),
                  blurRadius: 3,
                ),
              ],
            ),
          ),
          const SizedBox(height: AppDimensions.borderThick),
          Text(
            displayText,
            style: AppTextStyles.caption.copyWith(
              color: AppColors.textWhite.withValues(alpha: opacity * 0.6),
              fontSize: 6,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
