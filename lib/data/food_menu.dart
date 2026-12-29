import '../models/food_item.dart';

class FoodMenu {
  const FoodMenu._();

  static const items = <FoodItem>[
    FoodItem(
      id: 'burger1',
      title: 'Cheeseburger',
      subtitle: "Wendy's Burger",
      rating: 4.9,
      category: 'Classic',
      imagePath: 'assets/images/burger1.png',
      price: 8.99,
      prepTime: 15,
      description: 'A grilled classic patty with melted cheese, crisp lettuce, and house sauce on a toasted bun.',
    ),
    FoodItem(
      id: 'burger2',
      title: 'Hamburger',
      subtitle: 'Veggie Burger',
      rating: 4.8,
      category: 'Vegetarian',
      imagePath: 'assets/images/burger2.png',
      price: 7.99,
      prepTime: 12,
      description: 'A savory grilled veggie patty layered with fresh tomato, lettuce, and creamy sauce.',
    ),
    FoodItem(
      id: 'burger3',
      title: 'Hamburger',
      subtitle: 'Chicken Burger',
      rating: 4.6,
      category: 'Chicken',
      imagePath: 'assets/images/burger3.png',
      price: 8.49,
      prepTime: 16,
      description: 'A tender grilled chicken patty with crisp lettuce, tomato, and a light herbed sauce.',
    ),
    FoodItem(
      id: 'burger4',
      title: 'Hamburger',
      subtitle: 'Fried Chicken Burger',
      rating: 4.5,
      category: 'Chicken',
      imagePath: 'assets/images/burger4.png',
      price: 9.49,
      prepTime: 18,
      description: 'A golden-crisp chicken patty topped with fresh lettuce and tangy sauce in a toasted bun.',
    ),
  ];
}
