import 'dart:async';
import 'dart:developer' as dev;
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:movie_finder/functions/custom_ad_service.dart';
import 'package:movie_finder/functions/dynamic_ads_service.dart';
import 'package:movie_finder/functions/functions.dart';
import 'package:movie_finder/main.dart';
import 'package:movie_finder/models/ad_id_model.dart';
import 'package:movie_finder/widgets/custom_ad_widgets.dart';
import 'package:movie_finder/providers/purchase_controller.dart';

enum AdLoadState { notLoaded, loading, loaded }

class GoogleAdsController extends ChangeNotifier {
  DynamicAdIds? adIds;
  StreamSubscription<DynamicAdIds?>? _adIdsSub;

  bool isDevelopement = false;
  GoogleAdsController() {
    if (!isDevelopement) {
      getIds();
    }
  }

  void getIds() {
    _adIdsSub?.cancel();
    _adIdsSub = DynamicAdsService().getAdIds().listen((data) {
      if (data != null) {
        dev.log("hereeeee");
        adIds = data;
        notifyListeners();
      }
    });
  }

  @override
  void dispose() {
    _adIdsSub?.cancel();
    rewardedAd?.dispose();
    rewardedAd = null;
    super.dispose();
  }

  bool consentStatus = true;
  AnchoredAdaptiveBannerAdSize? size;

  Future fullBanner(BuildContext context) async {
    return await AdSize.getAnchoredAdaptiveBannerAdSize(
      Orientation.portrait,
      MediaQuery.of(context).size.width.truncate(),
    );
  }

  Future createBannerSize(BuildContext context) async {
    size = await fullBanner(context);
  }

  static AdRequest request = const AdRequest(
    keywords: <String>['foo', 'bar'],
    contentUrl: 'http://foo.com/bar.html',
    nonPersonalizedAds: true,
  );

  InterstitialAd? startInt;
  InterstitialAd? infoInt;
  RewardedAd? rewardedAd;
  AppOpenAd? openAd;

  int _startIntLoadAttempts = 0;
  int _infoIntLoadAttempts = 0;
  final int maxFailedLoadAttempts = 1;
  bool _isInterstitialBusy = false;
  bool _isRewardedBusy = false;

  /// Runs after AdActivity fully closes. Calling Navigator/Get during
  /// onAdDismissedFullScreenContent often fails while the activity / route
  /// transition is still locking the navigator.
  void _invokeAfterAdClosed(VoidCallback? onDismissed) {
    _isInterstitialBusy = false;
    if (onDismissed == null) return;
    Future<void>(() async {
      await Future<void>.delayed(const Duration(milliseconds: 250));
      await WidgetsBinding.instance.endOfFrame;
      try {
        onDismissed();
      } catch (e, st) {
        debugPrint('onDismissed after interstitial failed: $e\n$st');
      }
    });
  }

  // --- Waterfall Logic ---

  Future<void> showStartIntAd({VoidCallback? onDismissed}) async {
    if (PurchaseController.isAdFree) {
      onDismissed?.call();
      return;
    }
    if (_isInterstitialBusy) return;

    if (adIds != null && adIds!.startInt.status) {
      _isInterstitialBusy = true;
      showThemeToast('ad_loading'.tr);
      await ensureMobileAdsInitialized();
      if (PurchaseController.isAdFree) {
        _isInterstitialBusy = false;
        onDismissed?.call();
        return;
      }
      debugPrint("start int showed with id ${adIds!.startInt.adId}");
      InterstitialAd.load(
        adUnitId: adIds!.startInt.adId,
        request: request,
        adLoadCallback: InterstitialAdLoadCallback(
          onAdLoaded: (InterstitialAd ad) {
            debugPrint('\n$ad admob start InterstitialAd loaded');
            _startIntLoadAttempts = 0;
            ad.setImmersiveMode(true);
            ad.fullScreenContentCallback = FullScreenContentCallback(
              onAdShowedFullScreenContent: (InterstitialAd ad) =>
                  debugPrint('\nadmob start ad onAdShowedFullScreenContent.'),
              onAdDismissedFullScreenContent: (InterstitialAd ad) {
                debugPrint('$ad onAdDismissedFullScreenContent.');
                ad.dispose();
                _invokeAfterAdClosed(onDismissed);
              },
              onAdFailedToShowFullScreenContent:
                  (InterstitialAd ad, AdError error) {
                    debugPrint('$ad onAdFailedToShowFullScreenContent: $error');
                    ad.dispose();
                    _invokeAfterAdClosed(onDismissed);
                  },
            );
            ad.show();
          },
          onAdFailedToLoad: (LoadAdError error) {
            debugPrint('\nadmob start InterstitialAd failed to load: $error.');
            _isInterstitialBusy = false;
            _startIntLoadAttempts += 1;
            if (_startIntLoadAttempts <= maxFailedLoadAttempts) {
              showStartIntAd(onDismissed: onDismissed);
            } else {
              _startIntLoadAttempts = 0;
              _showCustomAd(onDismissed);
            }
          },
        ),
      );
    } else {
      _showCustomAd(onDismissed);
    }
  }

