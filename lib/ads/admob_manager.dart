import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

class AdmobManager {
  static final AdmobManager _instance = AdmobManager._internal();

  bool _adsEnabled = true;
  void setAdsEnabled(bool value) {
    _adsEnabled = value;
    log('Ads Enabled: $_adsEnabled');
  }
  bool get adsEnabled => _adsEnabled;

  // Ad Unit ID
  late String bannerAdUnitId;
  late String interstitialAdUnitId;
  late String rewardedAdUnitId;
  late String nativeAdUnitId;

  BannerAd? _bannerAd;
  InterstitialAd? _interstitialAd;
  RewardedAd? _rewardedAd;
  NativeAd? _nativeAdMedium;
  NativeAd? _nativeAdSmall;

  bool _isNativeAdSmallLoaded = false;
  bool _isNativeAdMediumLoaded = false;
  int _rewardedRetryCount = 0;
  final int _maxRetryCount = 3;

  AdmobManager._internal();

  factory AdmobManager() {
    return _instance;
  }

  // Initialize with dynamic Ad Unit IDs
  void initializeAdUnits({
    required String bannerId,
    required String interstitialId,
    required String rewardedId,
    required String nativeId,
  }) {
    bannerAdUnitId = bannerId;
    interstitialAdUnitId = interstitialId;
    rewardedAdUnitId = rewardedId;
    nativeAdUnitId = nativeId;

    MobileAds.instance.initialize();

    loadInterstitialAd();
    loadRewardedAd();
  }

  // ------------------- Banner Ad -------------------
  Future<void> loadAdaptiveBannerAd() async {
    if (!_adsEnabled) return;

    final width =
    MediaQueryData.fromView(
      WidgetsBinding.instance.platformDispatcher.views.first,
    ).size.width.toInt();

    final adSize =
    await AdSize.getCurrentOrientationAnchoredAdaptiveBannerAdSize(width);

    if (adSize == null) return;

    _bannerAd = BannerAd(
      adUnitId: bannerAdUnitId,
      size: adSize,
      request: const AdRequest(),
      listener: const BannerAdListener(),
    )..load();
  }

  Widget getBannerWidget() {
    if (!_adsEnabled) return const SizedBox.shrink();

    return _bannerAd != null
        ? Container(
      alignment: Alignment.center,
      width: _bannerAd!.size.width.toDouble(),
      height: _bannerAd!.size.height.toDouble(),
      child: AdWidget(ad: _bannerAd!),
    )
        : const SizedBox.shrink();
  }


  void disposeBanner() {
    _bannerAd?.dispose();
    _bannerAd = null;
  }

