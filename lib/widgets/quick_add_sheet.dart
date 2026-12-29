import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

import '../constants/app_colors.dart';
import '../data/food_menu.dart';
import '../models/food_item.dart';
import '../state/cart_controller.dart';
import 'portion_counter_widget.dart';
import 'spicy_slider_widget.dart';

class QuickAddSheet extends StatefulWidget {
  const QuickAddSheet({super.key});

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (context) => const QuickAddSheet(),
    );
  }

  @override
  State<QuickAddSheet> createState() => _QuickAddSheetState();
}

class _QuickAddSheetState extends State<QuickAddSheet> {
  FoodItem _selectedItem = FoodMenu.items.first;
  int _quantity = 1;
  double _spiceLevel = 0.25;
  String? _quantityError;

  void _addToCart() {
    if (_quantity < PortionCounterWidget.minimumQuantity) {
      setState(() => _quantityError = 'Minimum order quantity is 1');
      return;
    }
    if (_quantity > PortionCounterWidget.maximumQuantity) {
      setState(() => _quantityError = 'Maximum 10 portions allowed per order');
      return;
    }
    FoodgoCartScope.of(context).addOrder(
      item: _selectedItem,
      quantity: _quantity,
      spiceLevel: _spiceLevel,
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        22,
        22,
        22,
        MediaQuery.viewInsetsOf(context).bottom + 20,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'Quick add',
            style: GoogleFonts.poppins(
              color: AppColors.primaryText,
              fontSize: 20,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: FoodMenu.items
                .map((item) {
                  return ChoiceChip(
                    label: Text(item.subtitle),
                    selected: item.id == _selectedItem.id,
                    selectedColor: AppColors.vibrantRed.withAlpha(35),
                    onSelected: (selected) {
                      if (selected) {
                        setState(() => _selectedItem = item);
                      }
                    },
                  );
                })
                .toList(growable: false),
          ),
          const SizedBox(height: 18),
          PortionCounterWidget(
            value: _quantity,
            onChanged: (quantity) {
              setState(() {
                _quantity = quantity;
                _quantityError = null;
              });
            },
            onLimitReached: (message) {
              setState(() => _quantityError = message);
            },
          ),
          if (_quantityError case final error?) ...[
            const SizedBox(height: 6),
            Text(
              error,
              style: const TextStyle(color: AppColors.vibrantRed, fontSize: 12),
            ),
          ],
          const SizedBox(height: 18),
          SpicySliderWidget(
            value: _spiceLevel,
            onChanged: (value) => setState(() => _spiceLevel = value),
          ),
          const SizedBox(height: 18),
          SizedBox(
            height: 52,
            child: FilledButton(
              onPressed: _addToCart,
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.darkButton,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
              ),
              child: Text(
                'ADD TO CART · \$${(_selectedItem.price * _quantity).toStringAsFixed(2)}',
              ),
            ),
          ),
        ],
      ),
    );
  }
}
