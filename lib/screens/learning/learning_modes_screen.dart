import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:microquest/routes/navigation_service.dart';
import 'package:microquest/models/lesson_model.dart';
import 'package:microquest/models/card_model.dart';
import 'package:microquest/models/enums/learning_mode.dart';
import 'package:microquest/providers/lesson_provider.dart';
import 'package:microquest/providers/auth_provider.dart';
import 'package:microquest/core/constants/app_colors.dart';
import 'package:microquest/core/constants/app_dimensions.dart';
import 'package:microquest/core/constants/app_text_styles.dart';
import 'package:microquest/widgets/common/app_scaffold.dart';
import 'package:microquest/widgets/common/loading_indicator.dart';
import 'package:microquest/widgets/common/confirmation_dialog.dart';
import '../library/create_studyset_screen.dart';

class LearningModesScreen extends StatefulWidget {
  final LessonModel lesson;

  const LearningModesScreen({super.key, required this.lesson});

  @override
  State<LearningModesScreen> createState() => _LearningModesScreenState();
}

class _LearningModesScreenState extends State<LearningModesScreen> {
  int currentPage = 0;
  List<CardModel> _cards = [];
  bool _isLoading = true;
  bool _isFront = true;
  late PageController _pageController;
  bool _isOwner = false;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: 0);
    _fetchCards();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _fetchCards() async {
    final lessonProvider = Provider.of<LessonProvider>(context, listen: false);
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final cards = await lessonProvider.getCards(widget.lesson.id);
    if (mounted) {
      setState(() {
        _cards = cards;
        _isLoading = false;
        // Check if current user is the lesson creator
        _isOwner = authProvider.user?.uid == widget.lesson.creatorId;
      });
    }
  }

  void _showDeleteConfirmation(BuildContext context) async {
    await ConfirmationDialog.show(
      context: context,
      title: 'Xóa học phần?',
      message:
          'Bạn có chắc chắn muốn xóa học phần này không? Hành động này không thể hoàn tác.',
      confirmText: 'Xóa',
      cancelText: 'Hủy',
      confirmColor: AppColors.error,
      icon: Icons.delete,
      onConfirm: () async {
        final lessonProvider = Provider.of<LessonProvider>(
          context,
          listen: false,
        );
        final success = await lessonProvider.deleteLesson(widget.lesson.id);
        if (mounted) {
          if (success) {
            NavigationService.pop(); // Exit screen
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(const SnackBar(content: Text('Đã xóa học phần')));
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(lessonProvider.errorMessage ?? 'Lỗi khi xóa'),
              ),
            );
          }
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      title: 'Chế độ học',
      showBackButton: true,
      actions: [
        if (_isOwner)
          IconButton(
            icon: const Icon(Icons.share, color: AppColors.textPrimary),
            onPressed: () {
              _onShare(context);
            },
          ),
        PopupMenuButton<String>(
          icon: const Icon(Icons.more_vert, color: AppColors.textPrimary),
          color: AppColors.secondaryBackground,
          onSelected: (value) {
            if (value == 'edit') {
              _onEdit(context);
            } else if (value == 'delete') {
              _showDeleteConfirmation(context);
            }
          },
          itemBuilder: (BuildContext context) {
            List<PopupMenuEntry<String>> items = [];

            // Only show Edit option if owner
            if (_isOwner) {
              items.add(
                const PopupMenuItem<String>(
                  value: 'edit',
                  child: Row(
                    children: [
                      Icon(
                        Icons.edit,
                        color: AppColors.textPrimary,
                        size: AppDimensions.iconMedium,
                      ),
                      SizedBox(width: AppDimensions.paddingSmall),
                      Text('Chỉnh sửa', style: AppTextStyles.body2),
                    ],
                  ),
                ),
              );
            }

            // Always show Delete option
            items.add(
              PopupMenuItem<String>(
                value: 'delete',
                child: Row(
                  children: [
                    const Icon(
                      Icons.delete,
                      color: AppColors.error,
                      size: AppDimensions.iconMedium,
                    ),
                    const SizedBox(width: AppDimensions.paddingSmall),
                    Text(
                      'Xóa',
                      style: AppTextStyles.body2.copyWith(
                        color: AppColors.error,
                      ),
                    ),
                  ],
                ),
              ),
            );

            return items;
          },
        ),
      ],
      body: _isLoading
          ? const LoadingIndicator()
          : SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Flashcard Preview Section
                  Padding(
                    padding: const EdgeInsets.all(AppDimensions.paddingLarge),
                    child: Column(
                      children: [
                        // Flashcard with PageView for swiping
                        SizedBox(
                          height: 240,
                          child: _cards.isEmpty
                              ? Container(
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
                                    borderRadius: BorderRadius.circular(
                                      AppDimensions.radiusXLarge,
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: AppColors.primary.withValues(
                                          alpha: 0.3,
                                        ),
                                        blurRadius: AppDimensions.paddingLarge,
                                        spreadRadius: 2,
                                        offset: const Offset(
                                          0,
                                          AppDimensions.paddingSmall,
                                        ),
                                      ),
                                    ],
                                  ),
                                  child: Center(
                                    child: Text(
                                      'Chưa có thẻ nào',
                                      style: AppTextStyles.heading1.copyWith(
                                        fontSize: 32,
                                      ),
                                      textAlign: TextAlign.center,
                                    ),
                                  ),
                                )
                              : PageView.builder(
                                  controller: _pageController,
                                  itemCount: _cards.length,
                                  onPageChanged: (int page) {
                                    setState(() {
                                      currentPage = page;
                                      _isFront =
                                          true; // Reset to front when swiping to a new card
                                    });
                                  },
                                  itemBuilder: (context, index) {
                                    return GestureDetector(
                                      onTap: () {
                                        setState(() {
                                          _isFront = !_isFront;
                                        });
                                      },
                                      child: Container(
                                        margin: const EdgeInsets.symmetric(
                                          horizontal: 4,
                                        ),
                                        decoration: BoxDecoration(
                                          gradient: LinearGradient(
                                            colors: [
                                              AppColors.gradientBlueStart,
                                              AppColors.gradientBlueEnd,
                                            ],
                                            begin: Alignment.topLeft,
                                            end: Alignment.bottomRight,
                                          ),
                                          borderRadius: BorderRadius.circular(
                                            AppDimensions.radiusXLarge,
                                          ),
                                          boxShadow: [
                                            BoxShadow(
                                              color: AppColors.primary
                                                  .withValues(alpha: 0.3),
                                              blurRadius:
                                                  AppDimensions.paddingLarge,
                                              spreadRadius: 2,
                                              offset: const Offset(
                                                0,
                                                AppDimensions.paddingSmall,
                                              ),
                                            ),
                                          ],
                                        ),
                                        child: Stack(
                                          children: [
                                            Center(
                                              child: Padding(
                                                padding: const EdgeInsets.all(
                                                  24.0,
                                                ),
                                                child: Column(
                                                  mainAxisAlignment:
                                                      MainAxisAlignment.center,
                                                  children: [
                                                    Text(
                                                      _isFront
                                                          ? _cards[index].front
                                                          : _cards[index].back,
                                                      style: AppTextStyles
                                                          .heading1
                                                          .copyWith(
                                                            fontSize: 32,
                                                          ),
                                                      textAlign:
                                                          TextAlign.center,
                                                      maxLines: 3,
                                                      overflow:
                                                          TextOverflow.ellipsis,
                                                    ),
                                                    const SizedBox(
                                                      height: AppDimensions
                                                          .spaceDefault,
                                                    ),
                                                    Container(
                                                      padding: const EdgeInsets.symmetric(
                                                        horizontal:
                                                            AppDimensions
                                                                .paddingMedium,
                                                        vertical: AppDimensions
                                                            .paddingXSmall,
                                                      ),
                                                      decoration: BoxDecoration(
                                                        color: AppColors
                                                            .textPrimary
                                                            .withValues(
                                                              alpha: 0.2,
                                                            ),
                                                        borderRadius:
                                                            BorderRadius.circular(
                                                              AppDimensions
                                                                  .radiusCircular,
                                                            ),
                                                      ),
                                                      child: Text(
                                                        _isFront
                                                            ? 'Nhấn để xem nghĩa'
                                                            : 'Nhấn để xem từ',
                                                        style:
                                                            AppTextStyles.body2,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ),
                                            Positioned(
                                              top: AppDimensions.paddingMedium,
                                              right:
                                                  AppDimensions.paddingMedium,
                                              child: Container(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                      horizontal: AppDimensions
                                                          .paddingSmall,
                                                      vertical: AppDimensions
                                                          .paddingXSmall,
                                                    ),
                                                decoration: BoxDecoration(
                                                  color: AppColors.textPrimary
                                                      .withValues(alpha: 0.2),
                                                  borderRadius:
                                                      BorderRadius.circular(
                                                        AppDimensions
                                                            .radiusCircular,
                                                      ),
                                                ),
                                                child: Text(
                                                  '${index + 1}/${_cards.length}',
                                                  style: AppTextStyles.body2
                                                      .copyWith(
                                                        fontWeight:
                                                            FontWeight.w600,
                                                      ),
                                                ),
                                              ),
                                            ),
                                            Positioned(
                                              bottom:
                                                  AppDimensions.paddingMedium,
                                              right:
                                                  AppDimensions.paddingMedium,
                                              child: Container(
                                                padding: const EdgeInsets.all(
                                                  AppDimensions.paddingSmall,
                                                ),
                                                decoration: BoxDecoration(
                                                  color: AppColors.textPrimary
                                                      .withValues(alpha: 0.2),
                                                  borderRadius:
                                                      BorderRadius.circular(
                                                        AppDimensions
                                                            .radiusSmall,
                                                      ),
                                                ),
                                                child: const Icon(
                                                  Icons.volume_up,
                                                  color: AppColors.textPrimary,
                                                  size:
                                                      AppDimensions.iconDefault,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    );
                                  },
                                ),
                        ),
                        const SizedBox(height: AppDimensions.paddingLarge),
                        // Page Indicator (Simplified for now, just dots if few cards, or maybe just remove if too many)
                        if (_cards.length > 1 && _cards.length <= 10)
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: List.generate(_cards.length, (index) {
                              return Container(
                                margin: const EdgeInsets.symmetric(
                                  horizontal: AppDimensions.paddingXSmall,
                                ),
                                width: index == currentPage
                                    ? AppDimensions.iconDefault
                                    : AppDimensions.paddingSmall,
                                height: AppDimensions.paddingSmall,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(
                                    AppDimensions.paddingXSmall,
                                  ),
                                  color: index == currentPage
                                      ? AppColors.primary
                                      : AppColors.borderDark,
                                ),
                              );
                            }),
                          ),
                      ],
                    ),
                  ),

                  const SizedBox(height: AppDimensions.paddingSmall),

                  // Course Info
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppDimensions.paddingLarge,
                    ),
                    child: Container(
                      padding: const EdgeInsets.all(
                        AppDimensions.paddingMedium,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.cardBackground,
                        borderRadius: BorderRadius.circular(
                          AppDimensions.radiusMedium,
                        ),
                        border: Border.all(
                          color: AppColors.borderLight,
                          width: 1,
                        ),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: AppDimensions.iconXLarge,
                            height: AppDimensions.iconXLarge,
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  AppColors.error,
                                  AppColors.error.withValues(alpha: 0.7),
                                ],
                              ),
                              borderRadius: BorderRadius.circular(
                                AppDimensions.radiusMedium,
                              ),
                            ),
                            child: Center(
                              child: Text(
                                widget.lesson.title.isNotEmpty
                                    ? widget.lesson.title
                                          .substring(0, 1)
                                          .toUpperCase()
                                    : '?',
                                style: AppTextStyles.body1.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: AppDimensions.paddingSmall),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  widget.lesson.title,
                                  style: AppTextStyles.body1.copyWith(
                                    fontWeight: FontWeight.bold,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(
                                  height: AppDimensions.paddingXSmall,
                                ),
                                Row(
                                  children: [
                                    const Icon(
                                      Icons.book,
                                      color: AppColors.textSecondary,
                                      size: AppDimensions.iconSmall,
                                    ),
                                    const SizedBox(
                                      width: AppDimensions.paddingXSmall,
                                    ),
                                    Text(
                                      '${widget.lesson.totalCards} thuật ngữ',
                                      style: AppTextStyles.body3,
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: AppDimensions.spaceXLarge),

                  // Learning Modes Section
                  const Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: AppDimensions.paddingLarge,
                    ),
                    child: Text(
                      'Chọn chế độ học',
                      style: AppTextStyles.heading2,
                    ),
                  ),

                  const SizedBox(height: AppDimensions.spaceDefault),

                  // Learning Modes
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppDimensions.paddingLarge,
                    ),
                    child: Column(
                      children: [
                        ...LearningMode.values.map((mode) {
                          return Padding(
                            padding: const EdgeInsets.only(
                              bottom: AppDimensions.paddingSmall,
                            ),
                            child: _buildLearningModeCard(mode: mode),
                          );
                        }),
                        const SizedBox(height: AppDimensions.spaceXLarge),
                      ],
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildLearningModeCard({required LearningMode mode}) {
    final iconColor = Color(mode.colorValue);
    final icon = IconData(mode.iconCodePoint, fontFamily: 'MaterialIcons');

    return Container(
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
        border: Border.all(color: AppColors.borderLight, width: 1),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            _navigateToLearningMode(mode);
          },
          borderRadius: BorderRadius.circular(AppDimensions.radiusLarge),
          child: Padding(
            padding: const EdgeInsets.all(AppDimensions.paddingMedium),
            child: Row(
              children: [
                Container(
                  width: AppDimensions.iconHuge,
                  height: AppDimensions.iconHuge,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [iconColor.withValues(alpha: 0.8), iconColor],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(
                      AppDimensions.radiusMedium,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: iconColor.withValues(alpha: 0.3),
                        blurRadius: AppDimensions.paddingSmall,
                        spreadRadius: 0,
                        offset: const Offset(0, AppDimensions.paddingXSmall),
                      ),
                    ],
                  ),
                  child: Icon(
                    icon,
                    color: AppColors.textPrimary,
                    size: AppDimensions.iconLarge,
                  ),
                ),
                const SizedBox(width: AppDimensions.spaceDefault),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        mode.displayName,
                        style: AppTextStyles.body1.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: AppDimensions.paddingXSmall),
                      Text(mode.description, style: AppTextStyles.body3),
                    ],
                  ),
                ),
                const Icon(
                  Icons.arrow_forward_ios,
                  color: AppColors.textSecondary,
                  size: AppDimensions.iconSmall,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _navigateToLearningMode(LearningMode mode) {
    // Navigate to specific learning mode
    switch (mode) {
      case LearningMode.flashcard:
        NavigationService.toFlashcardLearning(
          lesson: widget.lesson,
          cards: _cards,
        );
        break;
      case LearningMode.learn:
        // TODO: Navigate to Learn mode
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Chế độ học đang phát triển')),
        );
        break;
      case LearningMode.test:
        // TODO: Navigate to Test mode
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Chế độ kiểm tra đang phát triển')),
        );
        break;
      case LearningMode.match:
        // TODO: Navigate to Match mode
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Chế độ ghép thẻ đang phát triển')),
        );
        break;
      case LearningMode.blast:
        // TODO: Navigate to Blast mode
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Chế độ Blast đang phát triển')),
        );
        break;
    }
  }

  void _onEdit(BuildContext context) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => CreateStudySetScreen(lessonToEdit: widget.lesson),
      ),
    );

    // Refresh the screen if lesson was updated
    if (result != null && mounted) {
      _fetchCards();
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Đã cập nhật bộ thẻ')));
    }
  }

  void _onShare(BuildContext context) async {
    final lessonProvider = Provider.of<LessonProvider>(context, listen: false);

    // Show loading while fetching latest lesson data
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(child: CircularProgressIndicator()),
    );

    // Fetch latest lesson data to get current share code
    final latestLesson = await lessonProvider.getLessonById(widget.lesson.id);

    String? code = latestLesson?.shareCode;

    // If no code exists, generate one
    if (code == null || code.isEmpty) {
      code = await lessonProvider.shareLesson(widget.lesson.id);
    }

    // Close loading
    if (mounted) Navigator.pop(context);

    if (code != null && mounted) {
      _showShareDialog(context, code, lessonProvider);
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            lessonProvider.errorMessage ?? 'Lỗi khi tạo mã chia sẻ',
          ),
        ),
      );
    }
  }

  void _showShareDialog(
    BuildContext context,
    String code,
    LessonProvider lessonProvider,
  ) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.cardBackground,
        title: const Text(
          'Mã chia sẻ',
          style: TextStyle(color: AppColors.textPrimary),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Chia sẻ mã này để người khác có thể lưu bộ thẻ của bạn:',
              style: TextStyle(color: AppColors.textSecondary),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.secondaryBackground,
                borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    code,
                    style: AppTextStyles.heading2.copyWith(
                      color: AppColors.primary,
                      letterSpacing: 2,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.copy, color: AppColors.primary),
                    onPressed: () {
                      Clipboard.setData(ClipboardData(text: code));
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Đã sao chép mã'),
                          backgroundColor: Colors.green,
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () async {
              // Close current dialog
              Navigator.pop(context);

              // Show loading
              showDialog(
                context: context,
                barrierDismissible: false,
                builder: (context) =>
                    const Center(child: CircularProgressIndicator()),
              );

              final newCode = await lessonProvider.shareLesson(
                widget.lesson.id,
              );

              // Close loading
              if (mounted) Navigator.pop(context);

              if (newCode != null && mounted) {
                // Reopen dialog with new code
                _showShareDialog(context, newCode, lessonProvider);
              } else if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      lessonProvider.errorMessage ?? 'Lỗi khi tạo mã mới',
                    ),
                  ),
                );
              }
            },
            child: const Text(
              'Tạo mã mới',
              style: TextStyle(color: AppColors.primary),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              'Đóng',
              style: TextStyle(color: AppColors.textSecondary),
            ),
          ),
        ],
      ),
    );
  }
}
