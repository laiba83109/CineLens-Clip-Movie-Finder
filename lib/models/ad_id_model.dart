class AdIdModel {
  String adId;
  bool status;
  AdIdModel({required this.adId, required this.status});
}

class KhastechAdSettings {
  bool apiBanner;
  bool apiInterstitial;

  KhastechAdSettings({required this.apiBanner, required this.apiInterstitial});

  factory KhastechAdSettings.fromMap(Map<String, dynamic> map) {
    return KhastechAdSettings(
      apiBanner: map['apibanner'] ?? false,
      apiInterstitial: map['apiinterstitial'] ?? false,
    );
  }
}

class LiftoffAdSettings {
  final String appId;
  final String interstitialId;
  final String bannerId;
  final bool status;
  final String rewardedAdId;
  final bool rewardedAdStatus;

  LiftoffAdSettings({
    required this.appId,
    required this.interstitialId,
    required this.bannerId,
    required this.status,
    required this.rewardedAdId,
    required this.rewardedAdStatus,
  });

  factory LiftoffAdSettings.fromMap(Map<String, dynamic> map) {
    return LiftoffAdSettings(
      appId: map['App_ID'] ?? '683d822d4bee5d4c6e7f2f19',
      interstitialId: map['Interstitial_ID'] ?? '',
      bannerId: map['Banner_ID'] ?? '',
      status: map['Interstitial_Status'] ?? false,
      rewardedAdId: map['RewardedAd_ID'] ?? '',
      rewardedAdStatus: map['RewardedAd_Status'] ?? false,
    );
  }
}

class DynamicAdIds {
  AdIdModel bannerAd;
  AdIdModel startInt;
  AdIdModel infoInt;
  AdIdModel openAd;
  AdIdModel rewardedAd;
  AdIdModel nativeAdMedium;
  AdIdModel nativeAdSmall;
  KhastechAdSettings? customAds;
  LiftoffAdSettings? liftoffAds;

  DynamicAdIds({
    required this.bannerAd,
    required this.startInt,
    required this.infoInt,
    required this.openAd,
    required this.rewardedAd,
    required this.nativeAdMedium,
    required this.nativeAdSmall,
    this.customAds,
    this.liftoffAds,
  });

  factory DynamicAdIds.fromMap(Map<String, dynamic> map) {
    return DynamicAdIds(
      bannerAd: AdIdModel(
        adId: map['Banner_ID'] ?? '',
        status: map['Banner_Status'] ?? false,
      ),
      startInt: AdIdModel(
        adId: map['StartInt_ID'] ?? '',
        status: map['StartInt_Status'] ?? false,
      ),
      infoInt: AdIdModel(
        adId: map['InfoInt_ID'] ?? '',
        status: map['InfoInt_Status'] ?? false,
      ),
      openAd: AdIdModel(
        adId: map['OpenAd_ID'] ?? '',
        status: map['OpenAd_Status'] ?? false,
      ),
      rewardedAd: AdIdModel(
        adId: map['RewardedAd_ID'] ?? '',
        status: map['RewardedAd_Status'] ?? false,
      ),
      nativeAdMedium: AdIdModel(
        adId: map['NativeAdMedium_ID'] ?? '',
        status: map['NativeAdMedium_Status'] ?? false,
      ),
      nativeAdSmall: AdIdModel(
        adId: map['NativeAdSmall_ID'] ?? '',
        status: map['NativeAdSmall_Status'] ?? false,
      ),
    );
  }

  DynamicAdIds copyWith({
    KhastechAdSettings? customAds,
    LiftoffAdSettings? liftoffAds,
  }) {
    return DynamicAdIds(
      bannerAd: bannerAd,
      startInt: startInt,
      infoInt: infoInt,
      openAd: openAd,
      rewardedAd: rewardedAd,
      nativeAdMedium: nativeAdMedium,
      nativeAdSmall: nativeAdSmall,
      customAds: customAds ?? this.customAds,
      liftoffAds: liftoffAds ?? this.liftoffAds,
    );
  }
}
