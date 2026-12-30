import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:movie_finder/main.dart';
import 'package:movie_finder/models/ad_id_model.dart';
import 'package:movie_finder/providers/purchase_controller.dart';

class AppOpenAdManager {
  static final AppOpenAdManager _instance = AppOpenAdManager._internal();
  factory AppOpenAdManager() => _instance;
  AppOpenAdManager._internal();

  DynamicAdIds? adIds;
  String openAdId = "ca-app-pub-6044006890313003/1364771689";

  AppOpenAd? _appOpenAd;
  bool _isShowingAd = false;
  bool _isLoadingAd = false;
  DateTime? _lastDismissedAt;
  static bool isLoaded = false;

  bool toShow = true;
  bool get isShowingAd => _isShowingAd;

  bool get _inCooldown {
    if (_lastDismissedAt == null) return false;
    return DateTime.now().difference(_lastDismissedAt!) <
        const Duration(seconds: 8);
  }

  Future<void> loadShowAd({bool Function()? canShow}) async {
    if (!toShow ||
        _isShowingAd ||
        _inCooldown ||
        PurchaseController.isAdFree) {
      return;
    }

    if (_appOpenAd != null) {
      if (canShow == null || canShow()) {
        showAdIfAvailable();
      }
      return;
    }
    if (_isLoadingAd) return;

    _isLoadingAd = true;
    await ensureMobileAdsInitialized();
    if (!toShow || _isShowingAd || PurchaseController.isAdFree) {
      _isLoadingAd = false;
      return;
    }

    AppOpenAd.load(
      adUnitId: Platform.isAndroid
          ? openAdId
          : "ca-app-pub-1794350276477478/8319416054",
      request: const AdRequest(),
      adLoadCallback: AppOpenAdLoadCallback(
        onAdLoaded: (ad) {
          debugPrint("📢 [AdMob] App Open Ad Loaded.");
          _isLoadingAd = false;
          _appOpenAd = ad;
          isLoaded = true;
          if (canShow != null && !canShow()) {
            // Keep cached for next eligible resume instead of showing mid-transition.
            return;
          }
          showAdIfAvailable();
        },
        onAdFailedToLoad: (error) {
          _isLoadingAd = false;
          debugPrint("❌ [AdMob] Failed to load App Open Ad: $error");
        },
      ),
    );
  }

  Future<void> loadAd() async {
    if (_isLoadingAd || _appOpenAd != null || PurchaseController.isAdFree) {
      return;
    }
    _isLoadingAd = true;
    await ensureMobileAdsInitialized();
    if (_appOpenAd != null || PurchaseController.isAdFree) {
      _isLoadingAd = false;
      return;
    }

    AppOpenAd.load(
      adUnitId: Platform.isAndroid
          ? openAdId
          : "ca-app-pub-5238824914705486/9031981243",
      request: const AdRequest(),
      adLoadCallback: AppOpenAdLoadCallback(
        onAdLoaded: (ad) {
          debugPrint("Ad Loaded.................................");
          _isLoadingAd = false;
          _appOpenAd = ad;
          isLoaded = true;
        },
        onAdFailedToLoad: (error) {
          _isLoadingAd = false;
        },
      ),
    );
  }

  bool get isAdAvailable => _appOpenAd != null;

  void showAdIfAvailable() {
    if (!toShow || PurchaseController.isAdFree || _inCooldown) return;
    if (_appOpenAd == null) {
      debugPrint('Tried to show ad before available.');
      return;
    }
    if (_isShowingAd) {
      debugPrint('Tried to show ad while already showing an ad.');
      return;
    }

    _appOpenAd!.fullScreenContentCallback = FullScreenContentCallback(
      onAdShowedFullScreenContent: (ad) {
        _isShowingAd = true;
        debugPrint('$ad onAdShowedFullScreenContent');
      },
      onAdFailedToShowFullScreenContent: (ad, error) {
        debugPrint('$ad onAdFailedToShowFullScreenContent: $error');
        _isShowingAd = false;
        ad.dispose();
        _appOpenAd = null;
      },
      onAdDismissedFullScreenContent: (ad) {
        debugPrint('$ad onAdDismissedFullScreenContent');
        _isShowingAd = false;
        _lastDismissedAt = DateTime.now();
        ad.dispose();
        _appOpenAd = null;
      },
    );
    _appOpenAd!.show();
  }
}
