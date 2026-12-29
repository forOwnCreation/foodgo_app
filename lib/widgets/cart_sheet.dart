import 'dart:math' as math;

import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

import '../constants/app_colors.dart';
import '../screens/payment_screen.dart';
import '../state/cart_controller.dart';

class CartSheet extends StatelessWidget {
  const CartSheet({super.key});

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (context) => const CartSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cart = FoodgoCartScope.of(context);
    final height = math.min(MediaQuery.sizeOf(context).height * 0.84, 700.0);

    return SizedBox(
      height: height,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 42,
                height: 4,
                decoration: BoxDecoration(
                  color: const Color(0xFFD8D8D8),
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Your Cart',
                    style: GoogleFonts.poppins(
                      color: AppColors.primaryText,
                      fontSize: 21,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: 'Close cart',
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close_rounded),
                ),
              ],
            ),
            const Divider(height: 1),
            const SizedBox(height: 8),
            Expanded(
              child: cart.items.isEmpty
                  ? _EmptyCart(onExplore: () => Navigator.of(context).pop())
                  : ListView.separated(
                      padding: const EdgeInsets.only(top: 8, bottom: 12),
                      itemCount: cart.items.length,
                      separatorBuilder: (context, index) =>
                          const SizedBox(height: 10),
                      itemBuilder: (context, index) => _CartItemCard(
                        order: cart.items[index],
                        onRemove: () => cart.removeOrderAt(index),
                        onQuantityChanged: (quantity) {
                          cart.updateQuantity(index, quantity);
                        },
                        onQuantityLimitReached: (message) {
                          ScaffoldMessenger.maybeOf(context)
                            ?..hideCurrentSnackBar()
                            ..showSnackBar(SnackBar(content: Text(message)));
                        },
                      ),
                    ),
            ),
            if (cart.items.isNotEmpty) ...[
              const Divider(height: 16),
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Subtotal',
                      style: TextStyle(
                        color: AppColors.primaryText,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  Text(
                    _formatPrice(cart.totalPrice),
                    style: const TextStyle(
                      color: AppColors.primaryText,
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: 52,
                child: FilledButton(
                  onPressed: () => Navigator.of(context).push<void>(
                    MaterialPageRoute<void>(
                      builder: (context) => const PaymentScreen(),
                    ),
                  ),
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.darkButton,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: const Text(
                    'Proceed to Payment',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _CartItemCard extends StatelessWidget {
  const _CartItemCard({
    required this.order,
    required this.onRemove,
    required this.onQuantityChanged,
    required this.onQuantityLimitReached,
  });

  final CartLineItem order;
  final VoidCallback onRemove;
  final ValueChanged<int> onQuantityChanged;
  final ValueChanged<String> onQuantityLimitReached;

  @override
  Widget build(BuildContext context) {
    final extras = order.addons.map((addon) => addon.name).join(', ');

    return Card(
      margin: EdgeInsets.zero,
      elevation: 2,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: Color(0xFFF0EEEE)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(13),
                  child: ColoredBox(
                    color: AppColors.searchBackground,
                    child: Image.asset(
                      order.item.imagePath,
                      width: 64,
                      height: 64,
                      fit: BoxFit.contain,
                      errorBuilder: (context, error, stackTrace) =>
                          const SizedBox(
                            width: 64,
                            height: 64,
                            child: Icon(
                              Icons.lunch_dining_rounded,
                              color: AppColors.secondaryText,
                            ),
                          ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        order.item.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AppColors.primaryText,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        order.item.subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AppColors.secondaryText,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Remove ${order.item.subtitle}',
                  onPressed: onRemove,
                  icon: const Icon(
                    Icons.delete_outline_rounded,
                    color: AppColors.secondaryText,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              '${order.spiceLabel} spice${extras.isEmpty ? '' : ' · $extras'}',
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: AppColors.secondaryText,
                fontSize: 12,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                _QuantityButton(
                  label: 'Decrease ${order.item.subtitle}',
                  icon: Icons.remove_rounded,
                  onPressed: () {
                    if (order.quantity <= 1) {
                      onQuantityLimitReached('Minimum order quantity is 1');
                    } else {
                      onQuantityChanged(order.quantity - 1);
                    }
                  },
                ),
                SizedBox(
                  width: 34,
                  child: Semantics(
                    label: 'Quantity',
                    value: '${order.quantity}',
                    child: Text(
                      '${order.quantity}',
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                ),
                _QuantityButton(
                  label: 'Increase ${order.item.subtitle}',
                  icon: Icons.add_rounded,
                  emphasized: true,
                  onPressed: () {
                    if (order.quantity >= 10) {
                      onQuantityLimitReached(
                        'Maximum 10 portions allowed per order',
                      );
                    } else {
                      onQuantityChanged(order.quantity + 1);
                    }
                  },
                ),
                const Spacer(),
                Text(
                  'Subtotal  ${_formatPrice(order.totalPrice)}',
                  style: const TextStyle(
                    color: AppColors.primaryText,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _QuantityButton extends StatelessWidget {
  const _QuantityButton({
    required this.label,
    required this.icon,
    required this.onPressed,
    this.emphasized = false,
  });

  final String label;
  final IconData icon;
  final VoidCallback onPressed;
  final bool emphasized;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: label,
      onPressed: onPressed,
      style: IconButton.styleFrom(
        minimumSize: const Size(32, 32),
        maximumSize: const Size(32, 32),
        padding: EdgeInsets.zero,
        backgroundColor: emphasized
            ? AppColors.vibrantRed
            : AppColors.inactiveChip,
        foregroundColor: emphasized ? Colors.white : AppColors.primaryText,
      ),
      icon: Icon(icon, size: 17),
    );
  }
}

class _EmptyCart extends StatelessWidget {
  const _EmptyCart({required this.onExplore});

  final VoidCallback onExplore;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 88,
                height: 88,
                decoration: const BoxDecoration(
                  color: AppColors.inactiveChip,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.shopping_bag_outlined,
                  size: 44,
                  color: AppColors.vibrantRed,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Your Cart is Empty',
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(
                  color: AppColors.primaryText,
                  fontSize: 19,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Add something delicious and it will be waiting here.',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.secondaryText, height: 1.4),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: FilledButton(
                  onPressed: onExplore,
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.vibrantRed,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                  child: const Text('Explore Menu'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

String _formatPrice(double value) => '\$${value.toStringAsFixed(2)}';
