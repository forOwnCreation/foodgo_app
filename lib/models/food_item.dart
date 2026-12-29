import 'package:flutter/foundation.dart';

@immutable
class FoodItem {
  const FoodItem({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.rating,
    required this.category,
    required this.imagePath,
    required this.price,
    required this.prepTime,
    required this.description,
  });

  final String id;
  final String title;
  final String subtitle;
  final double rating;
  final String category;
  final String imagePath;
  final double price;
  final int prepTime;
  final String description;
}
