// ignore_for_file: avoid_print

import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:promys/ads/admob_manager.dart';
import 'package:purchases_ui_flutter/purchases_ui_flutter.dart';

import '../custom/custom_colors.dart';
import '../helper/check_user.dart';
import '../helper/user_prefs.dart';

class HomeView extends StatefulWidget {
  const HomeView({super.key});

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> with CheckUser {
  List prompts = [];
  List categories = [];
  Map homeSections = {};
  String searchQuery = "";
  bool _statusUser = false;
  bool _isPaywallOpen = false;
  int userCredit = 0;

  Future<void> _checkSubscriptionStatus() async {
    final isSubscribed = await checkUserSubscription(
      forceRefresh: false,
      onSuccess: () async {
        int currentCredit = UserPrefs.getCredit() ?? 0;

        if (currentCredit <= 10) {
          await UserPrefs.setCredit(500);
          currentCredit = 500;
        }

        if (mounted) {
          setState(() {
            _statusUser = true;
            userCredit = currentCredit;
          });
        }
      },
      onFailed: () async {
        if (mounted) setState(() => _statusUser = false);
        _handlePurchase();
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
    loadJson();
  }

  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> loadJson() async {
    try {
      final response = await http
          .get(Uri.parse('https://jsteamdeveloper.com/promys/prompt_data.json'))
          .timeout(const Duration(seconds: 10));

      final decoded = json.decode(response.body);

      setState(() {
        prompts = decoded['prompts'] ?? [];
        categories = decoded['categories'] ?? [];
        homeSections = decoded['home_sections'] ?? {};
      });
    } catch (e) {
      print("Error: $e");
    }
  }

  List getAllPrompts() {
    List all = [];

    // from main prompts
    all.addAll(prompts);

    // from categories
    for (var cat in categories) {
      if (cat['items'] != null) {
        for (var item in cat['items']) {
          all.add({
            ...item,
            'category_id': cat['id'],
            'category_title': cat['title'],
          });
        }
      }
    }

    return all;
  }

  List<Map<String, dynamic>> getSectionPrompts(String section) {
    final ids = homeSections[section] ?? [];

    List<Map<String, dynamic>> result = [];

    for (var id in ids) {
      final match = prompts.where((p) => p['id'] == id);

      if (match.isNotEmpty) {
        result.add(match.first);
      } else {
        print("❌ Missing ID: $id");
      }
    }

    return result;
  }

  List filterPrompts(List list) {
    if (searchQuery.isEmpty) return list;

    final words = searchQuery.toLowerCase().trim().split(RegExp(r'\s+'));

    return list.where((p) {
      final text = "${p['title']} ${p['description']}".toLowerCase();

      // ✅ match ANY word
      return words.any((word) => text.contains(word));
    }).toList();
  }

  Map<String, dynamic> getPromptById(String id) {
    return prompts.firstWhere((p) => p['id'] == id);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: CustomColors.colorBackground,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(),
              const SizedBox(height: 16),
              _buildSearch(),
              const SizedBox(height: 20),

              // 🔥 ONLY THIS PART CHANGES
              Expanded(
                child: searchQuery.isNotEmpty
                    ? _buildSearchResult()
                    : _buildHomeContent(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSearchResult() {
    final results = filterPrompts(getAllPrompts());

    if (results.isEmpty) {
      return const Center(
        child: Text(
          "No results found 😢",
          style: TextStyle(color: Colors.white70),
        ),
      );
    }

    return ListView.builder(
      itemCount: results.length,
      itemBuilder: (context, index) {
        final item = results[index];
        final isLocked = index >= 5; // 🔥 0–4 free, 5+ locked

        final category = categories.firstWhere(
          (c) => c['id'] == item['category_id'],
          orElse: () => {'title': 'Unknown'},
        );

        return InkWell(
          onTap: () {
            Navigator.pushNamed(
              context,
              '/promptDetail',
              arguments: {'item': item, 'isLocked': isLocked},
            );
          },
          child: Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: CustomColors.colorBgCard,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 🔥 CATEGORY NAME
                Text(
                  category['title'],
                  style: const TextStyle(color: Colors.grey, fontSize: 12),
                ),
                const SizedBox(height: 6),

                // 🔥 TITLE
                Text(
                  item['title'],
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 6),

                // 🔥 DESCRIPTION
                Text(
                  item['prompt'],
                  style: const TextStyle(color: CustomColors.colorTextPrompt),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildHomeContent() {
    return ListView(
      children: [
        _sectionTitle('New Prompts'),
        const SizedBox(height: 10),
        _horizontalList(filterPrompts(getSectionPrompts("new"))),

        const SizedBox(height: 20),

        _sectionTitle('Popular Prompts'),
        const SizedBox(height: 10),
        _horizontalList(filterPrompts(getSectionPrompts("popular"))),

        const SizedBox(height: 20),

        _sectionTitle('Categories'),
        const SizedBox(height: 10),
        _categoryList(),
      ],
    );
  }

  Widget _buildHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Image.asset('assets/top_bar_logo.png', height: 64),
        Row(
          children: [
            InkWell(
              onTap: () => Navigator.pushNamed(context, '/savedPrompts'),
              child: Image.asset('assets/saved.png', height: 28),
            ),
            const SizedBox(width: 16),
            InkWell(
              onTap: () => Navigator.pushNamed(context, '/setting'),
              child: Image.asset('assets/setting.png', height: 28),
            ),
            const SizedBox(width: 16),
            InkWell(
              onTap: () {
                _statusUser == false ? showCreditDialog(context) : null;
              },
              child: CircleAvatar(
                radius: 18,
                backgroundColor: Colors.white,
                child: Text(
                  '$userCredit',
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.black,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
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

  Widget _buildSearch() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: CustomColors.colorBgSearchBar,
        borderRadius: BorderRadius.circular(12),
      ),
      child: TextField(
        controller: _searchController, // ✅ IMPORTANT
        style: const TextStyle(color: Colors.white),
        onChanged: (value) {
          setState(() {
            searchQuery = value.toLowerCase();
          });
        },
        decoration: InputDecoration(
          icon: const Icon(Icons.search, color: Colors.white),
          hintText: 'search prompt',
          hintStyle: const TextStyle(color: Colors.grey),
          border: InputBorder.none,
          suffixIcon: searchQuery.isNotEmpty
              ? IconButton(
                  icon: const Icon(Icons.close, color: Colors.white),
                  onPressed: () {
                    _searchController.clear();
                    setState(() {
                      searchQuery = "";
                    });
                  },
                )
              : null,
        ),
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        color: Colors.white,
        fontSize: 18,
        fontWeight: FontWeight.bold,
      ),
    );
  }

  Widget _horizontalList(List list) {
    return SizedBox(
      height: 130,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: list.length,
        itemBuilder: (context, index) {
          final item = list[index];
          final isLocked = index >= 5; // 🔥 0–4 free, 5+ locked

          return Container(
            width: 250,
            margin: const EdgeInsets.only(right: 12),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: CustomColors.colorBgCard,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  // ✅ THIS FIXES OVERFLOW
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item['title'] ?? '',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        item['prompt'] ?? '',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: CustomColors.colorTextPrompt,
                        ),
                      ),
                      const Spacer(),
                    ],
                  ),
                ),
                const SizedBox(width: 8), // spacing
                InkWell(
                  onTap: () {
                    Navigator.pushNamed(
                      context,
                      '/promptDetail',
                      arguments: {'item': item, 'isLocked': isLocked},
                    );
                  },
                  child: Image.asset('assets/next.png', height: 24),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _categoryList() {
    return ListView.builder(
      shrinkWrap: true, // ✅ FIX
      physics: const ClampingScrollPhysics(), // ✅ FIX
      itemCount: categories.length,
      itemBuilder: (context, index) {
        final cat = categories[index];

        final count = prompts
            .where((p) => p['category_id'] == cat['id'])
            .length;

        return InkWell(
          onTap: () {
            Navigator.pushNamed(
              context,
              '/categoryPrompts',
              arguments: {'category': cat, 'prompts': prompts},
            );
          },
          child: Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: CustomColors.colorBgCard,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        cat['title'],
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        cat['description'],
                        style: const TextStyle(
                          color: CustomColors.colorTextPrompt,
                        ),
                      ),
                    ],
                  ),
                ),
                CircleAvatar(
                  radius: 16,
                  backgroundColor: CustomColors.colorBgTotalIndicator,
                  child: Text(
                    '$count',
                    style: const TextStyle(fontSize: 12, color: Colors.white),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
