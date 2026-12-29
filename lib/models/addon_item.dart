import 'package:flutter/foundation.dart';

@immutable
class AddonItem {
  const AddonItem({
    required this.name,
    required this.imagePath,
    required this.price,
    this.isSelected = false,
  });

  final String name;
  final String imagePath;
  final double price;
  final bool isSelected;

  AddonItem copyWith({bool? isSelected}) {
    return AddonItem(
      name: name,
      imagePath: imagePath,
      price: price,
      isSelected: isSelected ?? this.isSelected,
    );
  }
}
