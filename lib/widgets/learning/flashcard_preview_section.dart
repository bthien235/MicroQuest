import 'package:flutter/material.dart';
import 'package:microquest/models/card_model.dart';
import 'package:microquest/core/constants/app_colors.dart';
import 'package:microquest/core/constants/app_dimensions.dart';
import 'package:microquest/core/constants/app_text_styles.dart';

/// Widget hiển thị preview thẻ ghi nhớ
class FlashcardPreviewSection extends StatelessWidget {
  final List<CardModel> cards;
  final PageController pageController;
  final int currentPage;
  final bool isFront;
  final Function(int) onPageChanged;
  final VoidCallback onCardFlipped;

  const FlashcardPreviewSection({
    super.key,
    required this.cards,
    required this.pageController,
    required this.currentPage,
    required this.isFront,
    required this.onPageChanged,
    required this.onCardFlipped,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppDimensions.paddingLarge),
      child: Column(
        children: [
          SizedBox(
            height: 240,
            child: cards.isEmpty
                ? const _EmptyCardsPlaceholder()
                : _FlashcardPageView(
                    cards: cards,
                    pageController: pageController,
                    currentPage: currentPage,
                    isFront: isFront,
                    onPageChanged: onPageChanged,
                    onCardFlipped: onCardFlipped,
                  ),
          ),
          const SizedBox(height: AppDimensions.paddingLarge),
          if (cards.length > 1 && cards.length <= 10)
            _PageIndicator(
              itemCount: cards.length,
              currentPage: currentPage,
            ),
        ],
      ),
    );
  }
}

/// Widget hiển thị placeholder khi không có thẻ
class _EmptyCardsPlaceholder extends StatelessWidget {
  const _EmptyCardsPlaceholder();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 240,
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.gradientBlueStart,
            AppColors.gradientBlueEnd,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(AppDimensions.radiusXLarge),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.3),
            blurRadius: AppDimensions.paddingLarge,
            spreadRadius: 2,
            offset: const Offset(0, AppDimensions.paddingSmall),
          ),
        ],
      ),
      child: Center(
        child: Text(
          'Chưa có thẻ nào',
          style: AppTextStyles.heading1.copyWith(fontSize: 32),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}

/// Widget PageView để hiển thị thẻ ghi nhớ
class _FlashcardPageView extends StatelessWidget {
  final List<CardModel> cards;
  final PageController pageController;
  final int currentPage;
  final bool isFront;
  final Function(int) onPageChanged;
  final VoidCallback onCardFlipped;

  const _FlashcardPageView({
    required this.cards,
    required this.pageController,
    required this.currentPage,
    required this.isFront,
    required this.onPageChanged,
    required this.onCardFlipped,
  });

  @override
  Widget build(BuildContext context) {
    return PageView.builder(
      controller: pageController,
      itemCount: cards.length,
      onPageChanged: onPageChanged,
      itemBuilder: (context, index) {
        return _FlashcardItem(
          card: cards[index],
          index: index,
          totalCards: cards.length,
          isFront: isFront,
          onTap: onCardFlipped,
        );
      },
    );
  }
}

/// Widget hiển thị một thẻ ghi nhớ
class _FlashcardItem extends StatelessWidget {
  final CardModel card;
  final int index;
  final int totalCards;
  final bool isFront;
  final VoidCallback onTap;

  const _FlashcardItem({
    required this.card,
    required this.index,
    required this.totalCards,
    required this.isFront,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: AppDimensions.paddingXSmall),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              AppColors.gradientBlueStart,
              AppColors.gradientBlueEnd,
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(AppDimensions.radiusXLarge),
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withValues(alpha: 0.3),
              blurRadius: AppDimensions.paddingLarge,
              spreadRadius: 2,
              offset: const Offset(0, AppDimensions.paddingSmall),
            ),
          ],
        ),
        child: Stack(
          children: [
            Center(
              child: Padding(
                padding: const EdgeInsets.all(AppDimensions.paddingLarge),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      isFront ? card.front : card.back,
                      style: AppTextStyles.heading1.copyWith(fontSize: 32),
                      textAlign: TextAlign.center,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: AppDimensions.spaceDefault),
                    _FlipHint(isFront: isFront),
                  ],
                ),
              ),
            ),
            Positioned(
              top: AppDimensions.paddingMedium,
              right: AppDimensions.paddingMedium,
              child: _CardCounter(
                current: index + 1,
                total: totalCards,
              ),
            ),
            Positioned(
              bottom: AppDimensions.paddingMedium,
              right: AppDimensions.paddingMedium,
              child: const _VolumeButton(),
            ),
          ],
        ),
      ),
    );
  }
}

/// Widget hiển thị gợi ý lật thẻ
class _FlipHint extends StatelessWidget {
  final bool isFront;

  const _FlipHint({required this.isFront});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.paddingMedium,
        vertical: AppDimensions.paddingXSmall,
      ),
      decoration: BoxDecoration(
        color: AppColors.textPrimary.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(AppDimensions.radiusCircular),
      ),
      child: Text(
        isFront ? 'Nhấn để xem nghĩa' : 'Nhấn để xem từ',
        style: AppTextStyles.body2,
      ),
    );
  }
}

/// Widget hiển thị số thứ tự thẻ
class _CardCounter extends StatelessWidget {
  final int current;
  final int total;

  const _CardCounter({required this.current, required this.total});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.paddingSmall,
        vertical: AppDimensions.paddingXSmall,
      ),
      decoration: BoxDecoration(
        color: AppColors.textPrimary.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(AppDimensions.radiusCircular),
      ),
      child: Text(
        '$current/$total',
        style: AppTextStyles.body2.copyWith(fontWeight: FontWeight.w600),
      ),
    );
  }
}

/// Widget nút phát âm
class _VolumeButton extends StatelessWidget {
  const _VolumeButton();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppDimensions.paddingSmall),
      decoration: BoxDecoration(
        color: AppColors.textPrimary.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(AppDimensions.radiusSmall),
      ),
      child: const Icon(
        Icons.volume_up,
        color: AppColors.textPrimary,
        size: AppDimensions.iconDefault,
      ),
    );
  }
}

/// Widget chỉ báo trang
class _PageIndicator extends StatelessWidget {
  final int itemCount;
  final int currentPage;

  const _PageIndicator({
    required this.itemCount,
    required this.currentPage,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(itemCount, (index) {
        return Container(
          margin: const EdgeInsets.symmetric(
            horizontal: AppDimensions.paddingXSmall,
          ),
          width: index == currentPage
              ? AppDimensions.iconDefault
              : AppDimensions.paddingSmall,
          height: AppDimensions.paddingSmall,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppDimensions.paddingXSmall),
            color: index == currentPage
                ? AppColors.primary
                : AppColors.borderDark,
          ),
        );
      }),
    );
  }
}
