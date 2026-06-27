import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/chat_message.dart';
import '../models/llm_model_info.dart';
import '../services/file_import_service.dart';
import '../services/model_manager.dart';
import '../services/storage_service.dart';

class ChatProvider extends ChangeNotifier {
  final ModelManager modelManager;
  final StorageService storage = StorageService.instance;
  final FileImportService importer = FileImportService();

  List<LlmModelInfo> library = [];
  List<ChatSession> sessions = [];
  ChatSession? active;

  StreamSubscription<String>? _genSub;

  ChatProvider({required this.modelManager}) {
    modelManager.addListener(notifyListeners);
    _bootstrap();
  }

  Future<void> _bootstrap() async {
    library = await storage.loadModels();
    sessions = await storage.loadSessions();
    notifyListeners();
  }

  Future<void> importModel() async {
    final info = await importer.pickModel();
    if (info == null) return;
    library.add(info);
    await storage.saveModel(info);
    notifyListeners();
  }

  Future<void> attachMmprojToLastImported(LlmModelInfo model) async {
    final path = await importer.pickMmproj();
    if (path == null) return;
    model.mmprojPath = path;
    await storage.saveModel(model);
    notifyListeners();
  }

  Future<void> selectModel(LlmModelInfo info) => modelManager.load(info);

  void startNewChat() {
    active = ChatSession(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      title: 'New chat',
    );
    notifyListeners();
  }

  void openSession(ChatSession s) {
    active = s;
    notifyListeners();
  }

  Future<void> send(String text, {List<String> imagePaths = const []}) async {
    if (!modelManager.isReady) {
      throw StateError('Load a model before sending a message.');
    }
    active ??= ChatSession(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      title: text.length > 40 ? '${text.substring(0, 40)}…' : text,
    );
    if (!sessions.contains(active)) {
      sessions.insert(0, active!);
      await storage.saveSession(active!);
    }

    final userMsg = ChatMessage(
      id: '${DateTime.now().microsecondsSinceEpoch}-u',
      role: ChatRole.user,
      text: text,
    );
    active!.messages.add(userMsg);
    await storage.appendMessage(active!.id, userMsg);
    notifyListeners();

    final assistantMsg = ChatMessage(
      id: '${DateTime.now().microsecondsSinceEpoch}-a',
      role: ChatRole.assistant,
      text: '',
      isStreaming: true,
    );
    active!.messages.add(assistantMsg);
    notifyListeners();

    final buffer = StringBuffer();
    await _genSub?.cancel();
    final stream = modelManager.generateStream(
      prompt: text,
      imagePaths: imagePaths,
    );
    final completer = Completer<void>();
    _genSub = stream.listen(
      (chunk) {
        buffer.write(chunk);
        assistantMsg.text = buffer.toString();
        notifyListeners();
      },
      onError: (e) {
        assistantMsg.text = 'Error generating response: $e';
        assistantMsg.isStreaming = false;
        notifyListeners();
        if (!completer.isCompleted) completer.complete();
      },
      onDone: () {
        assistantMsg.isStreaming = false;
        notifyListeners();
        if (!completer.isCompleted) completer.complete();
      },
    );
    await completer.future;
    await storage.appendMessage(active!.id, assistantMsg);
  }

  void stopGenerating() {
    _genSub?.cancel();
  }

  @override
  void dispose() {
    _genSub?.cancel();
    modelManager.removeListener(notifyListeners);
    super.dispose();
  }
}
