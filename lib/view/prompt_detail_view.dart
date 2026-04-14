import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:purchases_ui_flutter/purchases_ui_flutter.dart';
import 'package:share_plus/share_plus.dart';

import '../ads/admob_manager.dart';
import '../custom/custom_colors.dart';
import '../helper/check_user.dart';
import '../helper/user_prefs.dart';
import 'save_prompt_modal.dart';

class PromptDetailView extends StatefulWidget {
  const PromptDetailView({super.key});

  @override
  State<PromptDetailView> createState() => _PromptDetailViewState();
}

class _PromptDetailViewState extends State<PromptDetailView> with CheckUser {
  bool isUnlocked = false;
  bool isBookmarked = false;
  int userCredit = 10;
  bool isEditing = false;

  final TextEditingController _controller = TextEditingController();
  bool _isInit = false; // prevent re-run

  Map<String, dynamic>? prompt;
  bool isLocked = false; // ✅ add this

  int copyCount = 0;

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
      onFailed: () async {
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
    userCredit = UserPrefs.getCredit() ?? 0;
    _checkSubscriptionStatus();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    if (_isInit) return; // ✅ prevent multiple runs

    final args =
    ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;

    if (args != null) {
      prompt = args['item'];
      isLocked = args['isLocked'] ?? false;

     _updateText();
    }

    _isInit = true;
  }

  void _updateText() {
    final fullText = prompt?['prompt'] ?? '';

    _controller.text = (!isLocked || isUnlocked)
        ? fullText
        : _getPreviewText(fullText);
  }

  String _getPreviewText(String text) {
    if (text.length <= 30) return text;
    return '${text.substring(0, 30)}...';
  }

