import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_dimensions.dart';
import '../../core/constants/app_text_styles.dart';

/// Dialog cấu hình bài kiểm tra
class TestConfigDialog extends StatefulWidget {
  final int maxQuestions;
  final Function(int questionCount, int timePerQuestion, bool isMultiplayer)
      onStart;

  const TestConfigDialog({
    super.key,
    required this.maxQuestions,
    required this.onStart,
  });

  @override
  State<TestConfigDialog> createState() => _TestConfigDialogState();
}

class _TestConfigDialogState extends State<TestConfigDialog> {
  late int _questionCount;
  int _timePerQuestion = 30;

  late TextEditingController _questionController;
  late TextEditingController _timeController;

  @override
  void initState() {
    super.initState();
    _questionCount = widget.maxQuestions > 10 ? 10 : widget.maxQuestions;
    _questionController = TextEditingController(text: '$_questionCount');
    _timeController = TextEditingController(text: '$_timePerQuestion');
  }

  @override
  void dispose() {
    _questionController.dispose();
    _timeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: AppColors.cardBackground,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppDimensions.radiusLarge),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppDimensions.paddingLarge),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Cấu hình kiểm tra', style: AppTextStyles.heading2),
            const SizedBox(height: AppDimensions.spaceLarge),
            _buildQuestionCountSection(),
            const SizedBox(height: AppDimensions.spaceDefault),
            _buildTimeSection(),
            const SizedBox(height: AppDimensions.spaceLarge),
            _buildButtons(),
          ],
        ),
      ),
    );
  }

  Widget _buildQuestionCountSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Text('Số câu hỏi: ', style: AppTextStyles.body1),
            SizedBox(
              width: 60,
              child: TextField(
                controller: _questionController,
                keyboardType: TextInputType.number,
                textAlign: TextAlign.center,
                style: AppTextStyles.body1.copyWith(
                  fontWeight: FontWeight.bold,
                  color: AppColors.primary,
                ),
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: InputDecoration(
                  isDense: true,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: AppDimensions.paddingSmall,
                    vertical: AppDimensions.paddingSmall,
                  ),
                  filled: true,
                  fillColor: AppColors.inputBackground,
                  border: OutlineInputBorder(
                    borderRadius:
                        BorderRadius.circular(AppDimensions.radiusSmall),
                    borderSide: BorderSide.none,
                  ),
                ),
                onChanged: (value) {
                  final parsed = int.tryParse(value);
                  if (parsed != null && parsed >= 1 && parsed <= widget.maxQuestions) {
                    setState(() => _questionCount = parsed);
                  }
                },
              ),
            ),
            Text(' / ${widget.maxQuestions}', style: AppTextStyles.body2),
          ],
        ),
        const SizedBox(height: AppDimensions.spaceSmall),
        SliderTheme(
          data: SliderTheme.of(context).copyWith(
            activeTrackColor: AppColors.primary,
            inactiveTrackColor: AppColors.borderLight,
            thumbColor: AppColors.primary,
          ),
          child: Slider(
            value: _questionCount.toDouble().clamp(1, widget.maxQuestions.toDouble()),
            min: 1,
            max: widget.maxQuestions.toDouble(),
            divisions: widget.maxQuestions > 1 ? widget.maxQuestions - 1 : 1,
            onChanged: (value) {
              setState(() {
                _questionCount = value.toInt();
                _questionController.text = '$_questionCount';
              });
            },
          ),
        ),
      ],
    );
  }


  Widget _buildTimeSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Text('Thời gian mỗi câu: ', style: AppTextStyles.body1),
            SizedBox(
              width: 60,
              child: TextField(
                controller: _timeController,
                keyboardType: TextInputType.number,
                textAlign: TextAlign.center,
                style: AppTextStyles.body1.copyWith(
                  fontWeight: FontWeight.bold,
                  color: AppColors.primary,
                ),
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: InputDecoration(
                  isDense: true,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: AppDimensions.paddingSmall,
                    vertical: AppDimensions.paddingSmall,
                  ),
                  filled: true,
                  fillColor: AppColors.inputBackground,
                  border: OutlineInputBorder(
                    borderRadius:
                        BorderRadius.circular(AppDimensions.radiusSmall),
                    borderSide: BorderSide.none,
                  ),
                ),
                onChanged: (value) {
                  final parsed = int.tryParse(value);
                  if (parsed != null && parsed >= 5 && parsed <= 300) {
                    setState(() => _timePerQuestion = parsed);
                  }
                },
              ),
            ),
            const Text(' giây', style: AppTextStyles.body2),
          ],
        ),
        const SizedBox(height: AppDimensions.spaceSmall),
        SliderTheme(
          data: SliderTheme.of(context).copyWith(
            activeTrackColor: AppColors.primary,
            inactiveTrackColor: AppColors.borderLight,
            thumbColor: AppColors.primary,
          ),
          child: Slider(
            value: _timePerQuestion.toDouble().clamp(5, 300),
            min: 5,
            max: 300,
            divisions: 59,
            onChanged: (value) {
              setState(() {
                _timePerQuestion = value.toInt();
                _timeController.text = '$_timePerQuestion';
              });
            },
          ),
        ),
        const Text('Từ 5 đến 300 giây', style: AppTextStyles.caption),
      ],
    );
  }

  Widget _buildButtons() {
    return Row(
      children: [
        Expanded(
          child: TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(
              'Hủy',
              style: AppTextStyles.button.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ),
        ),
        const SizedBox(width: AppDimensions.spaceDefault),
        Expanded(
          child: ElevatedButton(
            onPressed: () {
              // Validate before submit
              final qCount = _questionCount.clamp(1, widget.maxQuestions);
              final time = _timePerQuestion.clamp(5, 300);
              Navigator.of(context).pop();
              widget.onStart(qCount, time, false);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              padding: const EdgeInsets.symmetric(
                vertical: AppDimensions.paddingMedium,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
              ),
            ),
            child: const Text(
              'Bắt đầu',
              style: AppTextStyles.button,
            ),
          ),
        ),
      ],
    );
  }
}
