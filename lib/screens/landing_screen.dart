import 'dart:async';
import 'dart:developer';
import 'package:animate_do/animate_do.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:get/get.dart';
import 'package:movie_finder/constants/constants.dart';
import 'package:movie_finder/functions/notification_service.dart';
import 'package:movie_finder/providers/ads_Provider.dart';
import 'package:movie_finder/providers/language_pro.dart';
import 'package:movie_finder/providers/open_ad_service.dart';
import 'package:movie_finder/providers/purchase_controller.dart';
import 'package:movie_finder/screens/OnBoarding/InAppPurcahsePage.dart';
import 'package:movie_finder/screens/home_screen.dart';
import 'package:movie_finder/widgets/language_picker_dialog.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LandingScreen extends StatefulWidget {
  final String lang;
  const LandingScreen({super.key, required this.lang});

  @override
  State<LandingScreen> createState() => _LandingScreenState();
}

class _LandingScreenState extends State<LandingScreen> {
  late GoogleAdsController ads;
  AppOpenAdManager appOpenAdManager = AppOpenAdManager();

  StreamSubscription<ConnectivityResult>? subscription;
  @override
  void initState() {
    super.initState();
    ads = Provider.of<GoogleAdsController>(context, listen: false);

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
      }
    });
    _saveLastVisitedScreen();
    // Never open dialogs from initState — Get.off is still locking the
    // navigator and showGeneralDialog then corrupts route transitions.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      unawaited(_checkFirstTimeUser());
    });
  }

  @override
  void dispose() {
    subscription?.cancel();
    super.dispose();
  }

  void _saveLastVisitedScreen() async {
    await prefs.setString('last_visited_screen', 'LandingScreen');
    debugPrint("Saved last visited screen: LandingScreen");
  }

  Future<void> _checkFirstTimeUser() async {
    if (!mounted) return;

    // Let the LandingScreen route finish pushing before any dialog.
    await Future<void>.delayed(const Duration(milliseconds: 300));
    if (!mounted) return;

    bool isFirstTime = prefs.getBool('isFirstTimeUser') ?? true;

    if (isFirstTime) {
      final selected = await languagepickerdialog(context, prefs);
      if (selected == true || selected == null) {
        await prefs.setBool('isFirstTimeUser', false);
      }
    }

    if (mounted) {
      unawaited(NotificationService().requestNotificationPermissionOnce());
    }
  }

  Future<void> _goToPurchase() async {
    if (!mounted) return;

    final next = PurchaseController.hasYearlyPurchase
        ? () => const HomeScreen()
        : () => InAppPurchasePage(lang: widget.lang);

    // Wait until any in-flight route transition unlocks the navigator.
    for (var attempt = 0; attempt < 12; attempt++) {
      await WidgetsBinding.instance.endOfFrame;
      if (!mounted) return;
      try {
        debugPrint(
          PurchaseController.hasYearlyPurchase
              ? 'Yearly active — skipping subscription, opening HomeScreen'
              : 'Navigating to InAppPurchasePage after start',
        );
        await Get.to(next);
        return;
      } catch (e, st) {
        final locked = e.toString().contains('_debugLocked');
        debugPrint('Start navigation attempt $attempt failed: $e');
        if (!locked) {
          debugPrint('$st');
          return;
        }
        await Future<void>.delayed(const Duration(milliseconds: 100));
      }
    }
  }

  showPermissionDialog() async {
    var prefs = await SharedPreferences.getInstance();
    var dialog = prefs.getBool("dialog");
    if (dialog == null || dialog == false) {
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => permissionUsagedialog(context),
      );
    } else {}
  }

  @override
  Widget build(BuildContext context) {
    Provider.of<PurchaseController>(context, listen: false);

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
              Padding(
                padding: EdgeInsets.only(top: 15, left: mywidth / 1.3),
                child: Container(
                  height: myheight * 0.08,
                  width: mywidth * 0.2,
                  padding: const EdgeInsets.all(8.0),
                  child: Material(
                    color: Colors.transparent,
                    child: FadeInDownBig(
                      child: InkWell(
                        onTap: () async {
                          log('Pressed on Change Language');
                          var value = await languagepickerdialog(
                            context,
                            prefs,
                          );
                          if (value == true) {
                            setState(() {});
                          }
                        },
                        child: Image.asset('assets/images/language.png'),
                      ),
                    ),
                  ),
                ),
              ),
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
              Padding(
                padding: EdgeInsets.only(top: myheight * 0.07),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: () {
                      // MobileAds.instance.openAdInspector((val) {});
                      if (isInternetAvailable == true) {
                        if (!PurchaseController.isAdFree) {
                          ads.showStartIntAd(
                            onDismissed: () => unawaited(_goToPurchase()),
                          );
                        } else {
                          unawaited(_goToPurchase());
                        }
                      } else {
                        EasyLoading.showToast('Please connect to internet!'.tr);
                      }
                    },
                    child: FadeInUpBig(
                      child: Container(
                        alignment: Alignment.center,
                        height: 70,
                        width: 68,
                        decoration: const BoxDecoration(
                          image: DecorationImage(
                            fit: BoxFit.fill,
                            image: AssetImage(
                              'assets/images/landing play button.png',
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              FadeInUpBig(
                child: Text(
                  'START'.tr,
                  style: const TextStyle(
                    color: Colors.black,
                    fontWeight: FontWeight.bold,
                    fontSize: 17,
                  ),
                ),
              ),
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
}
