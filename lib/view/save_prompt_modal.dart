import 'package:flutter/material.dart';
import 'package:promys/custom/custom_colors.dart';

import '../helper/saved_prompt_manager.dart';

class SavePromptModal extends StatefulWidget {
  final String promptId;
  final String prompt;
  final String title;

  const SavePromptModal({
    super.key,
    required this.promptId,
    required this.prompt, required this.title,
  });

  @override
  State<SavePromptModal> createState() => _SavePromptModalState();
}

class _SavePromptModalState extends State<SavePromptModal> {
  String? selectedCollectionId;

  @override
  void initState() {
    super.initState();
    selectedCollectionId = ''; // auto select
  }

  @override
  Widget build(BuildContext context) {
    final collections = []; // 👉 next step we connect Hive

    final promptCount = SavedPromptManager.getAllPrompts().length;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: const BoxDecoration(
        color: CustomColors.colorBackground,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [

            /// 🔹 Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  "Saved to..",
                  style: TextStyle(fontSize: 18, color: Colors.white),
                ),
                GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: const Icon(Icons.close, color: Colors.white),
                )
              ],
            ),

            const SizedBox(height: 20),

            /// 🔹 Default Prompt List
            _buildItem(
              title: "Prompt List",
              count: "$promptCount Prompt",
              isSelected: selectedCollectionId == '',
              onTap: () {
                setState(() => selectedCollectionId = '');
              },
            ),

            const Divider(color: Colors.white12),

            /// 🔹 Collections Title
            const Align(
              alignment: Alignment.centerLeft,
              child: Text(
                "Collections",
                style: TextStyle(color: Colors.white54),
              ),
            ),

            const SizedBox(height: 10),

            /// 🔹 Collections List
            ...collections.map((c) {
              return _buildItem(
                title: c['name'],
                count: "${c['count']} Prompt",
                isSelected: selectedCollectionId == c['id'],
                onTap: () {
                  setState(() => selectedCollectionId = c['id']);
                },
              );
            }),

            const SizedBox(height: 20),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  SavedPromptManager.savePrompt(
                    promptId: widget.promptId,   // 🔥 pass from parent
                    title: widget.title,
                    prompt: widget.prompt,   // 🔥 pass from parent
                    collectionId: selectedCollectionId,
                  );

                  Navigator.pop(context);

                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Prompt saved")),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: CustomColors.colorBackgroundButtonOnboard,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text("Save", style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w700)),
              ),
            ),

            const SizedBox(height: 10),
          ],
        ),
      ),
    );
  }

  /// 🔹 Item UI
  Widget _buildItem({
    required String title,
    required String count,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      onTap: onTap,
      title: Text(title, style: const TextStyle(color: Colors.white)),
      subtitle: Text(count, style: const TextStyle(color: Colors.white54)),
      trailing: Icon(
        isSelected ? Icons.radio_button_checked : Icons.radio_button_off,
        color: Colors.white,
      ),
    );
  }
}