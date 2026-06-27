import 'package:flutter/material.dart';

import '../../models/chat_message.dart';
import '../../theme/app_theme.dart';
import '../../theme/design_tokens.dart';
import 'typing_indicator.dart';

class MessageBubble extends StatelessWidget {
  final ChatMessage message;
  const MessageBubble({super.key, required this.message});

  @override
  Widget build(BuildContext context) {
    final c = context.light;
    final isUser = message.role == ChatRole.user;

    if (message.isStreaming && message.text.isEmpty) {
      return Align(
        alignment: Alignment.centerLeft,
        child: _Avatar(c: c, child: _bubbleShell(c, isUser, const TypingIndicator())),
      );
    }

    final bubble = _bubbleShell(c, isUser, _RichText(text: message.text, color: isUser ? Colors.white : c.text1));

    return Row(
      mainAxisAlignment: isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: isUser
          ? [Flexible(child: bubble)]
          : [_AvatarMark(c: c), const SizedBox(width: 10), Flexible(child: bubble)],
    );
  }

  Widget _bubbleShell(LightColors c, bool isUser, Widget child) {
    return Container(
      constraints: const BoxConstraints(maxWidth: 560),
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 11),
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        gradient: isUser ? c.accentGradient : null,
        color: isUser ? null : c.surfaceStrong,
        border: isUser ? null : Border.all(color: c.borderSoft),
        borderRadius: BorderRadius.only(
          topLeft: const Radius.circular(18),
          topRight: const Radius.circular(18),
          bottomLeft: Radius.circular(isUser ? 18 : 6),
          bottomRight: Radius.circular(isUser ? 6 : 18),
        ),
      ),
      child: child,
    );
  }
}

class _Avatar extends StatelessWidget {
  final LightColors c;
  final Widget child;
  const _Avatar({required this.c, required this.child});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [_AvatarMark(c: c), const SizedBox(width: 10), Flexible(child: child)],
    );
  }
}

class _AvatarMark extends StatelessWidget {
  final LightColors c;
  const _AvatarMark({required this.c});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 28,
      height: 28,
      margin: const EdgeInsets.only(top: 2),
      decoration: BoxDecoration(gradient: c.accentGradient, shape: BoxShape.circle),
      child: const Icon(Icons.auto_awesome, size: 14, color: Colors.white),
    );
  }
}

/// Splits on ``` fences so code blocks get a monospace dark panel, matching
/// the original `renderFormatted()` behaviour.
class _RichText extends StatelessWidget {
  final String text;
  final Color color;
  const _RichText({required this.text, required this.color});

  @override
  Widget build(BuildContext context) {
    final parts = text.split('```');
    final children = <Widget>[];
    for (var i = 0; i < parts.length; i++) {
      if (parts[i].isEmpty) continue;
      if (i.isOdd) {
        children.add(Container(
          margin: const EdgeInsets.symmetric(vertical: 6),
          padding: const EdgeInsets.all(12),
          width: double.infinity,
          decoration: BoxDecoration(
            color: Colors.black.withValues(alpha: 0.28),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Text(
            parts[i].trim(),
            style: const TextStyle(
              fontFamily: 'monospace',
              fontSize: 12.5,
              height: 1.5,
              color: Colors.white,
            ),
          ),
        ));
      } else {
        children.add(Text(
          parts[i],
          style: TextStyle(color: color, fontSize: 14.5, height: 1.62),
        ));
      }
    }
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: children);
  }
}
