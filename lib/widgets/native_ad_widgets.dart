import 'dart:async';

import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:movie_finder/constants/colors.dart';
import 'package:movie_finder/main.dart';
import 'package:movie_finder/models/ad_id_model.dart';
import 'package:movie_finder/providers/ads_Provider.dart';
import 'package:movie_finder/providers/purchase_controller.dart';
import 'package:provider/provider.dart';

enum NativeAdSize { small, medium }

/// AdMob native template. Medium is used as a bottom unit; small is used in lists.
class NativeAdWidget extends StatefulWidget {
  const NativeAdWidget({
    super.key,
    required this.size,
    this.padding,
  });

  final NativeAdSize size;
  final EdgeInsetsGeometry? padding;

  @override
  State<NativeAdWidget> createState() => _NativeAdWidgetState();
}

class _NativeAdWidgetState extends State<NativeAdWidget>
    with AutomaticKeepAliveClientMixin<NativeAdWidget> {
  NativeAd? _nativeAd;
  GoogleAdsController? _ads;
  bool _isLoaded = false;
  bool _loadStarted = false;
  bool _failed = false;
  bool _disposed = false;
  VoidCallback? _adsListener;
  Timer? _retryTimer;

  bool get _isMedium => widget.size == NativeAdSize.medium;
  double get _adHeight => _isMedium ? 320 : 120;

  @override
  bool get wantKeepAlive => _isLoaded || _loadStarted;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _tryLoad());
  }

  @override
  void dispose() {
    _disposed = true;
    _retryTimer?.cancel();
    _removeAdsListener();
    _nativeAd?.dispose();
    _nativeAd = null;
    super.dispose();
  }

  void _removeAdsListener() {
    final listener = _adsListener;
    if (listener == null) return;
    _ads?.removeListener(listener);
    _adsListener = null;
  }

  AdIdModel? _modelFor(GoogleAdsController ads) {
    return _isMedium ? ads.adIds?.nativeAdMedium : ads.adIds?.nativeAdSmall;
  }

  Future<void> _tryLoad() async {
    if (_disposed || !mounted || _loadStarted || _failed) return;
    if (PurchaseController.isAdFree) return;

    final ads = _ads ?? Provider.of<GoogleAdsController>(context, listen: false);
    _ads = ads;
    final model = _modelFor(ads);
    if (model == null) {
      if (_adsListener != null) return;
      _adsListener = () {
        if (!mounted || _disposed) return;
        if (_modelFor(ads) != null) {
          ads.removeListener(_adsListener!);
          _adsListener = null;
          _tryLoad();
        }
      };
      ads.addListener(_adsListener!);
      // IDs can arrive before the listener is attached.
      _retryTimer?.cancel();
      _retryTimer = Timer.periodic(const Duration(milliseconds: 400), (timer) {
        if (_disposed || !mounted) {
          timer.cancel();
          return;
        }
        if (_modelFor(ads) != null) {
          timer.cancel();
          _removeAdsListener();
          _tryLoad();
        }
      });
      return;
    }

    if (!model.status || model.adId.trim().isEmpty) {
      debugPrint(
        'Native ${_isMedium ? 'medium' : 'small'} disabled or empty id',
      );
      if (mounted) setState(() => _failed = true);
      return;
    }

    _loadStarted = true;
    await ensureMobileAdsInitialized();
    if (_disposed || !mounted || PurchaseController.isAdFree) {
      _loadStarted = false;
      return;
    }

    debugPrint(
      'Loading ${_isMedium ? 'medium' : 'small'} native: ${model.adId}',
    );
    final ad = NativeAd(
      adUnitId: model.adId,
      request: const AdRequest(),
      listener: NativeAdListener(
        onAdLoaded: (loadedAd) {
          debugPrint('${_isMedium ? 'Medium' : 'Small'} native loaded');
          if (_disposed || !mounted) {
            loadedAd.dispose();
            return;
          }
          setState(() {
            _nativeAd = loadedAd as NativeAd;
            _isLoaded = true;
          });
          updateKeepAlive();
        },
        onAdFailedToLoad: (failedAd, error) {
          debugPrint(
            '${_isMedium ? 'Medium' : 'Small'} native failed: $error',
          );
          if (identical(_nativeAd, failedAd)) {
            _nativeAd = null;
          }
          failedAd.dispose();
          if (_disposed || !mounted) return;
          setState(() {
            _isLoaded = false;
            _failed = true;
          });
          updateKeepAlive();
        },
      ),
      nativeTemplateStyle: NativeTemplateStyle(
        templateType: _isMedium ? TemplateType.medium : TemplateType.small,
        mainBackgroundColor: const Color(0xFF1A242F),
        cornerRadius: 12,
        callToActionTextStyle: NativeTemplateTextStyle(
          textColor: Colors.black,
          backgroundColor: appThemeColor,
          style: NativeTemplateFontStyle.bold,
          size: 14,
        ),
        primaryTextStyle: NativeTemplateTextStyle(
          textColor: Colors.white,
          backgroundColor: Colors.transparent,
          style: NativeTemplateFontStyle.bold,
          size: 14,
        ),
        secondaryTextStyle: NativeTemplateTextStyle(
          textColor: Colors.white70,
          backgroundColor: Colors.transparent,
          style: NativeTemplateFontStyle.normal,
          size: 12,
        ),
        tertiaryTextStyle: NativeTemplateTextStyle(
          textColor: Colors.white54,
          backgroundColor: Colors.transparent,
          style: NativeTemplateFontStyle.normal,
          size: 12,
        ),
      ),
    );
    _nativeAd = ad;
    await ad.load();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    context.watch<PurchaseController>();

    if (PurchaseController.isAdFree || _failed) {
      return const SizedBox.shrink();
    }

    final padding = widget.padding ??
        (_isMedium
            ? const EdgeInsets.fromLTRB(8, 4, 8, 4)
            : const EdgeInsets.only(bottom: 16));

    if (!_isLoaded || _nativeAd == null) {
      return Padding(
        padding: padding,
        child: SizedBox(
          width: double.infinity,
          height: _isMedium ? 72 : 48,
          child: const Center(
            child: SizedBox(
              width: 22,
              height: 22,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: Color(0xffFF900E),
              ),
            ),
          ),
        ),
      );
    }

    return Padding(
      padding: padding,
      child: SizedBox(
        width: double.infinity,
        height: _adHeight,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: AdWidget(key: ObjectKey(_nativeAd), ad: _nativeAd!),
        ),
      ),
    );
  }
}

class MediumNativeAdWidget extends StatelessWidget {
  const MediumNativeAdWidget({super.key});

  @override
  Widget build(BuildContext context) {
    if (PurchaseController.isAdFree) {
      return const SizedBox.shrink();
    }
    return const SafeArea(
      top: false,
      child: NativeAdWidget(size: NativeAdSize.medium),
    );
  }
}

class SmallNativeAdWidget extends StatefulWidget {
  const SmallNativeAdWidget({super.key});

  @override
  State<SmallNativeAdWidget> createState() => _SmallNativeAdWidgetState();
}

class _SmallNativeAdWidgetState extends State<SmallNativeAdWidget>
    with AutomaticKeepAliveClientMixin<SmallNativeAdWidget> {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return const NativeAdWidget(size: NativeAdSize.small);
  }
}
