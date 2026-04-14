// ignore_for_file: avoid_print

import 'package:flutter/material.dart';
import 'package:flutter_colorpicker/flutter_colorpicker.dart';
import 'package:hive_ce_flutter/adapters.dart';
import 'package:promys/custom/custom_colors.dart';
import 'package:purchases_ui_flutter/purchases_ui_flutter.dart';

import '../helper/check_user.dart';
import '../helper/saved_prompt_manager.dart';
import '../models/collection_model.dart';

class SavedPromptView extends StatefulWidget {
  const SavedPromptView({super.key});

  @override
  State<SavedPromptView> createState() => _SavedPromptViewState();
}

class _SavedPromptViewState extends State<SavedPromptView> with CheckUser {
  List<Map> prompts = [];
  List<CollectionModel> collections = []; // ✅ NOT Map

  bool _statusUser = false;
  bool _isPaywallOpen = false;

  Future<void> _checkSubscriptionStatus() async {
    final isSubscribed = await checkUserSubscription(
      forceRefresh: false,
      onSuccess: () async {
        if (mounted) {
          setState(() {
            _statusUser = true;
          });
        }
      },
      onFailed: () {
        if (mounted) setState(() => _statusUser = false);
      },
    );

    if (mounted) {
      setState(() => _statusUser = isSubscribed);
    }
  }

  Future<void> _handlePurchase() async {
    if (_isPaywallOpen) return;
    _isPaywallOpen = true;

    try {
      debugPrint("Presenting paywall...");
      await RevenueCatUI.presentPaywallIfNeeded('pro');

      final isSubscribed = await checkUserSubscription(
        forceRefresh: false, // no network delay
        onSuccess: () {
          if (mounted) setState(() => _statusUser = true);
        },
        onFailed: () {
          if (mounted) setState(() => _statusUser = false);
        },
      );

      debugPrint("Final verified status: $isSubscribed");
    } catch (e) {
      debugPrint("Paywall error: $e");
      if (mounted) setState(() => _statusUser = false);
    } finally {
      _isPaywallOpen = false;
    }
  }

  @override
  void initState() {
    super.initState();
    _checkSubscriptionStatus();
    loadData();
  }

