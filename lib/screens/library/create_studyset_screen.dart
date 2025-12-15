import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/lesson_provider.dart';
import '../../models/card_model.dart';
import '../../models/lesson_model.dart';
import '../../widgets/common/app_scaffold.dart';
import '../../widgets/buttons/primary_button.dart';
import '../../widgets/buttons/secondary_button.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_dimensions.dart';
import '../../core/constants/app_text_styles.dart';

class CreateStudySetScreen extends StatefulWidget {
  final LessonModel? lessonToEdit;

  const CreateStudySetScreen({super.key, this.lessonToEdit});

  @override
  State<CreateStudySetScreen> createState() => _CreateStudySetScreenState();
}

class _CreateStudySetScreenState extends State<CreateStudySetScreen> {
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();

  List<FlashCardItem> flashCards = [];

  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _titleController.text = '';

    // Pre-fill data if editing
    if (widget.lessonToEdit != null) {
      _titleController.text = widget.lessonToEdit!.title;
      _descriptionController.text = widget.lessonToEdit!.description;
      _loadExistingCards();
    }
  }

  Future<void> _loadExistingCards() async {
    final lessonProvider = Provider.of<LessonProvider>(context, listen: false);
    final cards = await lessonProvider.getCards(widget.lessonToEdit!.id);

    setState(() {
      flashCards = cards
          .map(
            (card) => FlashCardItem(
              id: DateTime.now().millisecondsSinceEpoch + cards.indexOf(card),
              frontController: TextEditingController(text: card.front),
              backController: TextEditingController(text: card.back),
              firestoreId: card.id,
            ),
          )
          .toList();
    });
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    for (var card in flashCards) {
      card.frontController.dispose();
      card.backController.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      title: widget.lessonToEdit != null
          ? 'Chỉnh sửa bộ thẻ'
          : 'Quản lý bộ thẻ',
      actions: [
        Padding(
          padding: const EdgeInsets.only(right: AppDimensions.paddingSmall),
          child: _isSaving
              ? const SizedBox(
                  width: 40,
                  height: 40,
                  child: Center(
                    child: SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        color: AppColors.textPrimary,
                        strokeWidth: 2,
                      ),
                    ),
                  ),
                )
              : SecondaryButton(text: 'Lưu', onPressed: _saveStudySet),
        ),
      ],
      body: Column(
        children: [
          // Study Set Title Input
          Container(
            margin: const EdgeInsets.fromLTRB(
              AppDimensions.marginMedium,
              AppDimensions.marginMedium,
              AppDimensions.marginMedium,
              AppDimensions.marginSmall,
            ),
            padding: const EdgeInsets.symmetric(
              horizontal: AppDimensions.paddingMedium,
              vertical: AppDimensions.paddingSmall,
            ),
            decoration: BoxDecoration(
              color: AppColors.secondaryBackground,
              borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
            ),
            child: TextField(
              controller: _titleController,
              style: AppTextStyles.body1.copyWith(fontWeight: FontWeight.bold),
              decoration: const InputDecoration(
                hintText: 'Nhập tiêu đề bộ thẻ',
                hintStyle: AppTextStyles.hint,
                border: InputBorder.none,
                contentPadding: EdgeInsets.zero,
              ),
            ),
          ),

          // Study Set Description Input
          Container(
            margin: const EdgeInsets.fromLTRB(
              AppDimensions.marginMedium,
              0,
              AppDimensions.marginMedium,
              AppDimensions.marginSmall,
            ),
            padding: const EdgeInsets.symmetric(
              horizontal: AppDimensions.paddingMedium,
              vertical: AppDimensions.paddingSmall,
            ),
            decoration: BoxDecoration(
              color: AppColors.secondaryBackground,
              borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
            ),
            child: TextField(
              controller: _descriptionController,
              style: AppTextStyles.body2,
              maxLines: 3,
              minLines: 1,
              decoration: const InputDecoration(
                hintText: 'Nhập mô tả nội dung (không bắt buộc)',
                hintStyle: AppTextStyles.hint,
                border: InputBorder.none,
                contentPadding: EdgeInsets.zero,
              ),
            ),
          ),

          // Action Buttons (Upload & AI)
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppDimensions.paddingMedium,
              vertical: AppDimensions.paddingSmall,
            ),
            child: Row(
              children: [
                Expanded(
                  child: SecondaryButton(
                    text: 'Tải tài liệu',
                    icon: Icons.upload_file,
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Tính năng tải tài liệu đang phát triển',
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(width: AppDimensions.spaceSmall),
                Expanded(
                  child: PrimaryButton(
                    text: 'Gợi ý AI',
                    icon: Icons.auto_awesome,
                    backgroundColor: AppColors.primary,
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Tính năng AI đang phát triển'),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),

          // Flashcards List
          Expanded(
            child: ReorderableListView.builder(
              padding: const EdgeInsets.symmetric(
                horizontal: AppDimensions.paddingMedium,
              ),
              itemCount: flashCards.length,
              onReorder: (oldIndex, newIndex) {
                setState(() {
                  if (newIndex > oldIndex) {
                    newIndex -= 1;
                  }
                  final item = flashCards.removeAt(oldIndex);
                  flashCards.insert(newIndex, item);
                });
              },
              itemBuilder: (context, index) {
                return _buildFlashCardEditor(flashCards[index], index);
              },
            ),
          ),

          // Bottom info text
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppDimensions.paddingMedium,
              vertical: AppDimensions.paddingSmall,
            ),
            child: const Text(
              'Đã đến cuối danh sách • Thêm thẻ mới bằng nút tròn bên dưới',
              style: AppTextStyles.body3,
              textAlign: TextAlign.center,
            ),
          ),

          const SizedBox(height: 70),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _addNewCard,
        backgroundColor: AppColors.primary,
        child: const Icon(
          Icons.add,
          color: AppColors.textPrimary,
          size: AppDimensions.iconLarge,
        ),
      ),
    );
  }

  Widget _buildFlashCardEditor(FlashCardItem card, int index) {
    return Container(
      key: ValueKey(card.id),
      margin: const EdgeInsets.only(bottom: AppDimensions.marginSmall),
      decoration: BoxDecoration(
        color: AppColors.secondaryBackground,
        borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppDimensions.paddingMedium),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Card number and drag handle
            Column(
              children: [
                const Icon(
                  Icons.drag_indicator,
                  color: AppColors.textHint,
                  size: AppDimensions.iconDefault,
                ),
                const SizedBox(height: AppDimensions.paddingXSmall),
                Text(
                  '${index + 1}',
                  style: AppTextStyles.caption.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(width: AppDimensions.spaceSmall),
            // Front and Back sections
            Expanded(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Front side
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Mặt trước',
                          style: AppTextStyles.caption.copyWith(
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: AppDimensions.spaceSmall),
                        TextField(
                          controller: card.frontController,
                          style: AppTextStyles.body1.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                          decoration: const InputDecoration(
                            hintText: 'Nhập từ',
                            hintStyle: AppTextStyles.hint,
                            border: InputBorder.none,
                            contentPadding: EdgeInsets.zero,
                            isDense: true,
                          ),
                          maxLines: null,
                        ),
                        const SizedBox(height: AppDimensions.spaceSmall),
                        Row(
                          children: [
                            _buildIconButton(Icons.volume_up, () {
                              // Play audio for front
                            }),
                            const SizedBox(width: AppDimensions.spaceSmall),
                            _buildIconButton(Icons.image_outlined, () {
                              // Add image for front
                            }),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: AppDimensions.spaceDefault),
                  // Back side
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Mặt sau',
                          style: AppTextStyles.caption.copyWith(
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: AppDimensions.spaceSmall),
                        TextField(
                          controller: card.backController,
                          style: AppTextStyles.body1.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                          decoration: const InputDecoration(
                            hintText: 'Nhập nghĩa',
                            hintStyle: AppTextStyles.hint,
                            border: InputBorder.none,
                            contentPadding: EdgeInsets.zero,
                            isDense: true,
                          ),
                          maxLines: null,
                        ),
                        const SizedBox(height: AppDimensions.spaceSmall),
                        Row(
                          children: [
                            _buildIconButton(Icons.volume_up, () {
                              // Play audio for back
                            }),
                            const SizedBox(width: AppDimensions.spaceSmall),
                            _buildIconButton(Icons.image_outlined, () {
                              // Add image for back
                            }),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppDimensions.spaceSmall),
            // Delete button
            IconButton(
              onPressed: () {
                setState(() {
                  flashCards.removeAt(index);
                });
              },
              icon: const Icon(
                Icons.delete_outline,
                color: AppColors.error,
                size: AppDimensions.iconMedium,
              ),
              padding: const EdgeInsets.all(AppDimensions.paddingSmall),
              constraints: const BoxConstraints(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildIconButton(IconData icon, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppDimensions.radiusSmall),
      child: Container(
        padding: const EdgeInsets.all(AppDimensions.paddingSmall),
        decoration: BoxDecoration(
          color: AppColors.primaryBackground,
          borderRadius: BorderRadius.circular(AppDimensions.radiusSmall),
        ),
        child: Icon(
          icon,
          color: AppColors.textSecondary,
          size: AppDimensions.iconSmall,
        ),
      ),
    );
  }

  void _addNewCard() {
    setState(() {
      flashCards.add(
        FlashCardItem(
          id: DateTime.now().millisecondsSinceEpoch,
          frontController: TextEditingController(),
          backController: TextEditingController(),
        ),
      );
    });
  }

  void _saveStudySet() async {
    // Validate inputs
    if (_titleController.text.trim().isEmpty) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Vui lòng nhập tiêu đề bộ thẻ'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    if (flashCards.isEmpty) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Vui lòng thêm ít nhất một thẻ'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    // Validate cards content
    for (int i = 0; i < flashCards.length; i++) {
      if (flashCards[i].frontController.text.trim().isEmpty ||
          flashCards[i].backController.text.trim().isEmpty) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Thẻ số ${i + 1} chưa có nội dung'),
            backgroundColor: AppColors.error,
          ),
        );
        return;
      }
    }

    setState(() {
      _isSaving = true;
    });

    try {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final lessonProvider = Provider.of<LessonProvider>(
        context,
        listen: false,
      );

      final creatorId = authProvider.user?.uid;
      if (creatorId == null) {
        throw Exception('User not logged in');
      }

      // Convert FlashCardItems to CardModels
      final List<CardModel> cards = flashCards.asMap().entries.map((entry) {
        final index = entry.key;
        final item = entry.value;
        return CardModel(
          id: item.firestoreId ?? '', // Use existing ID if available
          front: item.frontController.text.trim(),
          back: item.backController.text.trim(),
          order: index,
          difficulty: 'new',
        );
      }).toList();

      bool success;
      if (widget.lessonToEdit != null) {
        // Update existing lesson
        success = await lessonProvider.updateLessonWithCards(
          lessonId: widget.lessonToEdit!.id,
          title: _titleController.text.trim(),
          description: _descriptionController.text.trim(),
          isPublic: widget.lessonToEdit!.isPublic,
          tags: widget.lessonToEdit!.tags,
          cards: cards,
        );
      } else {
        // Create new lesson
        success = await lessonProvider.createLessonWithCards(
          title: _titleController.text.trim(),
          description: _descriptionController.text.trim(),
          creatorId: creatorId,
          isPublic: true,
          tags: [],
          cards: cards,
        );
      }

      if (success) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              widget.lessonToEdit != null
                  ? 'Đã cập nhật bộ thẻ thành công!'
                  : 'Đã lưu bộ thẻ thành công!',
            ),
            backgroundColor: AppColors.success,
          ),
        );

        if (widget.lessonToEdit != null) {
          // Return updated lesson
          final updatedLesson = await lessonProvider.getLessonById(
            widget.lessonToEdit!.id,
          );
          if (!mounted) return;
          Navigator.pop(context, updatedLesson);
        } else {
          // Find the created lesson to return it
          try {
            final createdLesson = lessonProvider.userLessons.firstWhere(
              (lesson) => lesson.title == _titleController.text.trim(),
              orElse: () => lessonProvider.userLessons.first,
            );
            if (!mounted) return;
            Navigator.pop(context, createdLesson);
          } catch (e) {
            if (!mounted) return;
            Navigator.pop(context);
          }
        }
      } else {
        throw Exception(lessonProvider.errorMessage ?? 'Unknown error');
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Lỗi khi lưu bộ thẻ: $e'),
          backgroundColor: AppColors.error,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }
}

class FlashCardItem {
  final int id;
  final TextEditingController frontController;
  final TextEditingController backController;
  final String? firestoreId; // ID from Firestore if editing existing card

  FlashCardItem({
    required this.id,
    required this.frontController,
    required this.backController,
    this.firestoreId,
  });
}
