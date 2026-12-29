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
        _SpringCounterButton(
          label: 'Decrease quantity',
          icon: Icons.remove_rounded,
          backgroundColor: AppColors.inactiveChip,
          foregroundColor: AppColors.primaryText,
          onPressed: _decrement,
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
        _SpringCounterButton(
          label: 'Increase quantity',
          icon: Icons.add_rounded,
          backgroundColor: AppColors.vibrantRed,
          foregroundColor: Colors.white,
          onPressed: _increment,
        ),
      ],
    );
  }
}

class _SpringCounterButton extends StatefulWidget {
  const _SpringCounterButton({
    required this.label,
    required this.icon,
    required this.backgroundColor,
    required this.foregroundColor,
    required this.onPressed,
  });

  final String label;
  final IconData icon;
  final Color backgroundColor;
  final Color foregroundColor;
  final VoidCallback onPressed;

  @override
  State<_SpringCounterButton> createState() => _SpringCounterButtonState();
}

class _SpringCounterButtonState extends State<_SpringCounterButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.of(context).disableAnimations;
    return Semantics(
      button: true,
      label: widget.label,
      child: Tooltip(
        message: widget.label,
        child: AnimatedScale(
          scale: _pressed ? 0.84 : 1,
          duration: reduceMotion
              ? Duration.zero
              : const Duration(milliseconds: 220),
          curve: Curves.easeOutBack,
          child: Material(
            color: widget.backgroundColor,
            shape: const CircleBorder(),
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: widget.onPressed,
              onHighlightChanged: (pressed) {
                if (_pressed != pressed) {
                  setState(() => _pressed = pressed);
                }
              },
              child: SizedBox(
                width: 40,
                height: 40,
                child: Icon(widget.icon, color: widget.foregroundColor),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
