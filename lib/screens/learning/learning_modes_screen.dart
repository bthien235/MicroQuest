import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:microquest/models/lesson_model.dart';
import 'package:microquest/models/card_model.dart';
import 'package:microquest/providers/lesson_provider.dart';
import 'package:microquest/core/constants/app_dimensions.dart';
import 'package:microquest/widgets/common/app_scaffold.dart';
import 'package:microquest/widgets/common/loading_indicator.dart';
import 'package:microquest/widgets/learning/flashcard_preview_section.dart';
import 'package:microquest/widgets/learning/lesson_info_card.dart';
import 'package:microquest/widgets/learning/learning_modes_list.dart';
import 'package:microquest/widgets/learning/learning_screen_menu.dart';

class LearningModesScreen extends StatefulWidget {
  final LessonModel lesson;
  final bool fromClass;
  final String? classId;

  const LearningModesScreen({
    super.key,
    required this.lesson,
    this.fromClass = false,
    this.classId,
  });

  @override
  State<LearningModesScreen> createState() => _LearningModesScreenState();
}

class _LearningModesScreenState extends State<LearningModesScreen> {
  late PageController _pageController;
  int _currentPage = 0;
  bool _isFront = true;
  late Future<List<CardModel>> _cardsFuture;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: 0);
    _loadInitialData();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _loadInitialData() {
    final lessonProvider = Provider.of<LessonProvider>(context, listen: false);
    _cardsFuture = lessonProvider.getCards(widget.lesson.id);
  }

  void _handleLessonUpdated() {
    setState(() {
      _loadInitialData();
    });
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      title: 'Chế độ học',
      showBackButton: true,
      actions: [
        LearningScreenMenu(
          lesson: widget.lesson,
          fromClass: widget.fromClass,
          onLessonUpdated: _handleLessonUpdated,
        ),
      ],
      body: FutureBuilder<List<CardModel>>(
        future: _cardsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const LoadingIndicator();
          }

          final cards = snapshot.data ?? [];

          return SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                FlashcardPreviewSection(
                  cards: cards,
                  pageController: _pageController,
                  currentPage: _currentPage,
                  isFront: _isFront,
                  onPageChanged: (page) {
                    setState(() {
                      _currentPage = page;
                      _isFront = true;
                    });
                  },
                  onCardFlipped: () {
                    setState(() {
                      _isFront = !_isFront;
                    });
                  },
                ),
                const SizedBox(height: AppDimensions.paddingSmall),
                LessonInfoCard(lesson: widget.lesson),
                const SizedBox(height: AppDimensions.spaceXLarge),
                LearningModesList(
                  lesson: widget.lesson,
                  cards: cards,
                  classId: widget.classId,
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
