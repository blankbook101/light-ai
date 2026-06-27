import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

import '../../models/llm_model_info.dart';
import '../../theme/app_theme.dart';

class Composer extends StatefulWidget {
  final bool enabled;
  final ModelKind? activeKind;
  final void Function(String text, List<String> imagePaths) onSend;

  const Composer({
    super.key,
    required this.enabled,
    required this.activeKind,
    required this.onSend,
  });

  @override
  State<Composer> createState() => _ComposerState();
}

class _ComposerState extends State<Composer> {
  final _controller = TextEditingController();
  final List<String> _images = [];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _attachImage() async {
    final result = await FilePicker.platform.pickFiles(type: FileType.image);
    final path = result?.files.single.path;
    if (path != null) setState(() => _images.add(path));
  }

  void _send() {
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    widget.onSend(text, List.of(_images));
    _controller.clear();
    setState(() => _images.clear());
  }

  @override
  Widget build(BuildContext context) {
    final c = context.light;
    final canAttachImage = widget.activeKind == ModelKind.vlm;

    return Padding(
      padding: const EdgeInsets.fromLTRB(22, 8, 22, 18),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 720),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            if (_images.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Wrap(
                  spacing: 8,
                  children: _images
                      .map((p) => Chip(
                            label: Text(p.split('/').last, overflow: TextOverflow.ellipsis),
                            onDeleted: () => setState(() => _images.remove(p)),
                          ))
                      .toList(),
                ),
              ),
            Container(
              padding: const EdgeInsets.fromLTRB(10, 6, 6, 6),
              decoration: BoxDecoration(
                color: c.surfaceStrong,
                border: Border.all(color: c.borderSoft),
                borderRadius: BorderRadius.circular(26),
                boxShadow: [
                  BoxShadow(color: Colors.black.withValues(alpha: 0.06), blurRadius: 30, offset: const Offset(0, 14)),
                ],
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  IconButton(
                    tooltip: canAttachImage ? 'Attach image' : 'Load a VLM model to attach images',
                    onPressed: canAttachImage && widget.enabled ? _attachImage : null,
                    icon: const Icon(Icons.attach_file, size: 18),
                  ),
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      enabled: widget.enabled,
                      minLines: 1,
                      maxLines: 6,
                      style: TextStyle(color: c.text1, fontSize: 14.5),
                      decoration: InputDecoration(
                        hintText: widget.enabled ? 'Message Light.ai…' : 'Load a model to start chatting',
                        hintStyle: TextStyle(color: c.text3),
                        border: InputBorder.none,
                        isDense: true,
                        contentPadding: const EdgeInsets.symmetric(vertical: 10),
                      ),
                      onSubmitted: (_) => _send(),
                    ),
                  ),
                  Container(
                    decoration: BoxDecoration(gradient: c.accentGradient, shape: BoxShape.circle),
                    child: IconButton(
                      onPressed: widget.enabled ? _send : null,
                      icon: const Icon(Icons.arrow_upward, size: 18, color: Colors.white),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            Text(
              'Responses are generated locally and may be inaccurate.',
              style: TextStyle(fontSize: 11, color: c.text3),
            ),
          ],
        ),
      ),
    );
  }
}
