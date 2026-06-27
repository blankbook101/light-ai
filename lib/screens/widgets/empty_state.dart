import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';

class EmptyState extends StatelessWidget {
  final void Function(String) onSuggestion;
  const EmptyState({super.key, required this.onSuggestion});

  String get _greeting {
    final h = DateTime.now().hour;
    if (h < 12) return 'Good morning.';
    if (h < 18) return 'Good afternoon.';
    return 'Good evening.';
  }

  static const _suggestions = [
    'Explain quantum entanglement simply',
    'Draft a polite decline email',
    'Debug this Python function',
  ];

  @override
  Widget build(BuildContext context) {
    final c = context.light;
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 620),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(_greeting, style: Theme.of(context).textTheme.displaySmall, textAlign: TextAlign.center),
            const SizedBox(height: 10),
            Text(
              'Your model is loaded and ready. Nothing you type ever leaves this device.',
              style: TextStyle(color: c.text2, fontSize: 15, height: 1.6),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 22),
            Wrap(
              spacing: 10,
              runSpacing: 8,
              alignment: WrapAlignment.center,
              children: const [
                _Chip(icon: Icons.smartphone, label: 'On-device'),
                _Chip(icon: Icons.lock_outline, label: 'Private by design'),
                _Chip(icon: Icons.layers_outlined, label: 'GGUF ready'),
              ],
            ),
            const SizedBox(height: 30),
            ..._suggestions.map((s) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: SizedBox(
                    width: double.infinity,
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        alignment: Alignment.centerLeft,
                        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 12),
                        side: BorderSide(color: c.borderSoft),
                        backgroundColor: c.surface,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      ),
                      onPressed: () => onSuggestion(s),
                      child: Text(s, style: TextStyle(color: c.text1, fontSize: 13.5)),
                    ),
                  ),
                )),
          ],
        ),
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  final IconData icon;
  final String label;
  const _Chip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    final c = context.light;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 7),
      decoration: BoxDecoration(
        color: c.surfaceStrong,
        border: Border.all(color: c.borderSoft),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(icon, size: 13, color: c.text2),
        const SizedBox(width: 6),
        Text(label, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: c.text2)),
      ]),
    );
  }
}
