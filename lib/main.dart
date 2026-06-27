import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'services/model_manager.dart';
import 'state/chat_provider.dart';
import 'state/settings_provider.dart';
import 'theme/app_theme.dart';
import 'screens/chat_screen.dart';

void main() {
  runApp(const LightApp());
}

class LightApp extends StatelessWidget {
  const LightApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => SettingsProvider()),
        ChangeNotifierProvider(create: (_) => ModelManager()),
        ChangeNotifierProxyProvider<ModelManager, ChatProvider>(
          create: (ctx) =>
              ChatProvider(modelManager: ctx.read<ModelManager>()),
          update: (ctx, manager, previous) =>
              previous ?? ChatProvider(modelManager: manager),
        ),
      ],
      child: Consumer<SettingsProvider>(
        builder: (context, settings, _) {
          return MaterialApp(
            title: 'Light.ai',
            debugShowCheckedModeBanner: false,
            theme: LightTheme.light(),
            darkTheme: LightTheme.dark(),
            themeMode: settings.themeMode,
            home: const ChatScreen(),
          );
        },
      ),
    );
  }
}
