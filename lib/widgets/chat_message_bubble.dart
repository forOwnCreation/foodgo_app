import 'package:material_ui/material_ui.dart';

import '../constants/app_colors.dart';
import '../models/support_message.dart';

class ChatMessageBubble extends StatefulWidget {
  const ChatMessageBubble({super.key, required this.message});

  final SupportMessage message;

  @override
  State<ChatMessageBubble> createState() => _ChatMessageBubbleState();
}

class _ChatMessageBubbleState extends State<ChatMessageBubble>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<Offset> _slide;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 280),
    )..forward();
    _slide = Tween<Offset>(
      begin: Offset(widget.message.fromCustomer ? 0.12 : -0.12, 0.08),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic));
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context) && _controller.isAnimating) {
      _controller.value = 1;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isCustomer = widget.message.fromCustomer;
    final time = TimeOfDay.fromDateTime(widget.message.sentAt).format(context);
    final bubble = Container(
      constraints: BoxConstraints(
        maxWidth: MediaQuery.sizeOf(context).width * 0.72,
      ),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: isCustomer ? AppColors.vibrantRed : const Color(0xFFF0F0F0),
        borderRadius: BorderRadius.only(
          topLeft: const Radius.circular(16),
          topRight: const Radius.circular(16),
          bottomLeft: Radius.circular(isCustomer ? 16 : 4),
          bottomRight: Radius.circular(isCustomer ? 4 : 16),
        ),
      ),
      child: Text(
        widget.message.text,
        style: TextStyle(
          color: isCustomer ? Colors.white : AppColors.primaryText,
          fontSize: 13,
          height: 1.35,
        ),
      ),
    );

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: FadeTransition(
        opacity: _controller,
        child: SlideTransition(
          position: _slide,
          child: Column(
            crossAxisAlignment: isCustomer
                ? CrossAxisAlignment.end
                : CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: isCustomer
                    ? MainAxisAlignment.end
                    : MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  if (!isCustomer) ...[
                    const _ChatAvatar(isCustomer: false),
                    const SizedBox(width: 8),
                    bubble,
                  ] else ...[
                    bubble,
                    const SizedBox(width: 8),
                    const _ChatAvatar(isCustomer: true),
                  ],
                ],
              ),
              Padding(
                padding: EdgeInsets.only(
                  left: isCustomer ? 0 : 42,
                  right: isCustomer ? 42 : 0,
                  top: 4,
                ),
                child: Text(
                  time,
                  style: const TextStyle(
                    color: AppColors.secondaryText,
                    fontSize: 10,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ChatAvatar extends StatelessWidget {
  const _ChatAvatar({required this.isCustomer});

  final bool isCustomer;

  @override
  Widget build(BuildContext context) {
    return CircleAvatar(
      radius: 16,
      backgroundColor: isCustomer
          ? AppColors.coralPink
          : const Color(0xFF3A2D2D),
      child: Icon(
        isCustomer ? Icons.person_rounded : Icons.support_agent_rounded,
        size: 18,
        color: Colors.white,
      ),
    );
  }
}
