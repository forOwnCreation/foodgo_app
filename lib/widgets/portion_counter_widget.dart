import 'package:material_ui/material_ui.dart';

import '../constants/app_colors.dart';

class PortionCounterWidget extends StatelessWidget {
  const PortionCounterWidget({
    super.key,
    required this.value,
    required this.onChanged,
    required this.onLimitReached,
  });

  static const minimumQuantity = 1;
  static const maximumQuantity = 10;

  final int value;
  final ValueChanged<int> onChanged;
  final ValueChanged<String> onLimitReached;

  void _decrement() {
    if (value <= minimumQuantity) {
      onLimitReached('Minimum order quantity is 1');
      return;
    }
    onChanged(value - 1);
  }

  void _increment() {
    if (value >= maximumQuantity) {
      onLimitReached('Maximum 10 portions allowed per order');
      return;
    }
    onChanged(value + 1);
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Expanded(
          child: Text(
            'Portion',
            style: TextStyle(
              color: AppColors.primaryText,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        IconButton(
          tooltip: 'Decrease quantity',
          onPressed: _decrement,
          style: IconButton.styleFrom(
            foregroundColor: AppColors.primaryText,
            backgroundColor: AppColors.inactiveChip,
            minimumSize: const Size(40, 40),
          ),
          icon: const Icon(Icons.remove_rounded),
        ),
        SizedBox(
          width: 42,
          child: Semantics(
            label: 'Quantity',
            value: '$value',
            child: Text(
              '$value',
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.primaryText,
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
        IconButton(
          tooltip: 'Increase quantity',
          onPressed: _increment,
          style: IconButton.styleFrom(
            foregroundColor: Colors.white,
            backgroundColor: AppColors.vibrantRed,
            minimumSize: const Size(40, 40),
          ),
          icon: const Icon(Icons.add_rounded),
        ),
      ],
    );
  }
}
