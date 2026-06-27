enum ModelKind { llm, vlm }

enum LoadStatus { notLoaded, loading, ready, error }

/// Describes one GGUF model the user has imported, plus an optional mmproj
/// (multimodal projector) file that promotes it from LLM to VLM.
class LlmModelInfo {
  final String id;
  String displayName;
  final String path;
  String? mmprojPath;
  final int sizeBytes;
  LoadStatus status;
  String? errorMessage;

  LlmModelInfo({
    required this.id,
    required this.displayName,
    required this.path,
    this.mmprojPath,
    required this.sizeBytes,
    this.status = LoadStatus.notLoaded,
    this.errorMessage,
  });

  ModelKind get kind => mmprojPath != null ? ModelKind.vlm : ModelKind.llm;

  String get sizeLabel {
    final mb = sizeBytes / (1024 * 1024);
    if (mb < 1024) return '${mb.toStringAsFixed(0)} MB';
    return '${(mb / 1024).toStringAsFixed(1)} GB';
  }

  /// Best-effort quant label parsed from the filename (e.g. "Q4_K_M"),
  /// since GGUF metadata reading is left to llamafu at load time.
  String get quantLabel {
    final match = RegExp(r'(Q\d_[KM0_S]+|F16|F32)', caseSensitive: false)
        .firstMatch(path);
    return match?.group(0)?.toUpperCase() ?? '—';
  }
}
