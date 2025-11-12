import 'package:flutter/material.dart';
import 'package:microquest/widgets/lesson_card.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Sample data for lessons
    final List<Map<String, dynamic>> lessons = [
      {
        'title': 'Giới thiệu về Flutter',
        'description': 'Các khái niệm cơ bản và cài đặt môi trường.',
        'icon': Icons.school,
        'iconColor': Colors.blue,
        'isCompleted': true,
        'isLocked': false,
      },
      {
        'title': 'Widgets trong Flutter',
        'description': 'Tìm hiểu về StatelessWidget và StatefulWidget.',
        'icon': Icons.widgets,
        'iconColor': Colors.orange,
        'isCompleted': false,
        'isLocked': false,
      },
      {
        'title': 'Bố cục (Layouts)',
        'description': 'Học cách sử dụng Row, Column, và Stack.',
        'icon': Icons.layers,
        'iconColor': Colors.purple,
        'isCompleted': false,
        'isLocked': true,
      },
      {
        'title': 'Quản lý Trạng thái',
        'description': 'Giới thiệu về Provider và BLoC.',
        'icon': Icons.sync_alt,
        'iconColor': Colors.green,
        'isCompleted': false,
        'isLocked': true,
      },
    ];

    return Scaffold(
      backgroundColor: const Color(0xFF121212), // Dark background color
      appBar: AppBar(
        title: const Text('Bài học của bạn'),
        backgroundColor: const Color(0xFF1A1A1A),
        elevation: 0,
      ),
      body: ListView.builder(
        itemCount: lessons.length,
        itemBuilder: (context, index) {
          final lesson = lessons[index];
          return LessonCard(
            title: lesson['title'],
            description: lesson['description'],
            icon: lesson['icon'],
            iconColor: lesson['iconColor'],
            isCompleted: lesson['isCompleted'],
            isLocked: lesson['isLocked'],
            onTap: () {
              // Handle lesson tap
            },
          );
        },
      ),
    );
  }
}
