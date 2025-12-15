import 'dart:typed_data';
import 'package:flutter/material.dart';

/// Model class for flashcard item in create/edit studyset screen
/// Holds the state of a single flashcard during editing
class FlashCardItem {
  final int id;
  final TextEditingController frontController;
  final TextEditingController backController;
  final String? firestoreId;
  String? imageUrl;
  Uint8List? localImageBytes;

  FlashCardItem({
    required this.id,
    required this.frontController,
    required this.backController,
    this.firestoreId,
    this.imageUrl,
    this.localImageBytes,
  });

  /// Check if card has any image (local or remote)
  bool get hasImage => localImageBytes != null || imageUrl != null;

  /// Dispose controllers
  void dispose() {
    frontController.dispose();
    backController.dispose();
  }
}
