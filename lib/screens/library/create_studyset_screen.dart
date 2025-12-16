import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../../api/storage_api.dart';
import '../../core/config/app_config.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_dimensions.dart';
import '../../core/constants/app_text_styles.dart';
import '../../models/card_model.dart';
import '../../models/lesson_model.dart';
import '../../models/lesson_suggestion_result_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/lesson_provider.dart';
import '../../providers/ai_suggestion_provider.dart';
import '../../widgets/common/app_scaffold.dart';
import '../../widgets/common/ai_buttons_widget.dart';
import '../../widgets/common/content_info_section.dart';
import '../../widgets/buttons/secondary_button.dart';
import '../../widgets/ai_suggestion/lesson_ai_suggestion_dialog.dart';
import '../../widgets/dialogs/api_key_not_configured_dialog.dart';
import '../../widgets/library/create_studyset/flashcard_item_model.dart';
import '../../widgets/library/create_studyset/flashcard_editor_item.dart';
import '../../widgets/library/create_studyset/image_preview_dialog.dart';
import '../../widgets/library/create_studyset/image_source_bottom_sheet.dart';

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

  List<FlashCardItem> _flashCards = [];
  bool _isSaving = false;

  bool get _isEditMode => widget.lessonToEdit != null;

  @override
  void initState() {
    super.initState();
    _initializeData();
  }

  void _initializeData() {
    if (_isEditMode) {
      _titleController.text = widget.lessonToEdit!.title;
      _descriptionController.text = widget.lessonToEdit!.description;
      _loadExistingCards();
    }
  }

  Future<void> _loadExistingCards() async {
    final lessonProvider = Provider.of<LessonProvider>(context, listen: false);
    final cards = await lessonProvider.getCards(widget.lessonToEdit!.id);

    setState(() {
      _flashCards = cards
          .map((card) => FlashCardItem(
                id: DateTime.now().millisecondsSinceEpoch + cards.indexOf(card),
                frontController: TextEditingController(text: card.front),
                backController: TextEditingController(text: card.back),
                firestoreId: card.id,
                imageUrl: card.imageURL,
              ))
          .toList();
    });
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    for (var card in _flashCards) {
      card.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      title: _isEditMode ? 'Chỉnh sửa bộ thẻ' : 'Quản lý bộ thẻ',
      actions: [_buildSaveButton()],
      body: _buildBody(),
      floatingActionButton: _buildAddCardFAB(),
    );
  }

  Widget _buildSaveButton() {
    return Padding(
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
    );
  }

  Widget _buildBody() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isSmallScreen = constraints.maxHeight < 600;
        
        return Column(
          children: [
            ContentInfoSection.forStudyset(
              titleController: _titleController,
              descriptionController: _descriptionController,
              aiButtonsWidget: AIButtonsWidget(
                onUploadDocument: _handleUploadDocument,
                onAISuggestion: _handleAISuggestion,
                isLessonMode: true,
              ),
            ),
            SizedBox(height: isSmallScreen ? AppDimensions.spaceSmall : AppDimensions.spaceDefault),
            Expanded(child: _buildFlashCardList()),
            _buildEndOfListIndicator(),
            const SizedBox(height: 70),
          ],
        );
      },
    );
  }

  Widget _buildFlashCardList() {
    return ReorderableListView.builder(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.paddingMedium,
      ),
      itemCount: _flashCards.length,
      onReorder: _onReorderCards,
      itemBuilder: (context, index) {
        final card = _flashCards[index];
        return FlashcardEditorItem(
          key: ValueKey(card.id),
          card: card,
          index: index,
          onDelete: () => _deleteCard(index),
          onPickImage: () => _pickImage(card),
          onPreviewImage: () => _showImagePreview(card),
        );
      },
    );
  }

  Widget _buildEndOfListIndicator() {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.paddingMedium,
        vertical: AppDimensions.paddingSmall,
      ),
      child: const Text(
        'Đã đến cuối danh sách • Thêm thẻ mới bằng nút tròn bên dưới',
        style: AppTextStyles.body3,
        textAlign: TextAlign.center,
      ),
    );
  }

  Widget _buildAddCardFAB() {
    return FloatingActionButton(
      onPressed: _addNewCard,
      backgroundColor: AppColors.primary,
      child: const Icon(
        Icons.add,
        color: AppColors.textPrimary,
        size: AppDimensions.iconLarge,
      ),
    );
  }

  // ============ Card Management ============

  void _addNewCard() {
    setState(() {
      _flashCards.add(FlashCardItem(
        id: DateTime.now().millisecondsSinceEpoch,
        frontController: TextEditingController(),
        backController: TextEditingController(),
      ));
    });
  }

  void _deleteCard(int index) {
    setState(() {
      _flashCards.removeAt(index);
    });
  }

  void _onReorderCards(int oldIndex, int newIndex) {
    setState(() {
      if (newIndex > oldIndex) newIndex -= 1;
      final item = _flashCards.removeAt(oldIndex);
      _flashCards.insert(newIndex, item);
    });
  }

  // ============ Image Handling ============

  Future<void> _pickImage(FlashCardItem card) async {
    ImageSource? source;

    if (kIsWeb) {
      source = ImageSource.gallery;
    } else {
      source = await ImageSourceBottomSheet.show(context);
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

      final imageBytes = await pickedFile.readAsBytes();

      if (mounted) {
        setState(() {
          card.localImageBytes = imageBytes;
          card.imageUrl = null;
        });

        _showSnackBar('Đã chọn ảnh (sẽ upload khi lưu bộ thẻ)', AppColors.success);
      }
    } catch (e) {
      if (mounted) {
        _showSnackBar('Không thể chọn ảnh: $e', AppColors.error);
      }
    }
  }

  void _showImagePreview(FlashCardItem card) {
    ImagePreviewDialog.show(
      context,
      card: card,
      onChangeImage: () => _pickImage(card),
      onDeleteImage: () {
        setState(() {
          card.localImageBytes = null;
          card.imageUrl = null;
        });
        _showSnackBar('Đã xóa ảnh', AppColors.success);
      },
    );
  }

  // ============ AI Features ============

  Future<void> _handleUploadDocument() async {
    if (!AppConfig.isGeminiConfigured) {
      ApiKeyNotConfiguredDialog.show(context);
      return;
    }

    final aiProvider = Provider.of<AISuggestionProvider>(context, listen: false);
    final success = await aiProvider.pickAndParseDocument();

    if (!mounted) return;

    if (success) {
      _showSnackBar('Đã tải tài liệu thành công', AppColors.success);
    } else if (aiProvider.lessonSuggestionState.isError) {
      _showSnackBar(
        aiProvider.lessonSuggestionState.errorMessage ?? 'Không thể đọc tài liệu',
        AppColors.error,
      );
    }
  }

  Future<void> _handleAISuggestion() async {
    if (!AppConfig.isGeminiConfigured) {
      ApiKeyNotConfiguredDialog.show(context);
      return;
    }

    final aiProvider = Provider.of<AISuggestionProvider>(context, listen: false);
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
      _showSnackBar(
        'Vui lòng tải tài liệu hoặc nhập thông tin bộ thẻ trước',
        AppColors.warning,
      );
      return;
    }

    final success = await aiProvider.generateLessonSuggestion(
      additionalContent: contentToAnalyze,
    );

    if (!mounted) return;

    if (success && aiProvider.hasLessonSuggestion) {
      final result = await LessonAISuggestionDialog.show(
        context,
        suggestion: aiProvider.lessonSuggestion!,
      );

      if (result != null && mounted) {
        _applySuggestion(result);
      }
    } else if (!success) {
      _showSnackBar(
        aiProvider.lessonSuggestionState.errorMessage ?? 'Không thể tạo gợi ý',
        AppColors.error,
      );
    }
  }

  void _applySuggestion(LessonSuggestionResult suggestion) {
    setState(() {
      _titleController.text = suggestion.suggestedTitle;
      _descriptionController.text = suggestion.suggestedDescription;

      for (var card in _flashCards) {
        card.dispose();
      }
      _flashCards.clear();

      for (int i = 0; i < suggestion.suggestedCards.length; i++) {
        final suggestedCard = suggestion.suggestedCards[i];
        _flashCards.add(FlashCardItem(
          id: DateTime.now().millisecondsSinceEpoch + i,
          frontController: TextEditingController(text: suggestedCard.front),
          backController: TextEditingController(text: suggestedCard.back),
        ));
      }
    });

    Provider.of<AISuggestionProvider>(context, listen: false).clearLessonSuggestion();
    _showSnackBar('Đã áp dụng gợi ý: ${suggestion.cardCount} flashcard', AppColors.success);
  }

  // ============ Save Logic ============

  Future<void> _saveStudySet() async {
    if (!_validateInput()) return;

    setState(() => _isSaving = true);

    try {
      await _uploadImages();
      await _saveToFirestore();
    } catch (e) {
      if (mounted) {
        _showSnackBar('Lỗi khi lưu bộ thẻ: $e', AppColors.error);
      }
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  bool _validateInput() {
    if (_titleController.text.trim().isEmpty) {
      _showSnackBar('Vui lòng nhập tiêu đề bộ thẻ', AppColors.error);
      return false;
    }

    if (_flashCards.isEmpty) {
      _showSnackBar('Vui lòng thêm ít nhất một thẻ', AppColors.error);
      return false;
    }

    for (int i = 0; i < _flashCards.length; i++) {
      if (_flashCards[i].frontController.text.trim().isEmpty ||
          _flashCards[i].backController.text.trim().isEmpty) {
        _showSnackBar('Thẻ số ${i + 1} chưa có nội dung', AppColors.error);
        return false;
      }
    }

    return true;
  }

  Future<void> _uploadImages() async {
    final lessonId = widget.lessonToEdit?.id ?? 
        'lesson_${DateTime.now().millisecondsSinceEpoch}';

    for (var card in _flashCards) {
      if (card.localImageBytes != null) {
        final imageUrl = await _storageApi.uploadLessonImageFromBytes(
          lessonId,
          card.localImageBytes!,
        );
        card.imageUrl = imageUrl;
        card.localImageBytes = null;
      }
    }
  }

  Future<void> _saveToFirestore() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final lessonProvider = Provider.of<LessonProvider>(context, listen: false);

    final creatorId = authProvider.user?.uid;
    if (creatorId == null) {
      throw Exception('User not logged in');
    }

    final cards = _buildCardModels();
    bool success;

    if (_isEditMode) {
      success = await lessonProvider.updateLessonWithCards(
        lessonId: widget.lessonToEdit!.id,
        title: _titleController.text.trim(),
        description: _descriptionController.text.trim(),
        tags: widget.lessonToEdit!.tags,
        cards: cards,
      );
    } else {
      success = await lessonProvider.createLessonWithCards(
        title: _titleController.text.trim(),
        description: _descriptionController.text.trim(),
        creatorId: creatorId,
        tags: [],
        cards: cards,
      );
    }

    if (success) {
      await _handleSaveSuccess(lessonProvider);
    } else {
      throw Exception(lessonProvider.errorMessage ?? 'Unknown error');
    }
  }

  List<CardModel> _buildCardModels() {
    return _flashCards.asMap().entries.map((entry) {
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
  }

  Future<void> _handleSaveSuccess(LessonProvider lessonProvider) async {
    if (!mounted) return;

    _showSnackBar(
      _isEditMode ? 'Đã cập nhật bộ thẻ thành công!' : 'Đã lưu bộ thẻ thành công!',
      AppColors.success,
    );

    if (_isEditMode) {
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
  }

  // ============ Helpers ============

  void _showSnackBar(String message, Color backgroundColor) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: backgroundColor),
    );
  }
}