  // ------------------- Interstitial Ad -------------------
  void loadInterstitialAd() {
    if (!_adsEnabled) return;

    InterstitialAd.load(
      adUnitId: interstitialAdUnitId,
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) => _interstitialAd = ad,
        onAdFailedToLoad: (error) {
          log('Interstitial failed to load: $error');
          _interstitialAd = null;
        },
      ),
    );
  }

  void showInterstitialAd({VoidCallback? onAdShownOrFailed}) {
    if (!_adsEnabled) {
      onAdShownOrFailed?.call();
      return;
    }

    if (_interstitialAd != null) {
      _interstitialAd!.fullScreenContentCallback =
          FullScreenContentCallback(
            onAdDismissedFullScreenContent: (ad) {
              ad.dispose();
              loadInterstitialAd();
              onAdShownOrFailed?.call();
            },
            onAdFailedToShowFullScreenContent: (ad, error) {
              ad.dispose();
              _interstitialAd = null;
              onAdShownOrFailed?.call();
            },
          );
      _interstitialAd!.show();
      _interstitialAd = null;
    } else {
      onAdShownOrFailed?.call();
    }
  }


  void disposeInterstitialAd() {
    _interstitialAd?.dispose();
    _interstitialAd = null;
  }

  // ------------------- Rewarded Ad -------------------
  void loadRewardedAd() {
    if (!_adsEnabled) return;

    RewardedAd.load(
      adUnitId: rewardedAdUnitId,
      request: const AdRequest(),
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: (ad) {
          _rewardedAd = ad;
          _rewardedRetryCount = 0; // reset on success
          log("Rewarded Ad loaded successfully");
        },
        onAdFailedToLoad: (error) {
          log('Rewarded Ad failed to load: $error');
          _rewardedAd = null;

          // Retry logic
          if (_rewardedRetryCount < _maxRetryCount) {
            _rewardedRetryCount++;
            Future.delayed(const Duration(seconds: 2), () {
              log("Retrying to load Rewarded Ad ($_rewardedRetryCount)...");
              loadRewardedAd();
            });
          } else {
            log("Max retry attempts reached. Stopping retry.");
          }
        },
      ),
    );
  }

  void showRewardedAd({
    required VoidCallback onAdFailedToShow,
    required VoidCallback onUserEarnedReward,
  }) {
    if (!_adsEnabled) {
      onAdFailedToShow();
      return;
    }

    if (_rewardedAd != null) {
      _rewardedAd!.fullScreenContentCallback = FullScreenContentCallback(
        onAdDismissedFullScreenContent: (ad) {
          ad.dispose();
          loadRewardedAd(); // Reload after display
        },
        onAdFailedToShowFullScreenContent: (ad, error) {
          log("Rewarded Ad failed to show: $error");
          ad.dispose();
          _rewardedAd = null;
          onAdFailedToShow();
        },
      );

      _rewardedAd!.show(
        onUserEarnedReward: (AdWithoutView ad, RewardItem reward) {
          log('User earned reward: ${reward.amount} ${reward.type}');
          onUserEarnedReward();
        },
      );

      _rewardedAd = null;
    } else {
      log("Rewarded ad is not ready");
      onAdFailedToShow();
    }
  }

  void disposeRewardedAd() {
    _rewardedAd?.dispose();
    _rewardedAd = null;
  }

  void loadNativeAdMedium() {
    _nativeAdMedium?.dispose();
    _nativeAdMedium = NativeAd(
      adUnitId: nativeAdUnitId, // or use a separate nativeAdUnitId
      listener: NativeAdListener(
        onAdLoaded: (ad) {
          log('Native Ad Medium Loaded');
          _isNativeAdMediumLoaded = true;
        },
        onAdFailedToLoad: (ad, error) {
          log('Native Ad Failed: $error');
          ad.dispose();
          _nativeAdMedium = null;
          _isNativeAdMediumLoaded = false;
        },
      ),
      request: const AdRequest(),
      // Styling
      nativeTemplateStyle: NativeTemplateStyle(
        // Required: Choose a template.
        templateType: TemplateType.medium,
        // Optional: Customize the ad's style.
        mainBackgroundColor: Colors.white,
        cornerRadius: 10.0,
        callToActionTextStyle: NativeTemplateTextStyle(
          textColor: Colors.white,
          backgroundColor: Colors.red,
          style: NativeTemplateFontStyle.monospace,
          size: 16.0,
        ),
        primaryTextStyle: NativeTemplateTextStyle(
          textColor: Colors.red,
          backgroundColor: Colors.cyan,
          style: NativeTemplateFontStyle.italic,
          size: 12.0,
        ),
        secondaryTextStyle: NativeTemplateTextStyle(
          textColor: Colors.green,
          backgroundColor: Colors.black,
          style: NativeTemplateFontStyle.bold,
          size: 12.0,
        ),
        tertiaryTextStyle: NativeTemplateTextStyle(
          textColor: Colors.brown,
          backgroundColor: Colors.amber,
          style: NativeTemplateFontStyle.normal,
          size: 12.0,
        ),
      ),
    )..load();
  }

  Widget getNativeAdMediumWidget() {
    if (_isNativeAdMediumLoaded && _nativeAdMedium != null) {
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


  void disposeNativeAdMedium() {
    _nativeAdMedium?.dispose();
    _nativeAdMedium = null;
    _isNativeAdMediumLoaded = false;
  }

  void loadNativeAdSmall() {
    _nativeAdSmall?.dispose();
    _nativeAdSmall = NativeAd(
      adUnitId: nativeAdUnitId, // You can use the same or a separate ad unit ID
      listener: NativeAdListener(
        onAdLoaded: (ad) {
          log('Small Native Ad Loaded');
          _isNativeAdSmallLoaded = true;
        },
        onAdFailedToLoad: (ad, error) {
          log('Small Native Ad Failed: $error');
          ad.dispose();
          _nativeAdSmall = null;
          _isNativeAdSmallLoaded = false;
        },
      ),
      request: const AdRequest(),
      nativeTemplateStyle: NativeTemplateStyle(
        templateType: TemplateType.small, // SMALL template
        mainBackgroundColor: Colors.white,
        cornerRadius: 8.0,
        callToActionTextStyle: NativeTemplateTextStyle(
          textColor: Colors.white,
          backgroundColor: Colors.blue,
          style: NativeTemplateFontStyle.bold,
          size: 14.0,
        ),
        primaryTextStyle: NativeTemplateTextStyle(
          textColor: Colors.black,
          backgroundColor: Colors.transparent,
          style: NativeTemplateFontStyle.normal,
          size: 14.0,
        ),
        secondaryTextStyle: NativeTemplateTextStyle(
          textColor: Colors.grey,
          backgroundColor: Colors.transparent,
          style: NativeTemplateFontStyle.italic,
          size: 12.0,
        ),
      ),
    )..load();
  }

  Widget getNativeAdSmallWidget() {
    return _isNativeAdSmallLoaded && _nativeAdSmall != null
        ? ConstrainedBox(
      constraints: const BoxConstraints(
        minWidth: 320,
        minHeight: 120,
        maxWidth: 400,
        maxHeight: 200,
      ),
      child: AdWidget(ad: _nativeAdSmall!),
    )
        : const SizedBox.shrink();
  }

  void disposeNativeAdSmall() {
    _nativeAdSmall?.dispose();
    _nativeAdSmall = null;
    _isNativeAdSmallLoaded = false;
  }

  /// Dispose all ads (call in `dispose()` of screen)
  void disposeAllNativeAds() {
    disposeNativeAdMedium();
    disposeNativeAdSmall();
  }
}
