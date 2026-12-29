import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

import '../constants/app_colors.dart';
import '../widgets/profile_header.dart';
import 'support_chat_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController(text: 'Foodgo Guest');
  final _emailController = TextEditingController(text: 'guest@foodgo.app');
  final _addressController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isEditing = false;
  bool _showPassword = false;
  bool _notificationsEnabled = true;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _addressController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _saveProfile() {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    setState(() => _isEditing = false);
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Profile saved')));
  }

  Future<void> _showSettings() async {
    await showModalBottomSheet<void>(
      context: context,
      useSafeArea: true,
      builder: (context) => SafeArea(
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
              SwitchListTile(
                value: _notificationsEnabled,
                activeTrackColor: AppColors.vibrantRed,
                title: const Text('Order notifications'),
                onChanged: (value) =>
                    setState(() => _notificationsEnabled = value),
              ),
              ListTile(
                leading: const Icon(Icons.support_agent_rounded),
                title: const Text('Customer support'),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () {
                  Navigator.of(context).pop();
                  _openSupport();
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _openSupport() {
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(builder: (context) => const SupportChatScreen()),
    );
  }

  Future<void> _showPaymentDetails() {
    return showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Payment Details'),
        content: const ListTile(
          leading: Icon(Icons.credit_card_rounded),
          title: Text('Visa debit card'),
          subtitle: Text('•••• •••• •••• 0505'),
          contentPadding: EdgeInsets.zero,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('CLOSE'),
          ),
        ],
      ),
    );
  }

  Future<void> _showOrderHistory() {
    return showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Order history'),
        content: const Text('Completed orders will appear here.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('CLOSE'),
          ),
        ],
      ),
    );
  }

  Future<void> _logOut() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Log out?'),
        content: const Text('You can sign in again whenever you are ready.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('CANCEL'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('LOG OUT'),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      Navigator.of(context).maybePop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            ProfileHeader(
              onBack: () => Navigator.of(context).maybePop(),
              onSettings: _showSettings,
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(22, 42, 22, 24),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        _nameController.text.isEmpty
                            ? 'Your account'
                            : _nameController.text,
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
                        controller: _nameController,
                        validator: (value) =>
                            value == null || value.trim().isEmpty
                            ? 'Enter your name'
                            : null,
                      ),
                      const SizedBox(height: 10),
                      _profileField(
                        key: const ValueKey('profile-email'),
                        label: 'Email',
                        controller: _emailController,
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
                        controller: _addressController,
                        hintText: 'Add a delivery address',
                      ),
                      const SizedBox(height: 10),
                      _profileField(
                        key: const ValueKey('profile-password'),
                        label: 'Password',
                        controller: _passwordController,
                        hintText: _isEditing
                            ? 'Enter a new password'
                            : '••••••••',
                        obscureText: !_showPassword,
                        suffixIcon: IconButton(
                          tooltip: _showPassword
                              ? 'Hide password'
                              : 'Show password',
                          onPressed: _isEditing
                              ? () => setState(
                                  () => _showPassword = !_showPassword,
                                )
                              : null,
                          icon: Icon(
                            _showPassword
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
                        onTap: _openSupport,
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          Expanded(
                            child: SizedBox(
                              height: 48,
                              child: FilledButton(
                                onPressed: _isEditing
                                    ? _saveProfile
                                    : () => setState(() => _isEditing = true),
                                style: FilledButton.styleFrom(
                                  backgroundColor: AppColors.darkButton,
                                  foregroundColor: Colors.white,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(13),
                                  ),
                                ),
                                child: Text(
                                  _isEditing ? 'Save Profile' : 'Edit Profile',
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
    );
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
      readOnly: !_isEditing,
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
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 4),
      leading: Icon(icon, color: AppColors.secondaryText),
      title: Text(title, style: const TextStyle(fontSize: 13)),
      trailing: const Icon(Icons.chevron_right_rounded),
      onTap: onTap,
    );
  }
}
