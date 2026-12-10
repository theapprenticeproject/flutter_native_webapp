import 'package:flutter/material.dart';

import '../../models/class_chat_message_model.dart';
import '../../providers/class_chat_controller.dart';
import 'class_message_content.dart';
import 'class_typing_indicator.dart';

class ClassChatBubbleRow extends StatelessWidget {
  const ClassChatBubbleRow({
    super.key,
    required this.message,
    required this.controller,
  });

  final ClassChatMessage message;
  final ClassChatController controller;

  @override
  Widget build(BuildContext context) {
    final isUser = message.sender == ClassChatSender.user;

    if (message.contentType == ClassChatContentType.loading) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 6),
        child: Align(
          alignment: Alignment.centerLeft,
          child: ClassTypingIndicator(),
        ),
      );
    }

    if (message.contentType == ClassChatContentType.checkpoint) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: ClassCheckpointCard(message: message, controller: controller),
      );
    }

    if (isUser) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.end,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Flexible(
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: MediaQuery.of(context).size.width * 0.72,
                ),
                child: ClassMessageContent(
                  message: message,
                  controller: controller,
                  isUser: true,
                ),
              ),
            ),
          ],
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          // No avatar: the design has none (M-C19). The bubbles and the cards
          // start at the same left edge.
          Expanded(
            child: ClassMessageContent(
              message: message,
              controller: controller,
              isUser: false,
            ),
          ),
        ],
      ),
    );
  }
}