  Future<void> showInfoIntAd({VoidCallback? onDismissed}) async {
    if (PurchaseController.isAdFree) {
      onDismissed?.call();
      return;
    }
    if (_isInterstitialBusy) return;

    if (adIds != null && adIds!.infoInt.status) {
      _isInterstitialBusy = true;
      showThemeToast('ad_loading'.tr);
      await ensureMobileAdsInitialized();
      if (PurchaseController.isAdFree) {
        _isInterstitialBusy = false;
        onDismissed?.call();
        return;
      }
      InterstitialAd.load(
        adUnitId: adIds!.infoInt.adId,
        request: request,
        adLoadCallback: InterstitialAdLoadCallback(
          onAdLoaded: (InterstitialAd ad) {
            debugPrint('\n$ad admob back InterstitialAd loaded');
            _infoIntLoadAttempts = 0;
            ad.setImmersiveMode(true);
            ad.fullScreenContentCallback = FullScreenContentCallback(
              onAdShowedFullScreenContent: (InterstitialAd ad) =>
                  debugPrint('\nadmob back ad onAdShowedFullScreenContent.'),
              onAdDismissedFullScreenContent: (InterstitialAd ad) {
                debugPrint('$ad onAdDismissedFullScreenContent.');
                ad.dispose();
                _invokeAfterAdClosed(onDismissed);
              },
              onAdFailedToShowFullScreenContent:
                  (InterstitialAd ad, AdError error) {
                    debugPrint('$ad onAdFailedToShowFullScreenContent: $error');
                    ad.dispose();
                    _invokeAfterAdClosed(onDismissed);
                  },
            );
            ad.show();
          },
          onAdFailedToLoad: (LoadAdError error) {
            debugPrint('\nadmob back InterstitialAd failed to load: $error.');
            _isInterstitialBusy = false;
            _infoIntLoadAttempts += 1;
            if (_infoIntLoadAttempts <= maxFailedLoadAttempts) {
              showInfoIntAd(onDismissed: onDismissed);
            } else {
              _infoIntLoadAttempts = 0;
              _showCustomAd(onDismissed);
            }
          },
        ),
      );
    } else {
      _showCustomAd(onDismissed);
    }
  }

  void _showCustomAd(VoidCallback? onDismissed) {
    final ctx = Get.context;
    if (adIds?.customAds?.apiInterstitial == true && ctx != null) {
      debugPrint("Triggering Custom Ad...");
      final customAd = CustomAdService.getRandomInterstitial();
      if (customAd != null) {
        showDialog(
          context: ctx,
          barrierDismissible: false,
          builder: (context) =>
              CustomFallbackAdDialog(ad: customAd, onDismissed: onDismissed),
        );
      } else {
        debugPrint("No custom ad found in service.");
        onDismissed?.call();
      }
    } else {
      debugPrint("Custom ads are disabled in Firestore.");
      onDismissed?.call();
    }
  }

  Future<void> showRewardedAd({required VoidCallback onEarnedReward}) async {
    if (_isRewardedBusy) return;

    if (adIds != null && adIds!.rewardedAd.status) {
      _isRewardedBusy = true;
      showThemeToast('ad_loading'.tr);
      await ensureMobileAdsInitialized();
      RewardedAd.load(
        adUnitId: adIds!.rewardedAd.adId,
        request: request,
        rewardedAdLoadCallback: RewardedAdLoadCallback(
          onAdLoaded: (RewardedAd ad) {
            debugPrint('\n$ad admob rewarded ad loaded');
            rewardedAd = ad;
            rewardedAd!.setImmersiveMode(true);
            rewardedAd!.fullScreenContentCallback = FullScreenContentCallback(
              onAdShowedFullScreenContent: (RewardedAd ad) =>
                  debugPrint('\n$ad onAdShowedFullScreenContent.'),
              onAdDismissedFullScreenContent: (RewardedAd ad) {
                debugPrint('$ad onAdDismissedFullScreenContent.');
                _isRewardedBusy = false;
                ad.dispose();
                rewardedAd = null;
              },
              onAdFailedToShowFullScreenContent:
                  (RewardedAd ad, AdError error) {
                    debugPrint('$ad onAdFailedToShowFullScreenContent: $error');
                    _isRewardedBusy = false;
                    ad.dispose();
                    rewardedAd = null;
                    _showCustomRewarded(onEarnedReward);
                  },
            );
            rewardedAd!.show(
              onUserEarnedReward: (AdWithoutView ad, RewardItem reward) {
                debugPrint(
                  '$ad with reward $RewardItem(${reward.amount}, ${reward.type})',
                );
                onEarnedReward();
              },
            );
          },
          onAdFailedToLoad: (LoadAdError error) {
            debugPrint('\nadmob rewarded ad failed to load: $error.');
            _isRewardedBusy = false;
            _showCustomRewarded(onEarnedReward);
          },
        ),
      );
    } else {
      _showCustomRewarded(onEarnedReward);
    }
  }

  void _showCustomRewarded(VoidCallback onEarnedReward) {
    final ctx = Get.context;
    if (adIds?.customAds?.apiInterstitial == true && ctx != null) {
      debugPrint("Triggering Custom Rewarded (Interstitial fallback) Ad...");
      final customAd = CustomAdService.getRandomInterstitial();
      if (customAd != null) {
        showDialog(
          context: ctx,
          barrierDismissible: false,
          builder: (context) =>
              CustomFallbackAdDialog(ad: customAd, onDismissed: onEarnedReward),
        );
      } else {
        debugPrint("No custom ad found in service.");
        onEarnedReward();
      }
    } else {
      debugPrint("Custom ads are disabled in Firestore.");
      onEarnedReward();
    }
  }
}
