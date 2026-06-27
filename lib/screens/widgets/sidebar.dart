import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/llm_model_info.dart';
import '../../state/chat_provider.dart';
import '../../state/settings_provider.dart';
import '../../theme/app_theme.dart';
import '../../theme/design_tokens.dart';

class Sidebar extends StatefulWidget {
  const Sidebar({super.key});
  @override
  State<Sidebar> createState() => _SidebarState();
}

class _SidebarState extends State<Sidebar> {
  bool _switcherOpen = false;
  bool _settingsOpen = false;

  @override
  Widget build(BuildContext context) {
    final c = context.light;
    final chat = context.watch<ChatProvider>();
    final settings = context.watch<SettingsProvider>();
    final activeInfo = chat.modelManager.activeInfo;

    return Container(
      width: 280,
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 16),
      decoration: BoxDecoration(
        color: c.surface,
        border: Border(right: BorderSide(color: c.borderSoft)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _Brand(c: c),
          const SizedBox(height: 16),
          _NewChatButton(c: c, onTap: () {
            chat.startNewChat();
            Scaffold.maybeOf(context)?.closeDrawer();
          }),
          const SizedBox(height: 14),
          _ModelCard(
            c: c,
            info: activeInfo,
            open: _switcherOpen,
            onTap: () => setState(() => _switcherOpen = !_switcherOpen),
          ),
          if (_switcherOpen) _ModelSwitcher(c: c),
          const SizedBox(height: 6),
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 4, 8, 8),
            child: Text('RECENT', style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.bold, letterSpacing: 1.2, color: c.text3)),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: chat.sessions.length,
              itemBuilder: (context, i) {
                final s = chat.sessions[i];
                final isActive = chat.active?.id == s.id;
                return InkWell(
                  borderRadius: BorderRadius.circular(11),
                  onTap: () {
                    chat.openSession(s);
                    Scaffold.maybeOf(context)?.closeDrawer();
                  },
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 2),
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
                    decoration: BoxDecoration(
                      color: isActive ? c.surfaceStrong : null,
                      border: isActive ? Border.all(color: c.borderSoft) : null,
                      borderRadius: BorderRadius.circular(11),
                    ),
                    child: Row(children: [
                      Icon(Icons.history, size: 14, color:c.text2.withValues(alpha: 0.7)),
                      const SizedBox(width: 9),
                      Expanded(
                        child: Text(s.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                                fontSize: 13,
                                color: isActive ? c.text1 : c.text2,
                                fontWeight: isActive ? FontWeight.w600 : FontWeight.normal)),
                      ),
                    ]),
                  ),
                );
              },
            ),
          ),
          Container(
            padding: const EdgeInsets.only(top: 10),
            decoration: BoxDecoration(border: Border(top: BorderSide(color: c.borderSoft))),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              InkWell(
                borderRadius: BorderRadius.circular(11),
                onTap: () => setState(() => _settingsOpen = !_settingsOpen),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
                  child: Row(children: [
                    Icon(Icons.settings_outlined, size: 15, color: c.text2),
                    const SizedBox(width: 9),
                    Text('Settings', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: c.text2)),
                  ]),
                ),
              ),
              if (_settingsOpen) ...[
                _SettingsRow(
                  c: c,
                  label: 'Stream responses',
                  value: settings.streamResponses,
                  onChanged: (_) => settings.toggleStream(),
                ),
                _SettingsRow(
                  c: c,
                  label: 'Sound effects',
                  value: settings.soundEffects,
                  onChanged: (_) => settings.toggleSound(),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(10, 6, 10, 2),
                  child: Text(
                    'Light.ai runs entirely on this device. No accounts, no servers, no analytics — ever.',
                    style: TextStyle(fontSize: 11, color: c.text3, height: 1.5),
                  ),
                ),
              ],
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Appearance', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: c.text2)),
                    Switch(
                      value: settings.themeMode == ThemeMode.dark,
                      onChanged: (_) => settings.toggleTheme(),
                      activeThumbColor: c.accentSolid,
                    ),
                  ],
                ),
              ),
            ]),
          ),
        ],
      ),
    );
  }
}

class _Brand extends StatelessWidget {
  final LightColors c;
  const _Brand({required this.c});
  @override
  Widget build(BuildContext context) {
    return Row(children: [
      Container(
        width: 36, height: 36,
        decoration: BoxDecoration(gradient: c.accentGradient, borderRadius: BorderRadius.circular(11)),
        child: const Icon(Icons.auto_awesome, size: 18, color: Colors.white),
      ),
      const SizedBox(width: 10),
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Light.ai', style: TextStyle(fontFamily: 'Fraunces', fontSize: 19, fontWeight: FontWeight.w600, color: c.text1)),
        Text('Local intelligence', style: TextStyle(fontSize: 11, color: c.text3)),
      ]),
    ]);
  }
}

