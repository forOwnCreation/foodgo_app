import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

import '../constants/app_colors.dart';
import '../controllers/support_controller.dart';
import '../widgets/chat_message_bubble.dart';

class SupportChatScreen extends GetView<SupportController> {
  const SupportChatScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: AppColors.primaryText,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          tooltip: 'Back',
          onPressed: Get.back,
          icon: const Icon(Icons.arrow_back_rounded),
        ),
        title: const Text(
          'Customer Support',
          style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
        ),
        actions: [
          IconButton(
            tooltip: 'Support information',
            onPressed: () => Get.dialog<void>(
              AlertDialog(
                title: const Text('We are here to help'),
                content: const Text(
                  'Send a message and our support team will get back to you.',
                ),
                actions: [
                  TextButton(onPressed: Get.back, child: const Text('GOT IT')),
                ],
              ),
            ),
            icon: const Icon(Icons.info_outline_rounded),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: Obx(
              () => ListView.builder(
                key: const ValueKey('support-message-list'),
                controller: controller.scrollController,
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                itemCount:
                    controller.messages.length +
                    (controller.isTyping.value ? 1 : 0),
                itemBuilder: (context, index) {
                  if (index >= controller.messages.length) {
                    return const _TypingIndicator();
                  }
                  final message = controller.messages[index];
                  return ChatMessageBubble(
                    key: ValueKey(message.id),
                    message: message,
                  );
                },
              ),
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 8, 14, 12),
              child: Row(
                children: [
                  Expanded(
                    child: Container(
                      decoration: BoxDecoration(
                        color: AppColors.searchBackground,
                        borderRadius: BorderRadius.circular(26),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x10000000),
                            blurRadius: 9,
                            offset: Offset(0, 3),
                          ),
                        ],
                      ),
                      child: TextField(
                        key: const ValueKey('support-message-input'),
                        controller: controller.textController,
                        textInputAction: TextInputAction.send,
                        minLines: 1,
                        maxLines: 4,
                        onSubmitted: (_) => controller.sendMessage(),
                        decoration: const InputDecoration(
                          hintText: 'Type here...',
                          border: InputBorder.none,
                          contentPadding: EdgeInsets.symmetric(
                            horizontal: 18,
                            vertical: 13,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Material(
                    color: AppColors.vibrantRed,
                    shape: const CircleBorder(),
                    child: IconButton(
                      key: const ValueKey('support-send-button'),
                      tooltip: 'Send message',
                      onPressed: controller.sendMessage,
                      color: Colors.white,
                      icon: const Icon(Icons.send_rounded, size: 19),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TypingIndicator extends StatefulWidget {
  const _TypingIndicator();

  @override
  State<_TypingIndicator> createState() => _TypingIndicatorState();
}

class _TypingIndicatorState extends State<_TypingIndicator>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse;

  @override
  void initState() {
    super.initState();
    _pulse = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 650),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 7),
    child: Row(
      children: [
        const CircleAvatar(
          radius: 16,
          backgroundColor: Color(0xFF3A2D2D),
          child: Icon(
            Icons.support_agent_rounded,
            size: 18,
            color: Colors.white,
          ),
        ),
        const SizedBox(width: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: const Color(0xFFF0F0F0),
            borderRadius: BorderRadius.circular(16),
          ),
          child: AnimatedBuilder(
            animation: _pulse,
            builder: (context, child) => Row(
              mainAxisSize: MainAxisSize.min,
              children: List.generate(
                3,
                (index) => Opacity(
                  opacity: 0.3 + ((_pulse.value + index * 0.16) % 1) * 0.7,
                  child: Container(
                    width: 5,
                    height: 5,
                    margin: const EdgeInsets.symmetric(horizontal: 2),
                    decoration: const BoxDecoration(
                      color: AppColors.secondaryText,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    ),
  );
}
