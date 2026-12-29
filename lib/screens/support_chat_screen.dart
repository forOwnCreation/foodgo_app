import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../constants/app_colors.dart';
import '../models/support_message.dart';
import '../widgets/chat_message_bubble.dart';

class SupportChatScreen extends StatefulWidget {
  const SupportChatScreen({super.key});

  @override
  State<SupportChatScreen> createState() => _SupportChatScreenState();
}

class _SupportChatScreenState extends State<SupportChatScreen> {
  final _textController = TextEditingController();
  final _scrollController = ScrollController();
  final _replyTimers = <Timer>{};
  final List<SupportMessage> _messages = [
    SupportMessage(
      id: 0,
      text: 'Hi, how can I help you?',
      sentAt: DateTime.now(),
      fromCustomer: false,
    ),
  ];
  int _nextMessageId = 1;

  @override
  void dispose() {
    for (final timer in _replyTimers) {
      timer.cancel();
    }
    _replyTimers.clear();
    _textController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _sendMessage() {
    final text = _textController.text.trim();
    if (text.isEmpty) {
      return;
    }
    final customerMessage = SupportMessage(
      id: _nextMessageId++,
      text: text,
      sentAt: DateTime.now(),
      fromCustomer: true,
    );
    setState(() {
      _messages.add(customerMessage);
      _textController.clear();
    });
    _scrollToLatest();

    late final Timer timer;
    timer = Timer(const Duration(seconds: 1), () {
      _replyTimers.remove(timer);
      if (!mounted) {
        return;
      }
      setState(() {
        _messages.add(
          SupportMessage(
            id: _nextMessageId++,
            text:
                'Thanks for your message. We will check that for you shortly.',
            sentAt: DateTime.now(),
            fromCustomer: false,
          ),
        );
      });
      _scrollToLatest();
    });
    _replyTimers.add(timer);
  }

  void _scrollToLatest() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 240),
          curve: Curves.easeOut,
        );
      }
    });
  }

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
          onPressed: () => Navigator.of(context).maybePop(),
          icon: const Icon(Icons.arrow_back_rounded),
        ),
        title: const Text(
          'Customer Support',
          style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
        ),
        actions: [
          IconButton(
            tooltip: 'Support information',
            onPressed: () => showDialog<void>(
              context: context,
              builder: (context) => AlertDialog(
                title: const Text('We are here to help'),
                content: const Text(
                  'Send a message and our support team will get back to you.',
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('GOT IT'),
                  ),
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
            child: ListView.builder(
              key: const ValueKey('support-message-list'),
              controller: _scrollController,
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              itemCount: _messages.length,
              itemBuilder: (context, index) => ChatMessageBubble(
                key: ValueKey(_messages[index].id),
                message: _messages[index],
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
                      ),
                      child: TextField(
                        key: const ValueKey('support-message-input'),
                        controller: _textController,
                        textInputAction: TextInputAction.send,
                        minLines: 1,
                        maxLines: 4,
                        onSubmitted: (_) => _sendMessage(),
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
                      onPressed: _sendMessage,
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
