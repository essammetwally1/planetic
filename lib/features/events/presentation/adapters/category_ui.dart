// lib/features/events/presentation/adapters/category_ui.dart
import 'package:flutter/material.dart';
import 'package:planetic/shared/models/category_model.dart';

class CategoryUI {
  static IconData iconFor(CategoryModel c) {
    switch (c.id) {
      case '1':
        return Icons.sports_soccer_outlined;
      case '2':
        return Icons.celebration_outlined;
      case '3':
        return Icons.menu_book_outlined;
      case '4':
        return Icons.restaurant_menu_outlined;
      case '5':
        return Icons.palette_outlined;
      case '6':
        return Icons.sports_esports_outlined;
      case '7':
        return Icons.beach_access_outlined;
      case '8':
        return Icons.groups_outlined;
      case '9':
        return Icons.handyman_outlined;
      default:
        return Icons.category_outlined;
    }
  }

  static String imageNameFor(CategoryModel c) {
    switch (c.id) {
      case '1':
        return 'sport';
      case '2':
        return 'birthday';
      case '3':
        return 'bookclub';
      case '4':
        return 'eating';
      case '5':
        return 'exhibition';
      case '6':
        return 'gaming';
      case '7':
        return 'holiday';
      case '8':
        return 'meeting';
      case '9':
        return 'workshop';
      default:
        return 'default';
    }
  }
}
