import 'package:flutter/material.dart';

class CreateStudySetScreen extends StatefulWidget {
  const CreateStudySetScreen({Key? key}) : super(key: key);

  @override
  State<CreateStudySetScreen> createState() => _CreateStudySetScreenState();
}

class _CreateStudySetScreenState extends State<CreateStudySetScreen> {
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  
  List<FlashCardItem> flashCards = [
    FlashCardItem(
      id: 1,
      frontController: TextEditingController(text: 'Airport'),
      backController: TextEditingController(text: 'Sân bay'),
    ),
    FlashCardItem(
      id: 2,
      frontController: TextEditingController(text: 'Passport'),
      backController: TextEditingController(text: 'Hộ chiếu'),
    ),
    FlashCardItem(
      id: 3,
      frontController: TextEditingController(text: 'Itinerary'),
      backController: TextEditingController(text: 'Lịch trình'),
    ),
  ];

  @override
  void initState() {
    super.initState();
    _titleController.text = '1000 Từ vựng cơ bản';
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
    return Scaffold(
      backgroundColor: const Color(0xFF0A1628),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0A1628),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Quản lý bộ thẻ',
          style: TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: OutlinedButton(
              onPressed: () {
                _saveStudySet();
              },
              style: OutlinedButton.styleFrom(
                side: const BorderSide(
                  color: Colors.white,
                  width: 1.5,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              ),
              child: const Text(
                'Lưu',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // Study Set Title Input
          Container(
            margin: const EdgeInsets.all(16),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: const Color(0xFF1A1F3A),
              borderRadius: BorderRadius.circular(12),
            ),
            child: TextField(
              controller: _titleController,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
              decoration: InputDecoration(
                hintText: 'Nhập tiêu đề bộ thẻ',
                hintStyle: TextStyle(
                  color: Colors.white.withOpacity(0.4),
                  fontWeight: FontWeight.normal,
                ),
                border: InputBorder.none,
                contentPadding: EdgeInsets.zero,
              ),
            ),
          ),

          // Flashcards List
          Expanded(
            child: ReorderableListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16),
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
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Text(
              'Đã đến cuối danh sách • Thêm thẻ mới bằng nút tròn bên dưới',
              style: TextStyle(
                color: Colors.white.withOpacity(0.5),
                fontSize: 13,
              ),
              textAlign: TextAlign.center,
            ),
          ),

          const SizedBox(height: 70),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _addNewCard,
        backgroundColor: Colors.blue,
        child: const Icon(Icons.add, color: Colors.white, size: 32),
      ),
    );
  }

  Widget _buildFlashCardEditor(FlashCardItem card, int index) {
    return Container(
      key: ValueKey(card.id),
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1F3A),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Card number and drag handle
            Column(
              children: [
                Icon(
                  Icons.drag_indicator,
                  color: Colors.white.withOpacity(0.4),
                  size: 24,
                ),
                const SizedBox(height: 4),
                Text(
                  '${index + 1}',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.5),
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(width: 12),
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
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.5),
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 8),
                        TextField(
                          controller: card.frontController,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                          decoration: InputDecoration(
                            hintText: 'Nhập từ',
                            hintStyle: TextStyle(
                              color: Colors.white.withOpacity(0.3),
                              fontWeight: FontWeight.normal,
                            ),
                            border: InputBorder.none,
                            contentPadding: EdgeInsets.zero,
                            isDense: true,
                          ),
                          maxLines: null,
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            _buildIconButton(
                              Icons.volume_up,
                              () {
                                // Play audio for front
                              },
                            ),
                            const SizedBox(width: 8),
                            _buildIconButton(
                              Icons.image_outlined,
                              () {
                                // Add image for front
                              },
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 16),
                  // Back side
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Mặt sau',
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.5),
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 8),
                        TextField(
                          controller: card.backController,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                          decoration: InputDecoration(
                            hintText: 'Nhập nghĩa',
                            hintStyle: TextStyle(
                              color: Colors.white.withOpacity(0.3),
                              fontWeight: FontWeight.normal,
                            ),
                            border: InputBorder.none,
                            contentPadding: EdgeInsets.zero,
                            isDense: true,
                          ),
                          maxLines: null,
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            _buildIconButton(
                              Icons.volume_up,
                              () {
                                // Play audio for back
                              },
                            ),
                            const SizedBox(width: 8),
                            _buildIconButton(
                              Icons.image_outlined,
                              () {
                                // Add image for back
                              },
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            // Delete button
            IconButton(
              onPressed: () {
                setState(() {
                  flashCards.removeAt(index);
                });
              },
              icon: Icon(
                Icons.delete_outline,
                color: Colors.red.shade300,
                size: 20,
              ),
              padding: const EdgeInsets.all(8),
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
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: const Color(0xFF0A0E27),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(
          icon,
          color: Colors.white.withOpacity(0.7),
          size: 18,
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

  void _saveStudySet() {
    // Save logic here
    // Show success message
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Đã lưu bộ thẻ thành công!'),
        backgroundColor: Colors.green,
      ),
    );
  }
}

class FlashCardItem {
  final int id;
  final TextEditingController frontController;
  final TextEditingController backController;

  FlashCardItem({
    required this.id,
    required this.frontController,
    required this.backController,
  });
}
