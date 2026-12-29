import 'dart:math' as math;

import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

import '../constants/app_colors.dart';
import '../state/cart_controller.dart';

class CartSheet extends StatelessWidget {
  const CartSheet({super.key});

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (context) => const CartSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cart = FoodgoCartScope.of(context);
    final height = math.min(MediaQuery.sizeOf(context).height * 0.72, 590.0);

    return SizedBox(
      height: height,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 14),
        child: cart.items.isEmpty
            ? _EmptyCart(onClose: () => Navigator.of(context).pop())
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Your cart',
                    style: GoogleFonts.poppins(
                      color: AppColors.primaryText,
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Expanded(
                    child: ListView.separated(
                      itemCount: cart.items.length,
                      separatorBuilder: (context, index) =>
                          const Divider(height: 1),
                      itemBuilder: (context, index) {
                        final order = cart.items[index];
                        final addonNames = order.addons
                            .map((addon) => addon.name)
                            .join(', ');
                        return ListTile(
                          contentPadding: EdgeInsets.zero,
                          title: Text(
                            order.item.subtitle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          subtitle: Text(
                            '${order.quantity} × ${_formatPrice(order.unitPrice)} · '
                            '${order.spiceLabel} spice'
                            '${addonNames.isEmpty ? '' : ' · $addonNames'}',
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                _formatPrice(order.totalPrice),
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              IconButton(
                                tooltip: 'Remove ${order.item.subtitle}',
                                onPressed: () => cart.removeOrderAt(index),
                                icon: const Icon(
                                  Icons.close_rounded,
                                  color: AppColors.secondaryText,
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                  const Divider(height: 20),
                  Row(
                    children: [
                      const Expanded(
                        child: Text(
                          'Total',
                          style: TextStyle(
                            color: AppColors.primaryText,
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      Text(
                        _formatPrice(cart.totalPrice),
                        style: const TextStyle(
                          color: AppColors.primaryText,
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    height: 50,
                    child: FilledButton(
                      onPressed: () => _checkout(context, cart),
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.darkButton,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                      ),
                      child: const Text('CHECKOUT'),
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  void _checkout(BuildContext context, FoodgoCartController cart) {
    final total = _formatPrice(cart.totalPrice);
    final itemCount = cart.itemCount;
    final messenger = ScaffoldMessenger.of(context);

    showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirm checkout'),
        content: Text(
          'Place an order for $itemCount ${itemCount == 1 ? 'portion' : 'portions'} '
          'with a total of $total?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('CANCEL'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('PLACE ORDER'),
          ),
        ],
      ),
    ).then((confirmed) {
      if (confirmed != true) {
        return;
      }
      cart.clear();
      if (!context.mounted) {
        return;
      }
      Navigator.of(context).pop();
      messenger.showSnackBar(
        SnackBar(content: Text('Order confirmed · $total')),
      );
    });
  }
}

class _EmptyCart extends StatelessWidget {
  const _EmptyCart({required this.onClose});

  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Icon(
          Icons.shopping_bag_outlined,
          size: 48,
          color: AppColors.secondaryText,
        ),
        const SizedBox(height: 12),
        Text(
          'Your cart is empty',
          style: GoogleFonts.poppins(fontSize: 17, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 4),
        const Text(
          'Choose a burger to get started.',
          style: TextStyle(color: AppColors.secondaryText),
        ),
        const SizedBox(height: 18),
        TextButton(onPressed: onClose, child: const Text('BROWSE MENU')),
      ],
    );
  }
}

String _formatPrice(double value) => '\$${value.toStringAsFixed(2)}';
