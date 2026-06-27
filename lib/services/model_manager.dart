import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';

import '../models/llm_model_info.dart';

/// STUBBED inference layer. No native llama.cpp package wired in yet —
/// every currently-available Flutter/GGUF package was either hours-old
/// and broken (llamafu, lib_llama_cpp) or required a manually-built native
/// library (llama_cpp_dart 0.2.2, the actually mature option). Rather than
/// block the whole app on that decision, this keeps every other screen
/// (model import, chat history, theming, the composer) fully working and
/// testable on a real device right now.
///
/// Swap this for a real implementation later: keep the same public surface
/// (`load`, `unload`, `generateStream`, `isReady`, `activeInfo`) so nothing
/// in `chat_provider.dart` or the UI needs to change when you do.
class ModelManager extends ChangeNotifier {
  LlmModelInfo? _activeInfo;

  LlmModelInfo? get activeInfo => _activeInfo;
  bool get isReady => _activeInfo?.status == LoadStatus.ready;

  static const int _maxRecommendedBytes = 5 * 1024 * 1024 * 1024; // 5 GB

  Future<bool> _looksLikeGguf(String path) async {
    try {
      final file = File(path);
      final raf = await file.open();
      final header = await raf.read(4);
      await raf.close();
      return header.length == 4 &&
          header[0] == 0x47 &&
          header[1] == 0x47 &&
          header[2] == 0x55 &&
          header[3] == 0x46;
    } catch (_) {
      return false;
    }
  }

  Future<void> load(LlmModelInfo info, {int contextSize = 2048}) async {
    info.status = LoadStatus.loading;
    info.errorMessage = null;
    notifyListeners();

    if (info.sizeBytes > _maxRecommendedBytes) {
      info.status = LoadStatus.error;
      info.errorMessage =
          'Model is ${info.sizeLabel} — larger than the recommended mobile '
          'budget. Pick a smaller quantization (Q4_K_M / Q5_K_M) to avoid '
          'out-of-memory crashes.';
      notifyListeners();
      return;
    }

    if (!await _looksLikeGguf(info.path)) {
      info.status = LoadStatus.error;
      info.errorMessage = 'File does not look like a valid GGUF model.';
      notifyListeners();
      return;
    }

    await unload();
    await Future.delayed(const Duration(milliseconds: 600)); // simulated load time
    _activeInfo = info;
    info.status = LoadStatus.ready;
    notifyListeners();
  }

  Future<void> unload() async {
    if (_activeInfo != null) {
      _activeInfo!.status = LoadStatus.notLoaded;
    }
    _activeInfo = null;
  }

  /// Echoes a placeholder response, streamed word-by-word so the typing
  /// indicator / streaming bubble UI can be verified end-to-end without
  /// real inference wired in yet.
  Stream<String> generateStream({
    required String prompt,
    List<String> imagePaths = const [],
    double temperature = 0.8,
    int maxTokens = 512,
  }) {
    if (_activeInfo == null) {
      throw StateError('No model loaded.');
    }
    final reply =
        '[stub response — no inference engine wired in yet] You said: "$prompt"';
    return _streamWords(reply);
  }

  Stream<String> _streamWords(String text) async* {
    for (final word in text.split(' ')) {
      await Future.delayed(const Duration(milliseconds: 60));
      yield '$word ';
    }
  }

  @override
  void dispose() {
    unload();
    super.dispose();
  }
}