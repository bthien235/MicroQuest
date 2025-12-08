import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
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
      left: gameWidth / 2 - 50,
      bottom: 10,
      child: SizedBox(
        width: 100,
        child: Column(
          children: [
            if (ammoQueue.isNotEmpty) _buildCurrentAmmo(),
            _buildGunBody(),
            const SizedBox(height: 6),
            _buildNextAmmoQueue(),
          ],
        ),
      ),
    );
  }

  Widget _buildCurrentAmmo() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: AppColors.warning.withOpacity(0.2),
        border: Border.all(color: AppColors.warning),
        borderRadius: BorderRadius.circular(6),
        boxShadow: [
          BoxShadow(
            color: AppColors.warning.withOpacity(0.3),
            blurRadius: 8,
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
          width: 12,
          height: 40,
          margin: const EdgeInsets.only(bottom: 25),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.grey[800]!, Colors.grey[600]!, Colors.grey[800]!],
            ),
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        // Thân súng
        Container(
          width: 60,
          height: 40,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFF2E3B55), Color(0xFF1A1F2E)],
            ),
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(30),
              topRight: Radius.circular(30),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.cyanAccent.withOpacity(0.3),
                blurRadius: 15,
                spreadRadius: 1,
              ),
            ],
            border: Border.all(
              color: Colors.cyanAccent.withOpacity(0.3),
              width: 1,
            ),
          ),
          child: Center(
            child: Container(
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                color: AppColors.warning,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: AppColors.warning.withOpacity(0.8),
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
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.4),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: Colors.white12),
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
            width: 4,
            height: 12,
            decoration: BoxDecoration(
              color: AppColors.warning.withOpacity(opacity * 0.7),
              borderRadius: BorderRadius.circular(2),
              boxShadow: [
                BoxShadow(
                  color: AppColors.warning.withOpacity(opacity * 0.3),
                  blurRadius: 3,
                ),
              ],
            ),
          ),
          const SizedBox(height: 2),
          Text(
            displayText,
            style: TextStyle(
              color: Colors.white.withOpacity(opacity * 0.6),
              fontSize: 6,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
