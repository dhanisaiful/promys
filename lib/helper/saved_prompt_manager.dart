import 'dart:math';

import 'package:hive_ce/hive.dart';

class SavedPromptManager {
  static final _box = Hive.box('saved_prompts');

  /// 🔹 Generate simple unique id
  static String _generateId() {
    return DateTime.now().millisecondsSinceEpoch.toString() +
        Random().nextInt(999).toString();
  }

  /// ✅ Save Prompt
  static void savePrompt({
    required String promptId,
    required String title,
    required String prompt,
    String? collectionId = '',
  }) {
    final id = _generateId();

    _box.put(id, {
      'id': id,
      'promptId': promptId,
      'title': title,
      'prompt': prompt,
      'collectionId': collectionId,
      'createdAt': DateTime.now().toIso8601String(),
    });
  }

  /// ✅ Get All Prompts
  static List<Map> getAllPrompts() {
    return _box.values.toList().cast<Map>();
  }

  /// ✅ Delete Prompt
  static void deletePrompt(String id) {
    _box.delete(id);
  }

  /// ✅ Check already saved (prevent duplicate)
  static bool isSaved(String promptId) {
    return _box.values.any((e) => e['promptId'] == promptId);
  }
}