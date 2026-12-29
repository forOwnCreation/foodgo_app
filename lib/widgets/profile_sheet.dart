import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

import '../constants/app_colors.dart';

class ProfileSheet extends StatelessWidget {
  const ProfileSheet({super.key});

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet<void>(
      context: context,
      useSafeArea: true,
      builder: (context) => const ProfileSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 22, 24, 28),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Align(
            alignment: Alignment.centerRight,
            child: IconButton(
              tooltip: 'Close profile',
              onPressed: () => Navigator.of(context).pop(),
              icon: const Icon(Icons.close_rounded),
            ),
          ),
          const CircleAvatar(
            radius: 34,
            backgroundColor: AppColors.inactiveChip,
            child: Icon(
              Icons.person_outline_rounded,
              color: AppColors.primaryText,
              size: 34,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Foodgo Guest',
            style: GoogleFonts.poppins(
              color: AppColors.primaryText,
              fontSize: 19,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Personal details and preferences',
            style: TextStyle(color: AppColors.secondaryText),
          ),
          const SizedBox(height: 18),
          const ListTile(
            leading: Icon(Icons.location_on_outlined),
            title: Text('Delivery address'),
            subtitle: Text('Add an address at checkout'),
            contentPadding: EdgeInsets.zero,
          ),
          const ListTile(
            leading: Icon(Icons.receipt_long_outlined),
            title: Text('Order history'),
            subtitle: Text('Your recent orders will appear here'),
            contentPadding: EdgeInsets.zero,
          ),
          const SizedBox(height: 10),
        ],
      ),
    );
  }
}
