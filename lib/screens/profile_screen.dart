import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

import '../constants/app_colors.dart';
import '../controllers/profile_controller.dart';
import '../widgets/profile_header.dart';

class ProfileScreen extends GetView<ProfileController> {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => Scaffold(
        backgroundColor: Colors.white,
        body: SafeArea(
          bottom: false,
          child: Column(
            children: [
              ProfileHeader(
                onBack: () {
                  Get.closeAllSnackbars();
                  Get.offAllNamed<void>('/home');
                },
                onSettings: _showSettings,
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(22, 42, 22, 24),
                  child: Form(
                    key: controller.formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          controller.displayName.value.isEmpty
                              ? 'Your account'
                              : controller.displayName.value,
                          textAlign: TextAlign.center,
                          style: GoogleFonts.poppins(
                            color: AppColors.primaryText,
                            fontSize: 19,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 17),
                        _profileField(
                          key: const ValueKey('profile-name'),
                          label: 'Name',
                          controller: controller.nameController,
                          validator: (value) =>
                              value == null || value.trim().isEmpty
                              ? 'Enter your name'
                              : null,
                        ),
                        const SizedBox(height: 10),
                        _profileField(
                          key: const ValueKey('profile-email'),
                          label: 'Email',
                          controller: controller.emailController,
                          keyboardType: TextInputType.emailAddress,
                          validator: (value) {
                            if (value == null || !value.contains('@')) {
                              return 'Enter a valid email address';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 10),
                        _profileField(
                          key: const ValueKey('profile-address'),
                          label: 'Delivery address',
                          controller: controller.addressController,
                          hintText: 'Add a delivery address',
                        ),
                        const SizedBox(height: 10),
                        _profileField(
                          key: const ValueKey('profile-password'),
                          label: 'Password',
                          controller: controller.passwordController,
                          hintText: controller.isEditing.value
                              ? 'Enter a new password'
                              : '••••••••',
                          obscureText: !controller.showPassword.value,
                          suffixIcon: IconButton(
                            tooltip: controller.showPassword.value
                                ? 'Hide password'
                                : 'Show password',
                            onPressed: controller.isEditing.value
                                ? controller.togglePassword
                                : null,
                            icon: Icon(
                              controller.showPassword.value
                                  ? Icons.visibility_off_outlined
                                  : Icons.visibility_outlined,
                            ),
                          ),
                        ),
                        const SizedBox(height: 14),
                        _ProfileAction(
                          icon: Icons.credit_card_outlined,
                          title: 'Payment Details',
                          onTap: _showPaymentDetails,
                        ),
                        _ProfileAction(
                          icon: Icons.receipt_long_outlined,
                          title: 'Order history',
                          onTap: _showOrderHistory,
                        ),
                        _ProfileAction(
                          icon: Icons.support_agent_rounded,
                          title: 'Customer support',
                          onTap: () => Get.toNamed<void>('/support'),
                        ),
                        const SizedBox(height: 14),
                        Row(
                          children: [
                            Expanded(
                              child: SizedBox(
                                height: 48,
                                child: FilledButton(
                                  onPressed: controller.isEditing.value
                                      ? controller.saveProfile
                                      : controller.toggleEditing,
                                  style: FilledButton.styleFrom(
                                    backgroundColor: AppColors.darkButton,
                                    foregroundColor: Colors.white,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(13),
                                    ),
                                  ),
                                  child: Text(
                                    controller.isEditing.value
                                        ? 'Save Profile'
                                        : 'Edit Profile',
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: SizedBox(
                                height: 48,
                                child: OutlinedButton.icon(
                                  onPressed: _logOut,
                                  icon: const Icon(
                                    Icons.logout_rounded,
                                    size: 18,
                                  ),
                                  label: const Text('Log out'),
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: AppColors.vibrantRed,
                                    side: const BorderSide(
                                      color: AppColors.vibrantRed,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(13),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _showSettings() => Get.bottomSheet<void>(
    Material(
      color: Colors.white,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Settings',
                style: GoogleFonts.poppins(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Obx(
                () => SwitchListTile(
                  value: controller.notificationsEnabled.value,
                  activeTrackColor: AppColors.vibrantRed,
                  title: const Text('Order notifications'),
                  onChanged: controller.updateNotifications,
                ),
              ),
              ListTile(
                leading: const Icon(Icons.support_agent_rounded),
                title: const Text('Customer support'),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () {
                  Get.back<void>();
                  Get.toNamed<void>('/support');
                },
              ),
            ],
          ),
        ),
      ),
    ),
    isScrollControlled: true,
    useRootNavigator: true,
  );

  Future<void> _showPaymentDetails() => Get.dialog<void>(
    AlertDialog(
      title: const Text('Payment Details'),
      content: const ListTile(
        leading: Icon(Icons.credit_card_rounded),
        title: Text('Visa debit card'),
        subtitle: Text('•••• •••• •••• 0505'),
        contentPadding: EdgeInsets.zero,
      ),
      actions: [TextButton(onPressed: Get.back, child: const Text('CLOSE'))],
    ),
  );

  Future<void> _showOrderHistory() => Get.dialog<void>(
    AlertDialog(
      title: const Text('Order history'),
      content: const Text('Completed orders will appear here.'),
      actions: [TextButton(onPressed: Get.back, child: const Text('CLOSE'))],
    ),
  );

  Future<void> _logOut() async {
    final confirmed = await Get.dialog<bool>(
      AlertDialog(
        title: const Text('Log out?'),
        content: const Text('You can sign in again whenever you are ready.'),
        actions: [
          TextButton(
            onPressed: () => Get.back<bool>(result: false),
            child: const Text('CANCEL'),
          ),
          FilledButton(
            onPressed: () => Get.back<bool>(result: true),
            child: const Text('LOG OUT'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      Get.back<void>();
    }
  }

  Widget _profileField({
    required Key key,
    required String label,
    required TextEditingController controller,
    String? hintText,
    TextInputType? keyboardType,
    bool obscureText = false,
    Widget? suffixIcon,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      key: key,
      controller: controller,
      readOnly: !this.controller.isEditing.value,
      keyboardType: keyboardType,
      obscureText: obscureText,
      validator: validator,
      decoration: InputDecoration(
        labelText: label,
        hintText: hintText,
        suffixIcon: suffixIcon,
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 13,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFFE7E7E7)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFFE7E7E7)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.vibrantRed, width: 1.5),
        ),
      ),
    );
  }
}

class _ProfileAction extends StatelessWidget {
  const _ProfileAction({
    required this.icon,
    required this.title,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => ListTile(
    contentPadding: const EdgeInsets.symmetric(horizontal: 4),
    leading: Icon(icon, color: AppColors.secondaryText),
    title: Text(title, style: const TextStyle(fontSize: 13)),
    trailing: const Icon(Icons.chevron_right_rounded),
    onTap: onTap,
  );
}
