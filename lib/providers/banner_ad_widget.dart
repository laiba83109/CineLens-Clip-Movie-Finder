import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:movie_finder/functions/custom_ad_service.dart';
import 'package:movie_finder/main.dart';
import 'package:movie_finder/models/custom_ad_model.dart';
import 'package:movie_finder/providers/ads_Provider.dart';
import 'package:movie_finder/providers/purchase_controller.dart';
import 'package:movie_finder/widgets/custom_ad_widgets.dart';
import 'package:provider/provider.dart';

class bannerwidget extends StatefulWidget {
  const bannerwidget({super.key});

  @override
  State<bannerwidget> createState() => _bannerwidgetState();
}

class _bannerwidgetState extends State<bannerwidget> {
  BannerAd? bannerAd;
  bool isbannerloaded = false;
  bool isWidgetBannerShowing = false;
  bool _disposed = false;
  CustomAdModel? customBanner;

  @override
  void initState() {
    super.initState();
    createbanner();
  }

  @override
  void dispose() {
    _disposed = true;
    bannerAd?.dispose();
    bannerAd = null;
    super.dispose();
  }

  late GoogleAdsController adpro;

  Future<void> createbanner() async {
    if (PurchaseController.isAdFree) return;
    adpro = Provider.of<GoogleAdsController>(context, listen: false);
    if (adpro.adIds?.bannerAd.status == true && bannerAd == null) {
      await ensureMobileAdsInitialized();
      if (_disposed || !mounted || PurchaseController.isAdFree) return;

      final ad = BannerAd(
        // Change Banner Size According to Ur Need
        size: AdSize.banner,
        adUnitId: adpro.adIds!.bannerAd.adId,
        request: const AdRequest(),
        listener: BannerAdListener(
          onAdLoaded: (loadedAd) {
            if (_disposed || !mounted) {
              loadedAd.dispose();
              return;
            }
            debugPrint("Successfully Load A  Banner Ad FROM BANNER AD WIDGET");
            isbannerloaded = true;
            setState(() {});
          },
          onAdFailedToLoad: (ad, LoadAdError error) {
            debugPrint("Failed to Load A Banner Ad = $error");
            ad.dispose();
            if (identical(bannerAd, ad)) {
              bannerAd = null;
            }
            isbannerloaded = false;
            if (_disposed || !mounted) return;
            if (adpro.adIds?.customAds?.apiBanner == true) {
              customBanner = CustomAdService.getRandomBanner();
            }
            setState(() {});
          },
        ),
      );
      bannerAd = ad;
      await ad.load();
    } else if (adpro.adIds?.customAds?.apiBanner == true) {
      customBanner = CustomAdService.getRandomBanner();
      if (mounted && !_disposed) {
        setState(() {});
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    Provider.of<PurchaseController>(context, listen: false);

    if (PurchaseController.isAdFree) {
      return const SizedBox.shrink();
    }

    // Standard banner is 50dp; keep room for the top border so the ad
    // is not clipped on short screens / gesture navigation.
    final bannerHeight = AdSize.banner.height.toDouble();

    return SafeArea(
      top: false,
      child: Container(
        width: double.infinity,
        height: bannerHeight + 6,
        decoration: const BoxDecoration(
          color: Color(0xFFFFFFFF),
          border: Border(
            top: BorderSide(color: Color(0xFFDE9B00), width: 3),
          ),
        ),
        alignment: Alignment.center,
        child: bannerAd != null && isbannerloaded
            ? AdWidget(ad: bannerAd!)
            : customBanner != null
            ? CustomBannerAdWidget(ad: customBanner!)
            : SizedBox(
                height: 30,
                child: Center(child: Text("advertisement".tr)),
              ),
      ),
    );
  }
}
