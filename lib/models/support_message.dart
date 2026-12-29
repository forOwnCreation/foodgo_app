import 'package:flutter/foundation.dart';

@immutable
class SupportMessage {
  const SupportMessage({
    required this.id,
    required this.text,
    required this.sentAt,
    required this.fromCustomer,
  });

  final int id;
  final String text;
  final DateTime sentAt;
  final bool fromCustomer;
}