class _NewChatButton extends StatelessWidget {
  final LightColors c;
  final VoidCallback onTap;
  const _NewChatButton({required this.c, required this.onTap});
  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: onTap,
      icon: const Icon(Icons.add, size: 16),
      label: const Text('New chat'),
      style: OutlinedButton.styleFrom(
        foregroundColor: c.text1,
        backgroundColor: c.surfaceStrong,
        side: BorderSide(color: c.borderSoft),
        padding: const EdgeInsets.symmetric(vertical: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    );
  }
}

class _ModelCard extends StatelessWidget {
  final LightColors c;
  final LlmModelInfo? info;
  final bool open;
  final VoidCallback onTap;
  const _ModelCard({required this.c, required this.info, required this.open, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final ready = info?.status == LoadStatus.ready;
    final loading = info?.status == LoadStatus.loading;
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(13),
        decoration: BoxDecoration(
          color: c.surfaceStrong,
          border: Border.all(color: c.borderSoft),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Container(
              width: 7, height: 7,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: loading ? c.statusLoading : (ready ? c.statusReady : c.text3),
              ),
            ),
            const SizedBox(width: 7),
            Text('MODEL', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1.2, color: c.text3)),
            const Spacer(),
            AnimatedRotation(
              turns: open ? 0.5 : 0,
              duration: const Duration(milliseconds: 250),
              child: Icon(Icons.keyboard_arrow_down, size: 16, color: c.text3),
            ),
          ]),
          const SizedBox(height: 7),
          Text(info?.displayName ?? 'No model loaded',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: c.text1)),
          const SizedBox(height: 6),
          if (info != null)
            Row(children: [
              _Badge(c: c, label: info!.quantLabel),
              const SizedBox(width: 8),
              Text(info!.sizeLabel, style: TextStyle(fontSize: 11.5, color: c.text3)),
              const SizedBox(width: 8),
              _Badge(c: c, label: info!.kind == ModelKind.vlm ? 'VLM' : 'LLM'),
            ])
          else
            Text('Tap to import a .gguf file', style: TextStyle(fontSize: 11.5, color: c.text3)),
          if (info?.errorMessage != null)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(info!.errorMessage!, style: const TextStyle(fontSize: 11, color: Colors.redAccent)),
            ),
        ]),
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  final LightColors c;
  final String label;
  const _Badge({required this.c, required this.label});
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
        color: c.surface,
        border: Border.all(color: c.borderSoft),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(label, style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.bold, color: c.text2)),
    );
  }
}

class _ModelSwitcher extends StatelessWidget {
  final LightColors c;
  const _ModelSwitcher({required this.c});

  @override
  Widget build(BuildContext context) {
    final chat = context.watch<ChatProvider>();
    return Container(
      margin: const EdgeInsets.only(top: 8, bottom: 14),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        ...chat.library.map((m) {
          final active = chat.modelManager.activeInfo?.id == m.id;
          return InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: () => chat.selectModel(m),
            child: Container(
              margin: const EdgeInsets.only(bottom: 4),
              padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 9),
              decoration: BoxDecoration(
                color: active ? c.surfaceStrong : null,
                border: active ? Border.all(color: c.borderSoft) : null,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(children: [
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(m.displayName, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: c.text1)),
                    Text('${m.quantLabel} · ${m.sizeLabel}${m.mmprojPath != null ? ' · VLM' : ''}',
                        style: TextStyle(fontSize: 11, color: c.text3)),
                  ]),
                ),
                if (!active)
                  IconButton(
                    icon: Icon(Icons.image_outlined, size: 16, color: c.text3),
                    tooltip: 'Attach mmproj (enable vision)',
                    onPressed: () => chat.attachMmprojToLastImported(m),
                  ),
              ]),
            ),
          );
        }),
        const SizedBox(height: 4),
        OutlinedButton.icon(
          onPressed: chat.importModel,
          icon: const Icon(Icons.upload_file, size: 15),
          label: const Text('Import .gguf'),
          style: OutlinedButton.styleFrom(
            foregroundColor: c.text2,
            side: BorderSide(color: c.borderSoft),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
      ]),
    );
  }
}

class _SettingsRow extends StatelessWidget {
  final LightColors c;
  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;
  const _SettingsRow({required this.c, required this.label, required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        Text(label, style: TextStyle(fontSize: 12.5, color: c.text2)),
        Switch(value: value, onChanged: onChanged, activeThumbColor: c.accentSolid),
      ]),
    );
  }
}
