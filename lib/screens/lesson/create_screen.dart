import 'package:flutter/material.dart';

class CreateScreen extends StatelessWidget {
  const CreateScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tạo bài học mới'),
        backgroundColor: const Color(0xFF1A1A1A),
      ),
      body: const Center(
        child: Text(
          'Đây là nơi bạn sẽ tạo bài học và thẻ học mới.',
          textAlign: TextAlign.center,
          style: TextStyle(color: Colors.white, fontSize: 16),
        ),
      ),
      backgroundColor: const Color(0xFF121212),
    );
  }
}
