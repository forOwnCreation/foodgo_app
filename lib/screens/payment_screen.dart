import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

import '../constants/app_colors.dart';
import '../data/food_menu.dart';
import '../models/food_item.dart';
import '../state/cart_controller.dart';
import '../widgets/payment_success_dialog.dart';
import 'product_details_screen.dart';

class PaymentScreen extends StatefulWidget {
  const PaymentScreen({super.key});

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  int _selectedMethod = 0;
  bool _saveCard = true;
  bool _paying = false;

  static const _deliveryFee = 1.50;

  double _taxFor(double subtotal) =>
      double.parse((subtotal * 0.05).toStringAsFixed(2));

  Future<void> _searchMenu() async {
    final selected = await showModalBottomSheet<FoodItem>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (context) => const _PaymentSearchSheet(),
    );
    if (!mounted || selected == null) {
      return;
    }
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (context) => ProductDetailsScreen(item: selected),
      ),
    );
  }

  Future<void> _payNow() async {
    if (_paying) {
      return;
    }
    final cart = FoodgoCartScope.of(context);
    if (cart.items.isEmpty) {
      return;
    }
    setState(() => _paying = true);
    final navigator = Navigator.of(context);
    await PaymentSuccessDialog.show(
      context,
      onGoBack: () {
        cart.clear();
        navigator.popUntil(
          (route) => route.settings.name == '/home' || route.isFirst,
        );
      },
    );
    if (mounted) {
      setState(() => _paying = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cart = FoodgoCartScope.of(context);
    final subtotal = cart.totalPrice;
    final tax = _taxFor(subtotal);
    final total = subtotal + tax + (subtotal == 0 ? 0 : _deliveryFee);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: AppColors.primaryText,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          tooltip: 'Back',
          onPressed: () => Navigator.of(context).maybePop(),
          icon: const Icon(Icons.arrow_back_rounded),
        ),
        title: Text(
          'Payment',
          style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w700),
        ),
        actions: [
          IconButton(
            tooltip: 'Search menu',
            onPressed: _searchMenu,
            icon: const Icon(Icons.search_rounded),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: cart.items.isEmpty
          ? const _EmptyPayment()
          : SafeArea(
              top: false,
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 6, 20, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _sectionTitle('Order summary'),
                    const SizedBox(height: 8),
                    _SummaryRow(label: 'Order', amount: _formatPrice(subtotal)),
                    _SummaryRow(label: 'Taxes', amount: _formatPrice(tax)),
                    const _SummaryRow(label: 'Delivery fees', amount: '\$1.50'),
                    const Divider(height: 24),
                    _SummaryRow(
                      label: 'Total',
                      amount: _formatPrice(total),
                      emphasized: true,
                    ),
                    const SizedBox(height: 8),
                    const _SummaryRow(
                      label: 'Estimated delivery time',
                      amount: '15 - 30mins',
                      compact: true,
                    ),
                    const SizedBox(height: 26),
                    _sectionTitle('Payment methods'),
                    const SizedBox(height: 12),
                    _PaymentMethodCard(
                      selected: _selectedMethod == 0,
                      isCredit: true,
                      onTap: () => setState(() => _selectedMethod = 0),
                    ),
                    const SizedBox(height: 10),
                    _PaymentMethodCard(
                      selected: _selectedMethod == 1,
                      isCredit: false,
                      onTap: () => setState(() => _selectedMethod = 1),
                    ),
                    const SizedBox(height: 6),
                    CheckboxListTile(
                      value: _saveCard,
                      onChanged: (value) =>
                          setState(() => _saveCard = value ?? false),
                      contentPadding: EdgeInsets.zero,
                      activeColor: AppColors.vibrantRed,
                      controlAffinity: ListTileControlAffinity.leading,
                      title: const Text(
                        'Save card details for future payments',
                        style: TextStyle(fontSize: 12),
                      ),
                      dense: true,
                    ),
                  ],
                ),
              ),
            ),
      bottomNavigationBar: cart.items.isEmpty
          ? null
          : SafeArea(
              top: false,
              child: Container(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  boxShadow: [
                    BoxShadow(
                      color: Color(0x14000000),
                      blurRadius: 16,
                      offset: Offset(0, -5),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Text(
                            'Total price',
                            style: TextStyle(
                              color: AppColors.secondaryText,
                              fontSize: 12,
                            ),
                          ),
                          Text(
                            _formatPrice(total),
                            style: GoogleFonts.poppins(
                              color: AppColors.primaryText,
                              fontSize: 21,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 14),
                    SizedBox(
                      width: 150,
                      height: 50,
                      child: FilledButton(
                        onPressed: _paying ? null : _payNow,
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.darkButton,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(15),
                          ),
                        ),
                        child: _paying
                            ? const Text('Processing...')
                            : const Text('Pay Now'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _sectionTitle(String title) => Text(
    title,
    style: GoogleFonts.poppins(
      color: AppColors.primaryText,
      fontSize: 18,
      fontWeight: FontWeight.w700,
    ),
  );
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({
    required this.label,
    required this.amount,
    this.emphasized = false,
    this.compact = false,
  });

  final String label;
  final String amount;
  final bool emphasized;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: compact ? 2 : 5),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                color: emphasized
                    ? AppColors.primaryText
                    : AppColors.secondaryText,
                fontSize: compact
                    ? 11
                    : emphasized
                    ? 15
                    : 13,
                fontWeight: emphasized ? FontWeight.w700 : FontWeight.w400,
              ),
            ),
          ),
          Text(
            amount,
            style: TextStyle(
              color: AppColors.primaryText,
              fontSize: emphasized
                  ? 15
                  : compact
                  ? 11
                  : 13,
              fontWeight: emphasized ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

class _PaymentMethodCard extends StatelessWidget {
  const _PaymentMethodCard({
    required this.selected,
    required this.isCredit,
    required this.onTap,
  });

  final bool selected;
  final bool isCredit;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final background = isCredit
        ? const Color(0xFF3A2D2D)
        : const Color(0xFFF6F6F6);
    final foreground = isCredit ? Colors.white : AppColors.primaryText;
    return Semantics(
      label: isCredit
          ? 'Credit card ending in 0505'
          : 'Debit card ending in 0505',
      selected: selected,
      button: true,
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
          decoration: BoxDecoration(
            color: background,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: selected ? AppColors.vibrantRed : Colors.transparent,
              width: selected ? 2 : 1,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withAlpha(selected ? 30 : 10),
                blurRadius: selected ? 11 : 5,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Row(
            children: [
              if (isCredit) const _MastercardMark() else const _VisaMark(),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isCredit ? 'Credit card' : 'Debit card',
                      style: TextStyle(
                        color: foreground,
                        fontWeight: FontWeight.w700,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      isCredit ? '5105 **** **** 0505' : '3566 **** **** 0505',
                      style: TextStyle(
                        color: foreground.withAlpha(isCredit ? 180 : 145),
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
              AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                width: 19,
                height: 19,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: selected ? AppColors.vibrantRed : foreground,
                    width: 1.5,
                  ),
                  color: selected ? AppColors.vibrantRed : Colors.transparent,
                ),
                child: selected
                    ? const Icon(
                        Icons.check_rounded,
                        size: 13,
                        color: Colors.white,
                      )
                    : null,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MastercardMark extends StatelessWidget {
  const _MastercardMark();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 45,
      height: 29,
      child: Stack(
        children: [
          Positioned(
            left: 3,
            child: Container(
              width: 25,
              height: 25,
              decoration: const BoxDecoration(
                color: Color(0xFFEB001B),
                shape: BoxShape.circle,
              ),
            ),
          ),
          Positioned(
            right: 3,
            child: Container(
              width: 25,
              height: 25,
              decoration: const BoxDecoration(
                color: Color(0xFFF79E1B),
                shape: BoxShape.circle,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _VisaMark extends StatelessWidget {
  const _VisaMark();

  @override
  Widget build(BuildContext context) {
    return const SizedBox(
      width: 48,
      child: Text(
        'VISA',
        style: TextStyle(
          color: Color(0xFF1646A0),
          fontSize: 19,
          fontWeight: FontWeight.w900,
          fontStyle: FontStyle.italic,
        ),
      ),
    );
  }
}

class _EmptyPayment extends StatelessWidget {
  const _EmptyPayment();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.shopping_bag_outlined,
              size: 48,
              color: AppColors.secondaryText,
            ),
            const SizedBox(height: 12),
            const Text('Your order is empty'),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Back to cart'),
            ),
          ],
        ),
      ),
    );
  }
}

class _PaymentSearchSheet extends StatefulWidget {
  const _PaymentSearchSheet();

  @override
  State<_PaymentSearchSheet> createState() => _PaymentSearchSheetState();
}

class _PaymentSearchSheetState extends State<_PaymentSearchSheet> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final query = _query.trim().toLowerCase();
    final results = FoodMenu.items
        .where(
          (item) =>
              query.isEmpty ||
              '${item.title} ${item.subtitle}'.toLowerCase().contains(query),
        )
        .toList(growable: false);
    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        20,
        20,
        MediaQuery.viewInsetsOf(context).bottom + 20,
      ),
      child: SizedBox(
        height: MediaQuery.sizeOf(context).height * 0.6,
        child: Column(
          children: [
            TextField(
              autofocus: true,
              onChanged: (value) => setState(() => _query = value),
              decoration: InputDecoration(
                hintText: 'Search burgers',
                prefixIcon: const Icon(Icons.search_rounded),
                filled: true,
                fillColor: AppColors.searchBackground,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: ListView.builder(
                itemCount: results.length,
                itemBuilder: (context, index) {
                  final item = results[index];
                  return ListTile(
                    title: Text(item.subtitle),
                    subtitle: Text(item.title),
                    trailing: Text(_formatPrice(item.price)),
                    onTap: () => Navigator.of(context).pop(item),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

String _formatPrice(double value) => '\$${value.toStringAsFixed(2)}';
