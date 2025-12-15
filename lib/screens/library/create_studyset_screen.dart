import 'dart:typed_data';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../api/storage_api.dart';
import '../../providers/auth_provider.dart';
import '../../providers/lesson_provider.dart';
import '../../providers/ai_suggestion_provider.dart';
import '../../models/card_model.dart';
import '../../models/lesson_model.dart';
import '../../models/lesson_suggestion_result_model.dart';
import '../../widgets/common/app_scaffold.dart';
import '../../widgets/buttons/primary_button.dart';
import '../../widgets/buttons/secondary_button.dart';
import '../../widgets/ai_suggestion/lesson_ai_suggestion_dialog.dart';
import '../../core/config/app_config.dart';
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
  final ImagePicker _imagePicker = ImagePicker();
  final StorageApi _storageApi = StorageApi();

  List<FlashCardItem> flashCards = [];
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _titleController.text = '';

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
              imageUrl: card.imageURL,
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
      // Local bytes will be garbage collected automatically
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      title: widget.lessonToEdit != null ? 'Chỉnh sửa bộ thẻ' : 'Quản lý bộ thẻ',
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
          _buildAIButtons(),
          Expanded(
            child: ReorderableListView.builder(
              padding: const EdgeInsets.symmetric(
                horizontal: AppDimensions.paddingMedium,
              ),
              itemCount: flashCards.length,
              onReorder: (oldIndex, newIndex) {
                setState(() {
                  if (newIndex > oldIndex) newIndex -= 1;
                  final item = flashCards.removeAt(oldIndex);
                  flashCards.insert(newIndex, item);
                });
              },
              itemBuilder: (context, index) {
                return _buildFlashCardEditor(flashCards[index], index);
              },
            ),
          ),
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
    final hasImage = card.localImageBytes != null || card.imageUrl != null;
    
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
                  style: AppTextStyles.caption.copyWith(fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(width: AppDimensions.spaceSmall),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Mặt trước',
                              style: AppTextStyles.caption.copyWith(fontWeight: FontWeight.w500),
                            ),
                            const SizedBox(height: AppDimensions.spaceSmall),
                            TextField(
                              controller: card.frontController,
                              style: AppTextStyles.body1.copyWith(fontWeight: FontWeight.bold),
                              decoration: const InputDecoration(
                                hintText: 'Nhập từ',
                                hintStyle: AppTextStyles.hint,
                                border: InputBorder.none,
                                contentPadding: EdgeInsets.zero,
                                isDense: true,
                              ),
                              maxLines: null,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: AppDimensions.spaceDefault),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Mặt sau',
                              style: AppTextStyles.caption.copyWith(fontWeight: FontWeight.w500),
                            ),
                            const SizedBox(height: AppDimensions.spaceSmall),
                            TextField(
                              controller: card.backController,
                              style: AppTextStyles.body1.copyWith(fontWeight: FontWeight.bold),
                              decoration: const InputDecoration(
                                hintText: 'Nhập nghĩa',
                                hintStyle: AppTextStyles.hint,
                                border: InputBorder.none,
                                contentPadding: EdgeInsets.zero,
                                isDense: true,
                              ),
                              maxLines: null,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppDimensions.spaceSmall),
                  Row(
                    children: [
                      _buildIconButton(
                        Icons.image_outlined,
                        () => _pickImage(card),
                      ),
                      if (hasImage) ...[
                        const SizedBox(width: AppDimensions.spaceSmall),
                        _buildIconButton(Icons.visibility, () => _showImagePreviewDialog(card)),
                      ],
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppDimensions.spaceSmall),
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

  Widget _buildIconButton(IconData icon, VoidCallback? onTap) {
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
          color: onTap == null ? AppColors.textHint : AppColors.textSecondary,
          size: AppDimensions.iconSmall,
        ),
      ),
    );
  }

  Future<void> _pickImage(FlashCardItem card) async {
    ImageSource? source;

    if (kIsWeb) {
      source = ImageSource.gallery;
    } else {
      source = await showModalBottomSheet<ImageSource>(
        context: context,
        backgroundColor: AppColors.cardBackground,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(AppDimensions.radiusMedium)),
        ),
        builder: (context) => SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(AppDimensions.paddingMedium),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('Chọn ảnh cho thẻ', style: AppTextStyles.heading3),
                const SizedBox(height: AppDimensions.spaceDefault),
                ListTile(
                  leading: const Icon(Icons.camera_alt, color: AppColors.primary),
                  title: const Text('Chụp ảnh', style: AppTextStyles.body1),
                  onTap: () => Navigator.pop(context, ImageSource.camera),
                ),
                ListTile(
                  leading: const Icon(Icons.photo_library, color: AppColors.primary),
                  title: const Text('Chọn từ thư viện', style: AppTextStyles.body1),
                  onTap: () => Navigator.pop(context, ImageSource.gallery),
                ),
              ],
            ),
          ),
        ),
      );
    }

    if (source == null) return;

    try {
      final pickedFile = await _imagePicker.pickImage(
        source: source,
        maxWidth: 800,
        maxHeight: 800,
        imageQuality: 80,
      );

      if (pickedFile == null) return;

      // Store bytes locally in memory (not upload to Firebase yet)
      final imageBytes = await pickedFile.readAsBytes();

      if (mounted) {
        setState(() {
          card.localImageBytes = imageBytes;
          card.imageUrl = null; // Clear old URL if any
        });

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Đã chọn ảnh (sẽ upload khi lưu bộ thẻ)'),
            backgroundColor: AppColors.success,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Không thể chọn ảnh: $e'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  void _showImagePreviewDialog(FlashCardItem card) {
    showDialog(
      context: context,
      builder: (dialogContext) => Dialog(
        backgroundColor: AppColors.cardBackground,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
        ),
        child: Padding(
          padding: const EdgeInsets.all(AppDimensions.paddingMedium),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Xem ảnh', style: AppTextStyles.heading3),
                  IconButton(
                    onPressed: () => Navigator.pop(dialogContext),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
              const SizedBox(height: AppDimensions.spaceDefault),
              ClipRRect(
                borderRadius: BorderRadius.circular(AppDimensions.radiusSmall),
                child: _buildImageWidget(card),
              ),
              const SizedBox(height: AppDimensions.spaceDefault),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  TextButton.icon(
                    onPressed: () {
                      Navigator.pop(dialogContext);
                      _pickImage(card);
                    },
                    icon: const Icon(Icons.refresh, color: AppColors.primary),
                    label: const Text('Đổi ảnh', style: TextStyle(color: AppColors.primary)),
                  ),
                  TextButton.icon(
                    onPressed: () {
                      setState(() {
                        card.localImageBytes = null;
                        card.imageUrl = null;
                      });
                      Navigator.pop(dialogContext);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Đã xóa ảnh'),
                          backgroundColor: AppColors.success,
                        ),
                      );
                    },
                    icon: const Icon(Icons.delete_outline, color: AppColors.error),
                    label: const Text('Xóa ảnh', style: TextStyle(color: AppColors.error)),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildImageWidget(FlashCardItem card) {
    if (card.localImageBytes != null) {
      return Image.memory(
        card.localImageBytes!,
        width: double.infinity,
        height: 250,
        fit: BoxFit.contain,
      );
    } else if (card.imageUrl != null) {
      return CachedNetworkImage(
        imageUrl: card.imageUrl!,
        width: double.infinity,
        height: 250,
        fit: BoxFit.contain,
        placeholder: (_, __) => const Center(child: CircularProgressIndicator()),
        errorWidget: (_, __, ___) => Container(
          height: 250,
          color: AppColors.primaryBackground,
          child: const Center(child: Icon(Icons.broken_image, size: 48)),
        ),
      );
    }
    return const SizedBox.shrink();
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


  Widget _buildAIButtons() {
    return Consumer<AISuggestionProvider>(
      builder: (context, aiProvider, child) {
        final isProcessing = aiProvider.lessonSuggestionState.isLoading;
        final hasUploadedFile = aiProvider.hasUploadedFile;

        return Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppDimensions.paddingMedium,
            vertical: AppDimensions.paddingSmall,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: SecondaryButton(
                      text: hasUploadedFile ? 'Đã tải file' : 'Tải tài liệu',
                      icon: hasUploadedFile ? Icons.check_circle : Icons.upload_file,
                      onPressed: isProcessing ? null : () => _handleUploadDocument(aiProvider),
                    ),
                  ),
                  const SizedBox(width: AppDimensions.spaceSmall),
                  Expanded(
                    child: PrimaryButton(
                      text: isProcessing ? 'Đang xử lý...' : 'Gợi ý AI',
                      icon: isProcessing ? null : Icons.auto_awesome,
                      backgroundColor: AppColors.primary,
                      onPressed: isProcessing ? null : () => _handleAISuggestion(aiProvider),
                      isLoading: isProcessing,
                    ),
                  ),
                ],
              ),
              if (hasUploadedFile && aiProvider.uploadedFile != null)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Row(
                    children: [
                      const Icon(Icons.description, size: 16, color: AppColors.textSecondary),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          aiProvider.uploadedFile!.name,
                          style: AppTextStyles.caption.copyWith(color: AppColors.textSecondary),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close, size: 16, color: AppColors.textSecondary),
                        onPressed: () => aiProvider.clearUploadedFile(),
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                      ),
                    ],
                  ),
                ),
              if (isProcessing && aiProvider.progressMessage != null)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    aiProvider.progressMessage!,
                    style: AppTextStyles.caption.copyWith(color: AppColors.primary),
                  ),
                ),
              if (aiProvider.lessonSuggestionState.isError)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    aiProvider.lessonSuggestionState.errorMessage ?? 'Có lỗi xảy ra',
                    style: AppTextStyles.caption.copyWith(color: AppColors.error),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _handleUploadDocument(AISuggestionProvider aiProvider) async {
    if (!AppConfig.isGeminiConfigured) {
      _showApiKeyNotConfiguredDialog();
      return;
    }

    final success = await aiProvider.pickAndParseDocument();

    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Đã tải tài liệu thành công'),
          backgroundColor: AppColors.success,
        ),
      );
    } else if (!success && mounted && aiProvider.lessonSuggestionState.isError) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(aiProvider.lessonSuggestionState.errorMessage ?? 'Không thể đọc tài liệu'),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  Future<void> _handleAISuggestion(AISuggestionProvider aiProvider) async {
    if (!AppConfig.isGeminiConfigured) {
      _showApiKeyNotConfiguredDialog();
      return;
    }

    String? contentToAnalyze;

    if (aiProvider.hasExtractedContent) {
      contentToAnalyze = aiProvider.extractedContent;
    } else {
      final title = _titleController.text.trim();
      final description = _descriptionController.text.trim();

      if (title.isNotEmpty || description.isNotEmpty) {
        contentToAnalyze = '''
Tiêu đề bộ thẻ: $title
Mô tả: $description
''';
      }
    }

    if (contentToAnalyze == null || contentToAnalyze.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Vui lòng tải tài liệu hoặc nhập thông tin bộ thẻ trước'),
          backgroundColor: AppColors.warning,
        ),
      );
      return;
    }

    final success = await aiProvider.generateLessonSuggestion(
      additionalContent: contentToAnalyze,
    );

    if (success && mounted && aiProvider.hasLessonSuggestion) {
      final result = await LessonAISuggestionDialog.show(
        context,
        suggestion: aiProvider.lessonSuggestion!,
      );

      if (result != null && mounted) {
        _applySuggestion(result);
      }
    } else if (!success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(aiProvider.lessonSuggestionState.errorMessage ?? 'Không thể tạo gợi ý'),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  void _applySuggestion(LessonSuggestionResult suggestion) {
    setState(() {
      _titleController.text = suggestion.suggestedTitle;
      _descriptionController.text = suggestion.suggestedDescription;

      for (var card in flashCards) {
        card.frontController.dispose();
        card.backController.dispose();
      }
      flashCards.clear();

      for (int i = 0; i < suggestion.suggestedCards.length; i++) {
        final suggestedCard = suggestion.suggestedCards[i];
        flashCards.add(FlashCardItem(
          id: DateTime.now().millisecondsSinceEpoch + i,
          frontController: TextEditingController(text: suggestedCard.front),
          backController: TextEditingController(text: suggestedCard.back),
        ));
      }
    });

    Provider.of<AISuggestionProvider>(context, listen: false).clearLessonSuggestion();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Đã áp dụng gợi ý: ${suggestion.cardCount} flashcard'),
        backgroundColor: AppColors.success,
      ),
    );
  }

  void _showApiKeyNotConfiguredDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.cardBackground,
        title: const Text('Chưa cấu hình API', style: AppTextStyles.heading3),
        content: const Text(
          'Tính năng AI cần cấu hình Gemini API key. Vui lòng liên hệ quản trị viên để được hỗ trợ.',
          style: AppTextStyles.body2,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Đóng'),
          ),
        ],
      ),
    );
  }


  Future<void> _saveStudySet() async {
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
      final lessonProvider = Provider.of<LessonProvider>(context, listen: false);

      final creatorId = authProvider.user?.uid;
      if (creatorId == null) {
        throw Exception('User not logged in');
      }

      // Upload images to Firebase and get URLs
      final lessonId = widget.lessonToEdit?.id ?? 'lesson_${DateTime.now().millisecondsSinceEpoch}';
      
      for (var card in flashCards) {
        if (card.localImageBytes != null) {
          // Upload local image to Firebase
          final imageUrl = await _storageApi.uploadLessonImageFromBytes(
            lessonId,
            card.localImageBytes!,
          );
          card.imageUrl = imageUrl;
          card.localImageBytes = null; // Clear local bytes after upload
        }
      }

      final List<CardModel> cards = flashCards.asMap().entries.map((entry) {
        final index = entry.key;
        final item = entry.value;
        return CardModel(
          id: item.firestoreId ?? '',
          front: item.frontController.text.trim(),
          back: item.backController.text.trim(),
          imageURL: item.imageUrl,
          order: index,
          difficulty: 'new',
        );
      }).toList();

      bool success;
      if (widget.lessonToEdit != null) {
        success = await lessonProvider.updateLessonWithCards(
          lessonId: widget.lessonToEdit!.id,
          title: _titleController.text.trim(),
          description: _descriptionController.text.trim(),
          isPublic: widget.lessonToEdit!.isPublic,
          tags: widget.lessonToEdit!.tags,
          cards: cards,
        );
      } else {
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
          final updatedLesson = await lessonProvider.getLessonById(widget.lessonToEdit!.id);
          if (!mounted) return;
          Navigator.pop(context, updatedLesson);
        } else {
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
  final String? firestoreId;
  String? imageUrl;
  Uint8List? localImageBytes; // Store image bytes locally until save

  FlashCardItem({
    required this.id,
    required this.frontController,
    required this.backController,
    this.firestoreId,
    this.imageUrl,
    this.localImageBytes,
  });
}