  void loadData() {
    final raw = SavedPromptManager.getAllPrompts();

    prompts = raw.map<Map<String, dynamic>>((e) {
      return Map<String, dynamic>.from(e);
    }).toList();

    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: CustomColors.colorBackground,
      appBar: AppBar(
        title: const Text("Saved Prompt"),
        backgroundColor: CustomColors.colorBackground,
        elevation: 0,
        actions: [
          IconButton(
            onPressed: () {
              showCreateCollectionDialog(context);
            },
            icon: const Icon(Icons.add),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            _buildCollections(), // 🔹 top section
            _buildPromptList(), // 🔹 list section
          ],
        ),
      ),
    );
  }

  Widget _buildCollections() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Collections",
            style: TextStyle(color: Colors.white, fontSize: 16),
          ),

          const SizedBox(height: 12),

          /// 🔒 NOT PRO → Show Upgrade Card
          if (!_statusUser) _buildUpgradeCard(),

          /// ✅ PRO → Show Collections
          if (_statusUser)
            _buildCollectionList(),
        ],
      ),
    );
  }

  Widget _buildUpgradeCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: CustomColors.colorBgCard,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          const Text(
            "Upgrade to PRO to make collection prompt",
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.white),
          ),
          const SizedBox(height: 12),
          ElevatedButton(
            onPressed: () {
              _handlePurchase();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: CustomColors.colorBackgroundButtonOnboard,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: const Text(
              "Get Pro",
              style: TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCollectionList() {
    final box = Hive.box<CollectionModel>('collectionsBox');

    return ValueListenableBuilder(
      valueListenable: box.listenable(),
      builder: (context, Box<CollectionModel> box, _) {
        final collections = box.values.toList();

        if (collections.isEmpty) {
          return const Text(
            "No collections yet",
            style: TextStyle(color: Colors.white38),
          );
        }

        return SizedBox(
          height: 120, // ✅ REQUIRED for horizontal list
          child: ListView.builder(
            scrollDirection: Axis.horizontal, // ✅ IMPORTANT
            itemCount: collections.length,
            itemBuilder: (context, index) {
              final item = collections[index];

              return Container(
                width: 160,
                margin: const EdgeInsets.only(right: 12),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Color(item.colorValue),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Spacer(),
                    Text(
                      item.title,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      "0 prompts", // you can update later
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        );
      },
    );
  }

  Widget _collectionCard({
    required String title,
    required String count,
    required Color color,
  }) {
    return Container(
      width: 180,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Align(
            alignment: Alignment.topRight,
            child: Icon(Icons.close, size: 16, color: Colors.white),
          ),
          const Spacer(),
          Text(
            title,
            style: const TextStyle(color: Colors.white, fontSize: 14),
          ),
          const SizedBox(height: 4),
          Text(
            count,
            style: const TextStyle(color: Colors.white70, fontSize: 12),
          ),
          const Spacer(),
          const Align(
            alignment: Alignment.bottomRight,
            child: Icon(Icons.arrow_forward, color: Colors.white),
          ),
        ],
      ),
    );
  }

  Widget _buildPromptList() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Prompt List",
            style: TextStyle(color: Colors.white, fontSize: 16),
          ),

          const SizedBox(height: 12),

          ListView.builder(
            itemCount: prompts.length,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemBuilder: (context, index) {
              final item = prompts[index];
              return _promptItem(item);
            },
          ),
        ],
      ),
    );
  }

  Widget _promptItem(Map item) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: CustomColors.colorBgCard,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          /// 🔹 Title + Delete
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                item['title'],
                style: const TextStyle(color: Colors.white),
              ),
              GestureDetector(
                onTap: () {
                  SavedPromptManager.deletePrompt(item['id']);
                  loadData();
                },
                child: Image.asset('assets/close.png', width: 16, color: Colors.white),
              ),
            ],
          ),

          const SizedBox(width: 8),

          /// 🔹 Prompt text (truncate)
          Padding(
            padding: const EdgeInsets.only(right: 16.0),
            child: Text(
              item['prompt'],
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: Colors.white54, fontSize: 12),
            ),
          ),

          const SizedBox(height: 12),

          /// 🔹 Arrow
          InkWell(
            onTap: () {
              Navigator.pushNamed(
                context,
                '/promptDetail',
                arguments: {'item': item, 'isLocked': false},
              );
            },
            child: Align(
              alignment: Alignment.bottomRight,
              child: Image.asset('assets/next.png', width:24, color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  void showCreateCollectionDialog(BuildContext context) {
    final titleController = TextEditingController();
    final descController = TextEditingController();

    Color selectedColor = Colors.red;

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return Dialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFF1C1C1E),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      "Create Collection",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 16),

                    /// Title
                    TextField(
                      controller: titleController,
                      style: const TextStyle(color: Colors.white),
                      decoration: _inputDecoration("Title"),
                    ),

                    const SizedBox(height: 12),

                    /// Description
                    TextField(
                      controller: descController,
                      style: const TextStyle(color: Colors.white),
                      decoration: _inputDecoration("Description"),
                    ),

                    const SizedBox(height: 16),

                    /// Color Picker Button
                    Row(
                      children: [
                        const Text(
                          "Color",
                          style: TextStyle(color: Colors.white70),
                        ),
                        const Spacer(),
                        GestureDetector(
                          onTap: () {
                            showDialog(
                              context: context,
                              builder: (_) {
                                return AlertDialog(
                                  content: SingleChildScrollView(
                                    child: ColorPicker(
                                      pickerColor: selectedColor,
                                      onColorChanged: (color) {
                                        setState(() {
                                          selectedColor = color;
                                        });
                                      },
                                    ),
                                  ),
                                  actions: [
                                    TextButton(
                                      onPressed: () => Navigator.pop(context),
                                      child: const Text("Done"),
                                    ),
                                  ],
                                );
                              },
                            );
                          },
                          child: Container(
                            width: 30,
                            height: 30,
                            decoration: BoxDecoration(
                              color: selectedColor,
                              borderRadius: BorderRadius.circular(6),
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 20),

                    /// Buttons
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: const Text("Cancel"),
                        ),
                        const SizedBox(width: 8),
                        ElevatedButton(
                          onPressed: () async {
                            if (titleController.text.isEmpty) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text("Title required")),
                              );
                              return;
                            }

                            final box = Hive.box<CollectionModel>(
                              'collectionsBox',
                            );

                            final newCollection = CollectionModel(
                              title: titleController.text,
                              description: descController.text,
                              colorValue: selectedColor.value,
                            );

                            print("Before add: ${box.length}");

                            await box.add(newCollection);

                            print("After add: ${box.length}");

                            Navigator.pop(context);

                          },
                          child: const Text("Create"),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  InputDecoration _inputDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: Colors.white38),
      filled: true,
      fillColor: const Color(0xFF2C2C2E),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide.none,
      ),
    );
  }
}
