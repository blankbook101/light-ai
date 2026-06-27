import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/llm_model_info.dart';
import '../state/chat_provider.dart';
import '../theme/app_theme.dart';
import '../theme/design_tokens.dart';
import 'widgets/ambient_orbs.dart';
import 'widgets/composer.dart';
import 'widgets/empty_state.dart';
import 'widgets/message_bubble.dart';
import 'widgets/sidebar.dart';

/// Breakpoint mirrors the mockup's `@media (max-width: 880px)` rule:
/// below it, the sidebar becomes a drawer; above it, it's pinned.
const double _wideBreakpoint = 880;

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});
  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollController.hasClients) return;
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      );
    });
  }

  Future<void> _handleSend(String text, List<String> images) async {
    final chat = context.read<ChatProvider>();
    try {
      await chat.send(text, imagePaths: images);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
      }
    }
    _scrollToBottom();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.light;
    final chat = context.watch<ChatProvider>();
    final wide = MediaQuery.of(context).size.width >= _wideBreakpoint;
    final messages = chat.active?.messages ?? const [];
    final activeKind = chat.modelManager.activeInfo?.kind;

    final chatColumn = Column(
      children: [
        _Header(c: c, wide: wide),
        Expanded(
          child: messages.isEmpty
              ? EmptyState(onSuggestion: (s) => _handleSend(s, const []))
              : ListView.builder(
                  controller: _scrollController,
                  padding: const EdgeInsets.fromLTRB(22, 28, 22, 10),
                  itemCount: messages.length,
                  itemBuilder: (context, i) => ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 720),
                    child: MessageBubble(message: messages[i]),
                  ),
                ),
        ),
        Composer(
          enabled: chat.modelManager.isReady,
          activeKind: activeKind,
          onSend: _handleSend,
        ),
      ],
    );

    return Scaffold(
      drawer: wide ? null : const Drawer(child: Sidebar()),
      body: Stack(
        children: [
          const AmbientOrbs(),
          Row(
            children: [
              if (wide) const Sidebar(),
              Expanded(child: chatColumn),
            ],
          ),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  final LightColors c;
  final bool wide;
  const _Header({required this.c, required this.wide});

  @override
  Widget build(BuildContext context) {
    final chat = context.watch<ChatProvider>();
    final info = chat.modelManager.activeInfo;
    final ready = info?.status == LoadStatus.ready;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
      decoration: BoxDecoration(border: Border(bottom: BorderSide(color: c.borderSoft))),
      child: Row(
        children: [
          if (!wide)
            Builder(builder: (context) {
              return IconButton(
                icon: const Icon(Icons.menu),
                onPressed: () => Scaffold.of(context).openDrawer(),
              );
            }),
          Container(
            width: 6, height: 6,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: ready ? c.statusReady : c.text3,
            ),
          ),
          const SizedBox(width: 8),
          Text(
            info?.displayName ?? 'No model loaded',
            style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600, color: c.text1),
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
