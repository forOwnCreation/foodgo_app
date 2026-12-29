import 'dart:async';

import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

import '../models/support_message.dart';

class SupportController extends GetxController {
  final textController = TextEditingController();
  final scrollController = ScrollController();
  final messages = <SupportMessage>[
    SupportMessage(
      id: 0,
      text: 'Hi, how can I help you?',
      sentAt: DateTime.now(),
      fromCustomer: false,
    ),
  ].obs;
  final isTyping = false.obs;
  final _replyTimers = <Timer>{};
  int _nextMessageId = 1;

  void sendMessage() {
    final text = textController.text.trim();
    if (text.isEmpty) return;
    messages.add(
      SupportMessage(
        id: _nextMessageId++,
        text: text,
        sentAt: DateTime.now(),
        fromCustomer: true,
      ),
    );
    textController.clear();
    isTyping.value = true;
    _scrollToLatest();

    late final Timer timer;
    timer = Timer(const Duration(seconds: 1), () {
      _replyTimers.remove(timer);
      if (isClosed) return;
      isTyping.value = false;
      messages.add(
        SupportMessage(
          id: _nextMessageId++,
          text: 'Thanks for your message. We will check that for you shortly.',
          sentAt: DateTime.now(),
          fromCustomer: false,
        ),
      );
      _scrollToLatest();
    });
    _replyTimers.add(timer);
  }

  void _scrollToLatest() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (scrollController.hasClients) {
        scrollController.animateTo(
          scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 260),
          curve: Curves.easeOutCubic,
        );
      }
    });
  }

  @override
  void onClose() {
    for (final timer in _replyTimers) {
      timer.cancel();
    }
    textController.dispose();
    scrollController.dispose();
    super.onClose();
  }
}
