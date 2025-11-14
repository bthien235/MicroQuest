import 'package:flutter/material.dart';

class QuestScreen extends StatefulWidget {
  const QuestScreen({super.key});

  @override
  State<QuestScreen> createState() => _QuestScreenState();
}

class _QuestScreenState extends State<QuestScreen> {
  String selectedTab = 'Tuần này';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A1628),
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.arrow_back, color: Colors.white),
                  ),
                  const Icon(Icons.check_circle, color: Colors.white, size: 28),
                  const SizedBox(width: 12),
                  const Text(
                    'Nhiệm vụ',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    selectedTab,
                    style: TextStyle(
                      color: Colors.grey.shade400,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),

            // Content
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Today Section
                    _buildSectionTitle('Hôm nay'),
                    _buildQuestCard(
                      icon: Icons.play_arrow,
                      title: 'Hoàn thành 1 bài học',
                      subtitle: '+20 XP • Tiến độ 0/1',
                      progress: 0.0,
                      progressText: '0/1',
                      buttonText: 'Bắt đầu',
                      buttonColor: Colors.green,
                      onPressed: () {},
                    ),
                    _buildQuestCard(
                      icon: Icons.timer,
                      title: 'Học 10 phút',
                      subtitle: '+15 XP • Tiến độ 6/10',
                      progress: 0.6,
                      progressText: '6/10',
                      buttonText: null,
                      buttonColor: null,
                      onPressed: null,
                    ),
                    _buildQuestCard(
                      icon: Icons.local_fire_department,
                      title: 'Giữ chuỗi ngày',
                      subtitle: '+10 XP • Hôm nay chưa điểm danh',
                      progress: null,
                      progressText: null,
                      buttonText: 'Điểm danh',
                      buttonColor: Colors.green,
                      onPressed: () {},
                    ),
                    const SizedBox(height: 16),

                    // This Week Section
                    _buildSectionTitle('Tuần này'),
                    _buildQuestCard(
                      icon: Icons.track_changes,
                      title: 'Đạt mục tiêu XP tuần',
                      subtitle: '+50 XP • 180/300 XP',
                      progress: 0.6,
                      progressText: '180/300',
                      buttonText: null,
                      buttonColor: null,
                      onPressed: null,
                    ),
                    _buildQuestCard(
                      icon: Icons.book,
                      title: 'Hoàn thành 3 bài học',
                      subtitle: '+70 XP • 2/3',
                      progress: 0.66,
                      progressText: '2/3',
                      buttonText: null,
                      buttonColor: null,
                      onPressed: null,
                    ),
                    _buildQuestCard(
                      icon: Icons.emoji_events,
                      title: 'Vào Top 3 bảng xếp hạng',
                      subtitle: '+100 XP • Hạng hiện tại: 3',
                      progress: null,
                      progressText: null,
                      buttonText: 'Xem BXH',
                      buttonColor: Colors.green,
                      onPressed: () {},
                    ),
                    const SizedBox(height: 16),

                    // Special Quests Section
                    _buildSectionTitle('Nhiệm vụ đặc biệt'),
                    _buildSpecialQuestCard(
                      icon: Icons.card_giftcard,
                      title: 'Mở khóa huy hiệu "Tân thủ"',
                      subtitle: '+30 XP • Hoàn thành bài đầu tiên',
                      status: 'Chưa nhận',
                    ),
                    const SizedBox(height: 16),

                    // Tips
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.black.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: Colors.grey.shade800,
                            width: 1,
                          ),
                        ),
                        child: Text(
                          'Mẹo: Hoàn thành nhiệm vụ mỗi ngày để giữ chuỗi và nhận thêm XP.',
                          style: TextStyle(
                            color: Colors.grey.shade400,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
      child: Text(
        title,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 18,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildQuestCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required double? progress,
    required String? progressText,
    required String? buttonText,
    required Color? buttonColor,
    required VoidCallback? onPressed,
  }) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.3),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Colors.grey.shade800,
          width: 1,
        ),
      ),
      child: Row(
        children: [
          // Icon
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: const Color(0xFF1E2749),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              icon,
              color: Colors.white,
              size: 24,
            ),
          ),
          const SizedBox(width: 16),
          // Content
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: TextStyle(
                    color: Colors.grey.shade500,
                    fontSize: 12,
                  ),
                ),
                if (progress != null) ...[
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: progress,
                      minHeight: 6,
                      backgroundColor: const Color(0xFF2D3748),
                      valueColor: const AlwaysStoppedAnimation<Color>(Colors.green),
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 12),
          // Progress or Button
          if (buttonText != null)
            ElevatedButton(
              onPressed: onPressed,
              style: ElevatedButton.styleFrom(
                backgroundColor: buttonColor,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                minimumSize: Size.zero,
              ),
              child: Text(
                buttonText,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            )
          else if (progressText != null)
            Text(
              progressText,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildSpecialQuestCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required String status,
  }) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Colors.purple.withOpacity(0.2),
            Colors.blue.withOpacity(0.1),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Colors.purple.withOpacity(0.5),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          // Icon
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: Colors.purple.withOpacity(0.3),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              icon,
              color: Colors.purple.shade200,
              size: 24,
            ),
          ),
          const SizedBox(width: 16),
          // Content
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: TextStyle(
                    color: Colors.grey.shade400,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          // Status
          Text(
            status,
            style: TextStyle(
              color: Colors.grey.shade400,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
