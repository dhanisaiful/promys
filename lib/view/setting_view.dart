import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:in_app_review/in_app_review.dart';
import 'package:purchases_ui_flutter/purchases_ui_flutter.dart';
import 'package:share_plus/share_plus.dart';

import '../ads/admob_manager.dart';
import '../custom/custom_colors.dart';
import '../helper/check_user.dart';
import '../helper/constant.dart';

class SettingView extends StatefulWidget {
  const SettingView({super.key});

  @override
  State<SettingView> createState() => _SettingViewState();
}

class _SettingViewState extends State<SettingView> with CheckUser {
  bool _statusUser = false;

  bool _isPaywallOpen = false;

  NativeAd? _nativeAdMedium;
  bool _isNativeAdMediumLoaded = false;
  bool _isNativeAdMediumLoading = false;

  Future<void> _checkSubscriptionStatus() async {
    final isSubscribed = await checkUserSubscription(
      forceRefresh: false,
      onSuccess: () {
        if (mounted) setState(() => _statusUser = true);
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
    loadNativeAdMedium();
    _checkSubscriptionStatus();
  }

  void loadNativeAdMedium() {
    _nativeAdMedium?.dispose();

    setState(() {
      _isNativeAdMediumLoaded = false;
      _isNativeAdMediumLoading = true;
    });

    _nativeAdMedium = NativeAd(
      adUnitId: 'ca-app-pub-8294389639503376/5237481788',
      listener: NativeAdListener(
        onAdLoaded: (ad) {
          log('Native Ad Medium Loaded');
          setState(() {
            _isNativeAdMediumLoaded = true;
            _isNativeAdMediumLoading = false;
          });
        },
        onAdFailedToLoad: (ad, error) {
          log('Native Ad Failed to Load: $error');
          ad.dispose();
          setState(() {
            _nativeAdMedium = null;
            _isNativeAdMediumLoaded = false;
            _isNativeAdMediumLoading = false;
          });
        },
      ),
      request: const AdRequest(),
      nativeTemplateStyle: NativeTemplateStyle(
        templateType: TemplateType.medium,
        mainBackgroundColor: Colors.white,
        cornerRadius: 10.0,
        callToActionTextStyle: NativeTemplateTextStyle(
          textColor: Colors.cyan,
          backgroundColor: Colors.red,
          style: NativeTemplateFontStyle.monospace,
          size: 16.0,
        ),
        primaryTextStyle: NativeTemplateTextStyle(
          textColor: Colors.red,
          backgroundColor: Colors.cyan,
          style: NativeTemplateFontStyle.italic,
          size: 16.0,
        ),
        secondaryTextStyle: NativeTemplateTextStyle(
          textColor: Colors.green,
          backgroundColor: Colors.black,
          style: NativeTemplateFontStyle.bold,
          size: 16.0,
        ),
        tertiaryTextStyle: NativeTemplateTextStyle(
          textColor: Colors.brown,
          backgroundColor: Colors.amber,
          style: NativeTemplateFontStyle.normal,
          size: 16.0,
        ),
      ),
    )..load();
  }

  Widget getNativeAdMediumWidget() {
    if (_isNativeAdMediumLoading) {
      return const Padding(
        padding: EdgeInsets.all(16.0),
        child: Center(child: CircularProgressIndicator()),
      );
    } else if (_isNativeAdMediumLoaded && _nativeAdMedium != null) {
      return ConstrainedBox(
        constraints: const BoxConstraints(
          minWidth: 320,
          minHeight: 320,
          maxWidth: 400,
          maxHeight: 400,
        ),
        child: AdWidget(ad: _nativeAdMedium!),
      );
    } else {
      return const SizedBox.shrink();
    }
  }

  Widget _buildNativeAd() {
    return _statusUser == false ? getNativeAdMediumWidget() : const SizedBox();
  }

  @override
  void dispose() {
    _nativeAdMedium?.dispose();
    _isNativeAdMediumLoaded = false;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: CustomColors.colorBackground,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: SingleChildScrollView(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 8.0),
                  child: Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
                        onPressed: () => Navigator.pop(context),
                      ),
                      const Text(
                        'Setting',
                        style: TextStyle(color: CustomColors.colorTextWhite, fontSize: 20, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),

                // Header Row
                Container(
                  decoration: BoxDecoration(
                    color: CustomColors.colorBgCard,
                    borderRadius: BorderRadius.circular(12)
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(12.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            ShaderMask(
                              shaderCallback: (bounds) {
                                return CustomColors.gradientOnboarding.createShader(bounds);
                              },
                              child: Text(
                                'Promys', style: TextStyle( fontSize: 20, fontWeight: FontWeight.w800),
                                textAlign: TextAlign.center,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'PRO',
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
                                fontSize: 20,
                              ),
                            ),
                          ],
                        ),
                        Text(
                          'Get extra credit and Premium list prompt',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 8),
                        _statusUser == false
                            ? InkWell(
                          onTap: _handlePurchase,
                          child: Container(
                            decoration: BoxDecoration(
                              color: CustomColors.colorBackgroundButtonOnboard,
                              borderRadius: BorderRadius.circular(12)
                            ),
                            child: Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Image.asset(
                                    'assets/pro.png',
                                    height: 24,
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    'Get PRO',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w700,
                                      fontSize: 14,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        )
                            : const SizedBox(),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                AboutTile(
                  iconPath: 'assets/star.png',
                  title: 'Rate App',
                  onTap: () async {
                    await InAppReview.instance.openStoreListing(
                      appStoreId: AppStrings.appStoreID,
                    );
                  },
                ),
                Builder(
                  builder: (context) {
                    return AboutTile(
                      iconPath: 'assets/share_app.png',
                      title: 'Share App',
                      onTap: () async {
                        const String appLink =
                            'https://apps.apple.com/app/${AppStrings.appStoreID}';

                        const String textToShare =
                            'Check out this amazing app: $appLink';

                        final box = context.findRenderObject() as RenderBox;

                        await SharePlus.instance.share(
                          ShareParams(
                            text: textToShare,
                            sharePositionOrigin:
                            box.localToGlobal(Offset.zero) & box.size,
                          ),
                        );
                      },
                    );
                  },
                ),
                AboutTile(
                  iconPath: 'assets/about.png',
                  title: 'About App',
                  onTap: () {
                    _statusUser == true
                        ? Navigator.pushNamed(context, '/about')
                        : AdmobManager().showInterstitialAd(
                      onAdShownOrFailed:
                          () => Navigator.pushNamed(context, '/about'),
                    );
                  },
                ),
                AboutTile(
                  iconPath: 'assets/term.png',
                  title: 'Terms and Conditions',
                  onTap: () {
                    _statusUser == true
                        ? Navigator.pushNamed(context, '/terms')
                        : AdmobManager().showInterstitialAd(
                      onAdShownOrFailed:
                          () => Navigator.pushNamed(context, '/terms'),
                    );
                  },
                ),
                AboutTile(
                  iconPath: 'assets/privacy.png',
                  title: 'Privacy Policy',
                  onTap: () {
                    _statusUser == true
                        ? Navigator.pushNamed(context, '/privacy')
                        : AdmobManager().showInterstitialAd(
                      onAdShownOrFailed:
                          () => Navigator.pushNamed(context, '/privacy'),
                    );
                  },
                ),

                const SizedBox(height: 16),

                SafeArea(
                    child: _buildNativeAd()
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class AboutTile extends StatelessWidget {
  final String iconPath;
  final String title;
  final VoidCallback onTap;

  const AboutTile({
    required this.iconPath,
    required this.title,
    required this.onTap,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 8),
        child: Row(
          children: [
            Image.asset(iconPath, width: 24, fit: BoxFit.fitWidth),
            const SizedBox(width: 16),
            Text(title, style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w700))
          ],
        ),
      ),
    );
  }
}
