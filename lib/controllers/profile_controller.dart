import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';

class ProfileController extends GetxController {
  final formKey = GlobalKey<FormState>();
  final nameController = TextEditingController(text: 'Foodgo Guest');
  final emailController = TextEditingController(text: 'guest@foodgo.app');
  final addressController = TextEditingController();
  final passwordController = TextEditingController();
  final displayName = 'Foodgo Guest'.obs;
  final isEditing = false.obs;
  final showPassword = false.obs;
  final notificationsEnabled = true.obs;

  @override
  void onInit() {
    super.onInit();
    nameController.addListener(() => displayName.value = nameController.text);
  }

  void toggleEditing() => isEditing.toggle();
  void togglePassword() => showPassword.toggle();
  void updateNotifications(bool value) => notificationsEnabled.value = value;

  bool saveProfile() {
    if (!(formKey.currentState?.validate() ?? false)) {
      return false;
    }
    isEditing.value = false;
    Get.snackbar(
      'Profile saved',
      'Your account details have been updated.',
      snackPosition: SnackPosition.BOTTOM,
    );
    return true;
  }

  @override
  void onClose() {
    nameController.dispose();
    emailController.dispose();
    addressController.dispose();
    passwordController.dispose();
    super.onClose();
  }
}
