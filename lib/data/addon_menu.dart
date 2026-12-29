import '../models/addon_item.dart';

class AddonMenu {
  const AddonMenu._();

  static const toppings = <AddonItem>[
    AddonItem(
      name: 'Tomato',
      imagePath: 'assets/images/addons/tomato.png',
      price: 0.75,
    ),
    AddonItem(
      name: 'Onions',
      imagePath: 'assets/images/addons/onions.png',
      price: 0.5,
    ),
    AddonItem(
      name: 'Pickles',
      imagePath: 'assets/images/addons/pickles.png',
      price: 0.6,
    ),
    AddonItem(
      name: 'Cheese',
      imagePath: 'assets/images/addons/cheese.png',
      price: 0.9,
    ),
    AddonItem(
      name: 'Mushroom',
      imagePath: 'assets/images/addons/mushroom.png',
      price: 1.25,
    ),
  ];

  static const sides = <AddonItem>[
    AddonItem(
      name: 'Fries',
      imagePath: 'assets/images/addons/fries.png',
      price: 2.49,
    ),
    AddonItem(
      name: 'Coleslaw',
      imagePath: 'assets/images/addons/coleslaw.png',
      price: 2.29,
    ),
    AddonItem(
      name: 'Salad',
      imagePath: 'assets/images/addons/salad.png',
      price: 2.79,
    ),
    AddonItem(
      name: 'Onion Rings',
      imagePath: 'assets/images/addons/onion_rings.png',
      price: 3.29,
    ),
  ];
}
