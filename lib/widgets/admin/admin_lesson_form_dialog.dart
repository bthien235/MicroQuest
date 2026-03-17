import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/lesson_provider.dart';
import '../../providers/user_provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/ai_suggestion_provider.dart';
import '../../models/lesson_model.dart';
import '../../models/card_model.dart';
import '../../models/user_model.dart';
import '../../models/lesson_suggestion_result_model.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_text_styles.dart';
import '../../core/constants/app_dimensions.dart';
import '../../core/config/app_config.dart';
import '../../widgets/common/ai_buttons_widget.dart';
import '../../widgets/ai_suggestion/lesson_ai_suggestion_dialog.dart';
import '../../widgets/dialogs/api_key_not_configured_dialog.dart';

/// Dialog for creating/editing lessons by admin
/// Includes user selection for assigning creator and cards management
class AdminLessonFormDialog extends StatefulWidget {
  final LessonModel? lesson;

  const AdminLessonFormDialog({super.key, this.lesson});

  @override
  State<AdminLessonFormDialog> createState() => _AdminLessonFormDialogState();
}

class _AdminLessonFormDialogState extends State<AdminLessonFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _titleController;
  late TextEditingController _descriptionController;
  late TextEditingController _tagsController;
  String? _selectedCreatorId;
  List<CardModel> _cards = [];
  bool _isLoading = false;
  bool _isLoadingCards = false;

  bool get isEditing => widget.lesson != null;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.lesson?.title ?? '');
    _descriptionController = TextEditingController(text: widget.lesson?.description ?? '');
    _tagsController = TextEditingController(text: widget.lesson?.tags.join(', ') ?? '');
    _selectedCreatorId = widget.lesson?.creatorId;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final userProvider = context.read<UserProvider>();
      if (userProvider.allUsers.isEmpty) {
        userProvider.getAllUsers();
      }
      if (!isEditing && _selectedCreatorId == null) {
        final authProvider = context.read<AuthProvider>();
        setState(() => _selectedCreatorId = authProvider.user?.uid);
      }
      // Load existing cards if editing
      if (isEditing) {
        _loadCards();
      }
    });
  }

  Future<void> _loadCards() async {
    setState(() => _isLoadingCards = true);
    final lessonProvider = context.read<LessonProvider>();
    final cards = await lessonProvider.getCards(widget.lesson!.id);
    setState(() {
      _cards = cards;
      _isLoadingCards = false;
    });
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _tagsController.dispose();
    super.dispose();
  }

  void _addCard() {
    setState(() {
      _cards.add(CardModel(
        id: 'new_${DateTime.now().millisecondsSinceEpoch}',
        front: '',
        back: '',
        order: _cards.length,
        difficulty: 'easy',
      ));
    });
  }

  void _removeCard(int index) {
    setState(() => _cards.removeAt(index));
  }

  void _updateCard(int index, {String? front, String? back}) {
    final card = _cards[index];
    setState(() {
      _cards[index] = CardModel(
        id: card.id,
        front: front ?? card.front,
        back: back ?? card.back,
        order: card.order,
        difficulty: card.difficulty,
        imageURL: card.imageURL,
      );
    });
  }

  // ============ AI Features ============

  Future<void> _handleUploadDocument() async {
    if (!AppConfig.isGeminiConfigured) {
      ApiKeyNotConfiguredDialog.show(context);
      return;
    }

    final aiProvider = context.read<AISuggestionProvider>();
    final success = await aiProvider.pickAndParseDocument();

    if (mounted) {
      if (success) {
        _showSnackBar('Đã tải tài liệu thành công', AppColors.success);
      } else if (aiProvider.lessonSuggestionState.isError) {
        _showSnackBar(
          aiProvider.lessonSuggestionState.errorMessage ?? 'Không thể đọc tài liệu',
          AppColors.error,
        );
      }
    }
  }

  Future<void> _handleAISuggestion() async {
    if (!AppConfig.isGeminiConfigured) {
      ApiKeyNotConfiguredDialog.show(context);
      return;
    }

    final aiProvider = context.read<AISuggestionProvider>();
    String? contentToAnalyze;

    if (aiProvider.hasExtractedContent) {
      contentToAnalyze = aiProvider.extractedContent;
    } else {
      final title = _titleController.text.trim();
      final description = _descriptionController.text.trim();

      if (title.isNotEmpty || description.isNotEmpty) {
        contentToAnalyze = 'Tiêu đề bộ thẻ: $title\nMô tả: $description';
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

    if (success && mounted && aiProvider.hasLessonSuggestion) {
      final result = await LessonAISuggestionDialog.show(
        context,
        suggestion: aiProvider.lessonSuggestion!,
      );

      if (result != null && mounted) {
        _applySuggestion(result);
      }
    } else if (!success && mounted) {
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

      // Clear existing cards and add new ones from AI
      _cards.clear();
      for (int i = 0; i < suggestion.suggestedCards.length; i++) {
        final suggestedCard = suggestion.suggestedCards[i];
        _cards.add(CardModel(
          id: 'new_${DateTime.now().millisecondsSinceEpoch}_$i',
          front: suggestedCard.front,
          back: suggestedCard.back,
          order: i,
          difficulty: 'easy',
        ));
      }
    });

    context.read<AISuggestionProvider>().clearLessonSuggestion();
    _showSnackBar('Đã áp dụng gợi ý: ${suggestion.cardCount} flashcard', AppColors.success);
  }

  void _showSnackBar(String message, Color backgroundColor) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: backgroundColor),
    );
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedCreatorId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Vui lòng chọn người tạo'), backgroundColor: AppColors.error),
      );
      return;
    }

    // Validate cards
    final validCards = _cards.where((c) => c.front.trim().isNotEmpty && c.back.trim().isNotEmpty).toList();

    setState(() => _isLoading = true);

    final lessonProvider = context.read<LessonProvider>();
    final tags = _tagsController.text.split(',').map((t) => t.trim()).where((t) => t.isNotEmpty).toList();

    bool success;
    if (isEditing) {
      success = await lessonProvider.updateLessonWithCards(
        lessonId: widget.lesson!.id,
        title: _titleController.text.trim(),
        description: _descriptionController.text.trim(),
        tags: tags,
        cards: validCards,
      );
    } else {
      success = await lessonProvider.createLessonWithCards(
        title: _titleController.text.trim(),
        description: _descriptionController.text.trim(),
        creatorId: _selectedCreatorId!,
        tags: tags,
        cards: validCards,
      );
    }

    setState(() => _isLoading = false);

    if (!mounted) return;

    if (success) {
      lessonProvider.fetchLessons();
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(isEditing ? 'Đã cập nhật bộ thẻ' : 'Đã tạo bộ thẻ mới'),
          backgroundColor: AppColors.success,
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Lỗi: ${lessonProvider.errorMessage}'), backgroundColor: AppColors.error),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final userProvider = context.watch<UserProvider>();
    final screenSize = MediaQuery.of(context).size;

    return Dialog(
      backgroundColor: AppColors.cardBackground,
      child: Container(
        constraints: BoxConstraints(
          maxWidth: screenSize.width * 0.9,
          maxHeight: screenSize.height * 0.85,
        ),
        padding: const EdgeInsets.all(AppDimensions.paddingLarge),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              children: [
                Icon(isEditing ? Icons.edit : Icons.add, color: AppColors.primary),
                const SizedBox(width: AppDimensions.marginSmall),
                Text(isEditing ? 'Sửa bộ thẻ' : 'Tạo bộ thẻ mới', style: AppTextStyles.heading2),
                const Spacer(),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
            const Divider(),
            // Content
            Expanded(
              child: Form(
                key: _formKey,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Left: Lesson info
                    Expanded(
                      flex: 2,
                      child: SingleChildScrollView(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            TextFormField(
                              controller: _titleController,
                              style: AppTextStyles.body1,
                              decoration: _buildInputDecoration('Tiêu đề', Icons.title),
                              validator: (value) => value == null || value.trim().isEmpty ? 'Vui lòng nhập tiêu đề' : null,
                            ),
                            const SizedBox(height: AppDimensions.marginMedium),
                            TextFormField(
                              controller: _descriptionController,
                              style: AppTextStyles.body1,
                              maxLines: 2,
                              decoration: _buildInputDecoration('Mô tả', Icons.description),
                            ),
                            const SizedBox(height: AppDimensions.marginMedium),
                            if (!isEditing) ...[
                              const Text('Người tạo', style: AppTextStyles.label),
                              const SizedBox(height: AppDimensions.marginSmall),
                              _buildCreatorDropdown(userProvider.allUsers),
                              const SizedBox(height: AppDimensions.marginMedium),
                            ],
                            TextFormField(
                              controller: _tagsController,
                              style: AppTextStyles.body1,
                              decoration: _buildInputDecoration('Tags (phân cách bằng dấu phẩy)', Icons.tag),
                            ),
                            const SizedBox(height: AppDimensions.marginMedium),
                            // AI Buttons
                            AIButtonsWidget(
                              onUploadDocument: _handleUploadDocument,
                              onAISuggestion: _handleAISuggestion,
                              isLessonMode: true,
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: AppDimensions.marginMedium),
                    // Right: Cards
                    Expanded(
                      flex: 3,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text('Thẻ (${_cards.length})', style: AppTextStyles.label),
                              TextButton.icon(
                                onPressed: _addCard,
                                icon: const Icon(Icons.add, size: AppDimensions.iconSmall + 2),
                                label: const Text('Thêm thẻ'),
                              ),
                            ],
                          ),
                          const SizedBox(height: AppDimensions.marginSmall),
                          Expanded(
                            child: _isLoadingCards
                                ? const Center(child: CircularProgressIndicator())
                                : _cards.isEmpty
                                    ? Center(
                                        child: Column(
                                          mainAxisAlignment: MainAxisAlignment.center,
                                          children: [
                                            const Icon(Icons.style_outlined, size: AppDimensions.iconXLarge, color: AppColors.textSecondary),
                                            const SizedBox(height: AppDimensions.spaceSmall),
                                            const Text('Chưa có thẻ nào', style: AppTextStyles.body2),
                                            TextButton(onPressed: _addCard, child: const Text('Thêm thẻ đầu tiên')),
                                          ],
                                        ),
                                      )
                                    : ListView.builder(
                                        itemCount: _cards.length,
                                        itemBuilder: (context, index) => _buildCardItem(index),
                                      ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const Divider(),
            // Actions
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(onPressed: _isLoading ? null : () => Navigator.pop(context), child: const Text('Hủy')),
                const SizedBox(width: AppDimensions.spaceSmall),
                ElevatedButton(
                  onPressed: _isLoading ? null : _submit,
                  style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, foregroundColor: AppColors.textWhite),
                  child: _isLoading
                      ? const SizedBox(width: AppDimensions.iconMedium, height: AppDimensions.iconMedium, child: CircularProgressIndicator(color: AppColors.textWhite, strokeWidth: 2))
                      : Text(isEditing ? 'Cập nhật' : 'Tạo mới'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCardItem(int index) {
    final card = _cards[index];
    return Card(
      margin: const EdgeInsets.only(bottom: AppDimensions.spaceSmall),
      color: AppColors.inputBackground,
      child: Padding(
        padding: const EdgeInsets.all(AppDimensions.paddingSmall),
        child: Row(
          children: [
            Text('${index + 1}.', style: AppTextStyles.body2.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(width: AppDimensions.spaceSmall),
            Expanded(
              child: TextFormField(
                initialValue: card.front,
                style: AppTextStyles.body2,
                decoration: const InputDecoration(hintText: 'Mặt trước', isDense: true, border: InputBorder.none),
                onChanged: (value) => _updateCard(index, front: value),
              ),
            ),
            const SizedBox(width: AppDimensions.spaceSmall),
            Expanded(
              child: TextFormField(
                initialValue: card.back,
                style: AppTextStyles.body2,
                decoration: const InputDecoration(hintText: 'Mặt sau', isDense: true, border: InputBorder.none),
                onChanged: (value) => _updateCard(index, back: value),
              ),
            ),
            IconButton(
              onPressed: () => _removeCard(index),
              icon: const Icon(Icons.delete_outline, size: AppDimensions.iconSmall + 2),
              color: AppColors.error,
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
            ),
          ],
        ),
      ),
    );
  }

  InputDecoration _buildInputDecoration(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      labelStyle: AppTextStyles.body2.copyWith(color: AppColors.textSecondary),
      prefixIcon: Icon(icon, color: AppColors.textSecondary),
      filled: true,
      fillColor: AppColors.inputBackground,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(AppDimensions.radiusMedium), borderSide: BorderSide.none),
      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(AppDimensions.radiusMedium), borderSide: const BorderSide(color: AppColors.primary)),
    );
  }

  Widget _buildCreatorDropdown(List<UserModel> users) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppDimensions.paddingMedium),
      decoration: BoxDecoration(color: AppColors.inputBackground, borderRadius: BorderRadius.circular(AppDimensions.radiusMedium)),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: _selectedCreatorId,
          hint: const Text('Chọn người tạo'),
          isExpanded: true,
          dropdownColor: AppColors.cardBackground,
          style: AppTextStyles.body1,
          items: users.map((user) {
            return DropdownMenuItem<String>(
              value: user.uid,
              child: Text('${user.displayName} (${user.email})', style: AppTextStyles.body2, overflow: TextOverflow.ellipsis),
            );
          }).toList(),
          onChanged: (value) => setState(() => _selectedCreatorId = value),
        ),
      ),
    );
  }
}
