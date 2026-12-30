import 'dart:async';
import 'package:animate_do/animate_do.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:movie_finder/api/api_handler.dart';
import 'package:movie_finder/constants/constants.dart';
import 'package:movie_finder/providers/ads_Provider.dart';
import 'package:movie_finder/providers/language_pro.dart';
import 'package:movie_finder/providers/open_ad_service.dart';
import 'package:movie_finder/providers/purchase_controller.dart';
import 'package:movie_finder/screens/OnBoarding/OnBoardingPage.dart';
import 'package:movie_finder/screens/home_screen.dart';
import 'package:movie_finder/screens/landing_screen.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SplashScreen extends StatefulWidget {
  final String lang;
  final bool isWidgetLaunch;
  const SplashScreen({
    super.key,
    required this.lang,
    this.isWidgetLaunch = false,
  });

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with WidgetsBindingObserver {
  late GoogleAdsController ads;
  final AppOpenAdManager appOpenAdManager = AppOpenAdManager();
  bool isLoading = true;
  bool _isNavigating = false;
  bool _appsFetched = false;
  Timer? _navigationTimer;
  Timer? _consentTimer;
  StreamSubscription<ConnectivityResult>? subscription;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);

    final int delaySeconds = widget.isWidgetLaunch ? 3 : 6;

    _navigationTimer = Timer(Duration(seconds: delaySeconds), () {
      if (!mounted) return;
      setState(() {
        isLoading = false;
      });

      WidgetsBinding.instance.addPostFrameCallback((_) {
        _navigateFromSplash();
      });
    });

    var pro = Provider.of<updatelang>(context, listen: false);
    pro.selectedLang = widget.lang;
    subscription = Connectivity().onConnectivityChanged.listen((
      ConnectivityResult result,
    ) {
      if (!mounted) return;
      if (result == ConnectivityResult.none) {
        setState(() {
          isInternetAvailable = false;
        });
      } else {
        setState(() {
          isInternetAvailable = true;
        });
        if (!_appsFetched) {
          _appsFetched = true;
          Provider.of<APIHandler>(context, listen: false).getapps();
        }
      }
    });

    if (widget.isWidgetLaunch) {
      if (!PurchaseController.isAdFree) {
        getstatus();
      }
    } else {
      _consentTimer = Timer(const Duration(seconds: 2), () {
        if (!mounted) return;
        if (!PurchaseController.isAdFree) {
          getstatus();
        }
      });
    }
  }

  Future<void> _navigateFromSplash() async {
    if (!mounted || _isNavigating) return;

    // Wait briefly if an App Open Ad is currently on screen so we don't
    // transition routes underneath a fullscreen ad activity.
    var waits = 0;
    while (mounted && appOpenAdManager.isShowingAd && waits < 60) {
      waits++;
      await Future<void>.delayed(const Duration(milliseconds: 250));
    }
    if (!mounted || _isNavigating) return;
    _isNavigating = true;

    if (widget.isWidgetLaunch) {
      final String? lastScreen = prefs.getString('last_visited_screen');
      if (lastScreen != null) {
        debugPrint("Redirecting to $lastScreen from Widget");
        if (lastScreen == 'HomeScreen') {
          Get.off(() => const HomeScreen());
          return;
        } else if (lastScreen == 'LandingScreen') {
          Get.off(() => LandingScreen(lang: widget.lang));
          return;
        }
      }
    }

    PurchaseController.activeTiers.isEmpty
        ? Get.off(() => OnBoardingPage(lang: widget.lang))
        : Get.off(() => LandingScreen(lang: widget.lang));
  }

  bool isPaused = false;

  @override
  void dispose() {
    _navigationTimer?.cancel();
    _consentTimer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    subscription?.cancel();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) async {
    debugPrint("didChangeAppLifecycleState called");
    super.didChangeAppLifecycleState(state);
    if (state == AppLifecycleState.inactive) {
      isPaused = true;
    }
    if (state == AppLifecycleState.resumed && isPaused && showopenad == true) {
      if (!mounted) return;
      if (!PurchaseController.isAdFree) {
        appOpenAdManager.loadShowAd(canShow: () => mounted && !_isNavigating);
      }

      isPaused = false;
      showopenad = false;
    }
  }

  Future<void> getstatus() async {
    if (!mounted || PurchaseController.isAdFree) return;
    ConsentRequestParameters params = ConsentRequestParameters(
      consentDebugSettings: kDebugMode
          ? ConsentDebugSettings(
              debugGeography: DebugGeography.debugGeographyEea,
              testIdentifiers: ['B8F5A8535BD0CC8DC8A95F81C234988C'],
            )
          : null,
    );

    ConsentInformation.instance.requestConsentInfoUpdate(
      params,
      () async {
        if (!mounted) return;
        ConsentForm.loadAndShowConsentFormIfRequired((FormError? formError) {
          consentstatus = true;
          if (!mounted) return;
          appOpenAdManager.loadShowAd(canShow: () => mounted && !_isNavigating);
        });
      },
      (FormError formError) {
        consentstatus = true;
        if (!mounted) return;
        appOpenAdManager.loadShowAd(canShow: () => mounted && !_isNavigating);
      },
    );
  }

  // showPermissionDialog() async {
  //   var prefs = await SharedPreferences.getInstance();
  //   var dialog = prefs.getBool("dialog");
  //   if (dialog == null || dialog == false) {
  //     WidgetsBinding.instance
  //         .addPostFrameCallback((_) => permissionUsagedialog(context));
  //   } else {}
  // }

  @override
  Widget build(BuildContext context) {
    var pro = Provider.of<updatelang>(context, listen: false);
    return Scaffold(
      extendBodyBehindAppBar: true,
      extendBody: true,
      body: Container(
        height: myheight,
        width: mywidth,
        decoration: const BoxDecoration(
          image: DecorationImage(
            fit: BoxFit.fill,
            image: AssetImage('assets/images/landing background.png'),
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              FadeInRightBig(
                child: Padding(
                  padding: EdgeInsets.only(top: myheight * 0.46),
                  child: Container(
                    alignment: Alignment.center,
                    height: 45,
                    margin: EdgeInsets.symmetric(horizontal: mywidth * 0.21),
                    child: Image.asset('assets/images/movie text.png'),
                  ),
                ),
              ),
              FadeInLeftBig(
                child: Text(
                  'FINDER',
                  style: TextStyle(
                    letterSpacing: pro.selectedLang.toLowerCase() == 'fr'
                        ? 12
                        : pro.selectedLang.toLowerCase() == 'es'
                        ? 15
                        : pro.selectedLang.toLowerCase() == 'pt'
                        ? 10
                        : 23,
                    fontSize: pro.selectedLang.toLowerCase() == 'fr'
                        ? 18
                        : pro.selectedLang.toLowerCase() == 'es'
                        ? 20
                        : pro.selectedLang.toLowerCase() == 'pt'
                        ? 16
                        : 25,
                    color: Colors.white,
                  ),
                ),
              ),
              SizedBox(height: Get.height * .2),
              CircularProgressIndicator(color: Colors.white),
            ],
          ),
        ),
      ),
    );
  }

  permissionUsagedialog(BuildContext context) async {
    final prefs = await SharedPreferences.getInstance();
    // ignore: use_build_context_synchronously
    showGeneralDialog(
      pageBuilder: (context, anim1, anim2) {
        return Transform.rotate(angle: anim1.value);
      },
      barrierColor: Colors.white24,
      barrierDismissible: false,
      barrierLabel: "",
      context: context,
      transitionDuration: const Duration(milliseconds: 600),
      transitionBuilder:
          (
            BuildContext context,
            Animation<double> a1,
            Animation<double> a2,
            Widget child,
          ) => StatefulBuilder(
            builder: (context, setstate) {
              return Directionality(
                textDirection: TextDirection.ltr,
                child: SlideTransition(
                  position: Tween<Offset>(
                    begin: const Offset(0, -1),
                    end: Offset.zero,
                  ).animate(a1),
                  child: WillPopScope(
                    onWillPop: () async => true,
                    child: Dialog(
                      child: Container(
                        decoration: const BoxDecoration(
                          color: Color(0xffFF8E0A),
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              alignment: Alignment.center,
                              padding: const EdgeInsets.all(10),
                              color: Colors.white,
                              width: mywidth,
                              child: Text(
                                "Permission Usage Description".tr,
                                style: const TextStyle(
                                  // fontFamily: "trajanbold",
                                  color: Colors.black,
                                  fontSize: 15,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                            const SizedBox(height: 20),
                            Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  const Icon(Icons.camera),
                                  const SizedBox(width: 20),
                                  Flexible(
                                    child: Text(
                                      "This app require Camera permission in order to take picture & process"
                                          .tr,
                                      style: const TextStyle(
                                        fontSize: 16,
                                        // fontFamily: "inter",
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  const Icon(Icons.image),
                                  const SizedBox(width: 20),
                                  Flexible(
                                    child: Text(
                                      "This app require Gallery permission in order to pick image & process"
                                          .tr,
                                      style: const TextStyle(
                                        fontSize: 16,
                                        // fontFamily: "inter",
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  const Icon(Icons.sd_storage),
                                  const SizedBox(width: 20),
                                  Flexible(
                                    child: Text(
                                      "This app require Storage permission in order to pick video & process"
                                          .tr,
                                      style: const TextStyle(
                                        fontSize: 16,
                                        // fontFamily: "inter",
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              alignment: Alignment.centerRight,
                              child: TextButton(
                                onPressed: () async {
                                  await prefs.setBool("dialog", true);
                                  Navigator.pop(context);
                                },
                                child: Text(
                                  "OK".tr,
                                  style: const TextStyle(color: Colors.white),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
    );
  }

  chkpurchase(BuildContext context) async {
    final prefs = await SharedPreferences.getInstance();

    // Check for new list-based tiers
    final List<String>? tiers = prefs.getStringList('subscription_tiers');

    // Check for legacy single-string tier
    final String? legacyTier = prefs.getString('subscription_tier');

    if (mounted) {
      final controller = Provider.of<PurchaseController>(
        context,
        listen: false,
      );

      if (tiers != null && tiers.isNotEmpty) {
        debugPrint("Loading tiers: $tiers");
        for (var tier in tiers) {
          controller.purchase(tier);
        }
      } else if (legacyTier != null && legacyTier != 'none') {
        debugPrint("Loading legacy tier: $legacyTier");
        controller.purchase(legacyTier);
      }

      // If no local subscription found, automatically try to restore
      // if (!hasLocalSubscription) {
      //   debugPrint(
      //     "No local subscription found, attempting automatic restoration...",
      //   );
      //   await controller.restorePurchases();
      // }
    }
  }
}
