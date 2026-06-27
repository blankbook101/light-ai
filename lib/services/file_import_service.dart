import 'dart:io';

import 'package:file_picker/file_picker.dart';

import '../models/llm_model_info.dart';

/// Handles picking .gguf (and optional .mmproj) files from device storage.
/// Models are referenced in place by path — we deliberately do NOT copy
/// multi-gigabyte files into app storage, to avoid doubling disk usage.
class FileImportService {
  Future<LlmModelInfo?> pickModel() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.any,
      allowMultiple: false,
      withData: false,
    );
    if (result == null || result.files.isEmpty) return null;
    final picked = result.files.single;
    final path = picked.path;
    if (path == null) return null;

    if (!path.toLowerCase().endsWith('.gguf')) {
      throw const FormatException('Please select a .gguf model file.');
    }

    final file = File(path);
    final size = await file.length();
    final name = path.split(Platform.pathSeparator).last;

    return LlmModelInfo(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      displayName: name.replaceAll('.gguf', ''),
      path: path,
      sizeBytes: size,
    );
  }

  /// Attaches a multimodal projector (mmproj) file to an existing model,
  /// which is what promotes it from a text-only LLM to a VLM in this app.
  Future<String?> pickMmproj() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.any,
      allowMultiple: false,
      withData: false,
    );
    if (result == null || result.files.isEmpty) return null;
    final path = result.files.single.path;
    if (path == null || !path.toLowerCase().endsWith('.gguf')) {
      throw const FormatException('Please select a .gguf mmproj file.');
    }
    return path;
  }
}