  void unlockPrompt() async {
    int currentCredit = UserPrefs.getCredit() ?? 0;

    if (currentCredit >= 2) {
      int newCredit = currentCredit - 2;

      await UserPrefs.setCredit(newCredit);

      setState(() {
        userCredit = newCredit;
        isUnlocked = true;
        _updateText();
      });
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Not enough credits")),
      );
    }
  }

  void copyPrompt() async {
    final text = _controller.text;

    Clipboard.setData(ClipboardData(text: text));

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Copied to clipboard")),
    );

    /// 🔹 Get stored values
    int copyCount = UserPrefs.getCopyCount() + 1;
    DateTime? lastAdTime = UserPrefs.getLastAdTime();

    /// 🔹 Save updated count
    await UserPrefs.setCopyCount(copyCount);

    /// 🔥 Ad Logic
    if (!_statusUser &&
        copyCount >= 2 &&
        (lastAdTime == null ||
            DateTime.now().difference(lastAdTime) > const Duration(seconds: 30))) {

      AdmobManager().showInterstitialAd();

      /// reset
      await UserPrefs.setCopyCount(0);
      await UserPrefs.setLastAdTime(DateTime.now());
    }
  }

  void sharePrompt() {
    final fullText = prompt?['prompt'] ?? '';

    // ❗ Prevent sharing locked content
    if (isLocked && !isUnlocked) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Unlock to share full content")),
      );
      return;
    }

    SharePlus.instance.share(ShareParams(text: fullText));
  }

  void _showSaveModal(BuildContext context, Map item) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => SavePromptModal(
        promptId: item['id'],
        title: item['title'],
        prompt: item['prompt'],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (prompt == null) {
      return const Scaffold(
        backgroundColor: CustomColors.colorBackground,
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final canAccess = !isLocked || isUnlocked;

    return Scaffold(
      backgroundColor: CustomColors.colorBackground,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            children: [
              const SizedBox(height: 10),

              /// Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    prompt!['title'] ?? '',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  _buildCreditBadge(),
                ],
              ),

              const SizedBox(height: 30),

              /// Prompt Card
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: CustomColors.colorBgCard,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: TextField(
                  controller: _controller,
                  maxLines: null,
                  enabled: canAccess && isEditing, // 🔒 disable if locked
                  style: TextStyle(
                    color: canAccess ? Colors.white : Colors.white.withValues(alpha: 0.5),
                  ),
                  decoration: const InputDecoration(
                    border: InputBorder.none,
                    isCollapsed: true,
                  ),
                ),
              ),

              const SizedBox(height: 20),

              GestureDetector(
                onTap: () {
                  if (isLocked && !isUnlocked) {
                    unlockPrompt();
                  } else {
                    copyPrompt(); // now copies edited text
                  }
                },
                child: Container(
                  width: double.infinity,
                  height: 50,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Center(
                    child: Text(
                      (isLocked && !isUnlocked)
                          ? "Unlock Prompt ( 2 credit )"
                          : "Copy Prompt",
                      style: const TextStyle(color: Colors.black),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 20),

              /// Actions
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildAction(
                    'assets/edit.png',
                    onTap: () {
                      if (!canAccess) return; // 🔒 block if locked
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text("You can edit prompt now")),
                      );
                      setState(() {
                        isEditing = true;
                      });
                    },
                  ),
                  const SizedBox(width: 16),
                  _buildAction(
                    isBookmarked ? 'assets/saved.png' : 'assets/saved.png',
                    onTap: () {
                      _showSaveModal(context, prompt!);
                    },
                  ),
                  const SizedBox(width: 16),
                  _buildAction('assets/share.png', onTap: sharePrompt),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCreditBadge() {
    return InkWell(
      onTap: () {
        _statusUser == false ? showCreditDialog(context) : null;
      },
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: const BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
        ),
        child: Text(
          "$userCredit",
          style: const TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  Widget _buildAction(String icon, {VoidCallback? onTap}) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          width: 70,
          height: 50,
          decoration: BoxDecoration(
            color: CustomColors.colorBgCard,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Padding(
            padding: const EdgeInsets.all(12.0),
            child: Image.asset(icon, color: Colors.white, height: 24),
          ),
        ),
      ),
    );
  }

  Future<void> _addCredit(int amount) async {
    int current = UserPrefs.getCredit() ?? 0;
    int updated = current + amount;

    await UserPrefs.setCredit(updated);

    if (mounted) {
      setState(() {
        userCredit = updated;
      });
    }
  }

  void showCreditDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (context) {
        return Dialog(
          backgroundColor: Colors.transparent,
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: CustomColors.colorBgCard,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                /// Close button
                Align(
                  alignment: Alignment.topRight,
                  child: GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: const Icon(Icons.close, color: Colors.white),
                  ),
                ),

                const SizedBox(height: 8),

                /// Title
                const Text(
                  "Watch Ads\n to Get Extra 2 Credit",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),

                const SizedBox(height: 20),

                /// Buttons Row
                Row(
                  children: [
                    /// Watch Now
                    Expanded(
                      child: InkWell(
                        onTap: () {
                          Navigator.pop(context);
                          AdmobManager().showRewardedAd(
                            onAdFailedToShow: () {
                              AdmobManager().showInterstitialAd(
                                onAdShownOrFailed: () async {
                                  await _addCredit(2);
                                },
                              );
                            },
                            onUserEarnedReward: () async {
                              await _addCredit(2);
                            },
                          );
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          decoration: BoxDecoration(
                            color: const Color(0xFF3B5BFF),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: const [
                              Icon(Icons.play_arrow, color: Colors.white),
                              SizedBox(width: 6),
                              Text(
                                "Watch Now",
                                style: TextStyle(color: Colors.white),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(width: 12),

                    /// Get Pro
                    Expanded(
                      child: InkWell(
                        onTap: () {
                          Navigator.pop(context);
                          _handlePurchase();
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          decoration: BoxDecoration(
                            color: const Color(0xFF3B5BFF),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: const [
                              Icon(
                                Icons.workspace_premium,
                                color: Colors.white,
                              ),
                              SizedBox(width: 6),
                              Text(
                                "Get Pro",
                                style: TextStyle(color: Colors.white),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
