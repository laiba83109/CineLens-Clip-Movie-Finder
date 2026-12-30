import 'dart:async';
import 'dart:developer';
import 'dart:io';
import 'package:animate_do/animate_do.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:get/get.dart';
import 'package:movie_finder/api/api_handler.dart';
import 'package:movie_finder/constants/colors.dart';
import 'package:movie_finder/constants/constants.dart';
import 'package:movie_finder/functions/notification_service.dart';
import 'package:movie_finder/main.dart';
import 'package:movie_finder/modules/TrendingMovies/screens/Trending_screen.dart';
import 'package:movie_finder/providers/ads_Provider.dart';
import 'package:movie_finder/providers/file_provider.dart';
import 'package:movie_finder/providers/language_pro.dart';
import 'package:movie_finder/screens/loading_v2.dart';
import 'package:movie_finder/screens/loading_v3.dart';
import 'package:movie_finder/widgets/animation/fade_animation.dart';
import 'package:movie_finder/widgets/drawer_widget.dart';
import 'package:home_widget/home_widget.dart';
import 'package:movie_finder/widgets/home_screen_widget_ui.dart';
import 'package:movie_finder/widgets/rate_us_dialog.dart';
import 'package:provider/provider.dart';
import 'package:movie_finder/providers/purchase_controller.dart';
import 'package:movie_finder/widgets/purchase_dialog.dart';
import 'package:movie_finder/providers/open_ad_service.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:android_intent_plus/android_intent.dart';
import 'package:url_launcher/url_launcher.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with WidgetsBindingObserver {
  late GoogleAdsController ads;

  bool isGallery = true;
  bool isPaused = false;
  bool isPinningWidget = false;

  bool isDownloading = false;

  late APIHandler apiHandler;
  static const MethodChannel _widgetPlatform =
      MethodChannel('com.appexsoft.cinelens.moviefinder/widget');

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _widgetPlatform.setMethodCallHandler(_handleWidgetMethodCall);
    ads = Provider.of<GoogleAdsController>(context, listen: false);
    apiHandler = Provider.of<APIHandler>(context, listen: false);
    apiHandler.getapps();
    _saveLastVisitedScreen();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        unawaited(NotificationService().requestNotificationPermissionOnce());
      }
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _widgetPlatform.setMethodCallHandler(null);
    super.dispose();
  }

  Future<void> _handleWidgetMethodCall(MethodCall call) async {
    if (call.method == 'onWidgetClicked') {
      _showOpenAdIfEligible();
    }
  }

  void _showOpenAdIfEligible() {
    if (!PurchaseController.isAdFree) {
      AppOpenAdManager().loadShowAd(canShow: () => mounted);
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) async {
    if (state == AppLifecycleState.inactive) {
      isPaused = true;
    }
    if (state == AppLifecycleState.resumed) {
      final adManager = AppOpenAdManager();
      bool isWidget = false;
      if (!adManager.isShowingAd) {
        try {
          isWidget =
              (await _widgetPlatform.invokeMethod<bool>('checkWidgetLaunch')) ??
                  false;
        } catch (e) {
          debugPrint("Error checking widget launch: $e");
        }
      }

      if ((isPaused && showopenad == true) || isWidget == true) {
        if (!mounted) return;
        _showOpenAdIfEligible();
        showopenad = false;
      }

      isPaused = false;

      if (isPinningWidget == true) {
        isPinningWidget = false;
        EasyLoading.showSuccess("widget_added_successfully".tr);
      }
    }
  }

  Future<void> _launchVrMovies() async {
    const packageName = 'com.appex.live.vr.sbs.popular.movies';

    unawaited(
      analytics.logEvent(
        name: 'vr_movies_clicked',
        parameters: {'date': DateTime.now().toString(), 'action': 'click'},
      ),
    );

    showopenad = true;

    try {
      final intent = AndroidIntent(
        action: 'android.intent.action.MAIN',
        category: 'android.intent.category.LAUNCHER',
        package: packageName,
        componentName: '$packageName.MainActivity',
        flags: <int>[268435456], // FLAG_ACTIVITY_NEW_TASK
      );

      final bool installed = await intent.canResolveActivity() ?? false;

      if (installed) {
        await intent.launch();
      } else {
        final Uri playStoreUrl = Uri.parse(
          'https://play.google.com/store/apps/details?id=$packageName',
        );

        await launchUrl(playStoreUrl, mode: LaunchMode.externalApplication);
      }
    } catch (e) {
      debugPrint('VR Movies launch error: $e');

      final Uri playStoreUrl = Uri.parse(
        'https://play.google.com/store/apps/details?id=$packageName',
      );

      await launchUrl(playStoreUrl, mode: LaunchMode.externalApplication);
    }
  }

  Future<void> _launchVocalRemover() async {
    const packageName = 'com.appexsoft.splitbeat.songvocalremover';

    unawaited(
      analytics.logEvent(
        name: 'vocal_remover_clicked',
        parameters: {'date': DateTime.now().toString(), 'action': 'click'},
      ),
    );

    showopenad = true;

    try {
      final intent = AndroidIntent(
        action: 'android.intent.action.MAIN',
        category: 'android.intent.category.LAUNCHER',
        package: packageName,
        componentName: '$packageName.MainActivity',
        flags: <int>[268435456], // FLAG_ACTIVITY_NEW_TASK
      );

      final bool installed = await intent.canResolveActivity() ?? false;

      debugPrint("Vocal Remover Installed: $installed");

      if (installed) {
        await intent.launch();
      } else {
        final Uri playStoreUrl = Uri.parse(
          'https://play.google.com/store/apps/details?id=$packageName',
        );

        await launchUrl(playStoreUrl, mode: LaunchMode.externalApplication);
      }
    } catch (e) {
      debugPrint('Vocal Remover launch error: $e');

      final Uri playStoreUrl = Uri.parse(
        'https://play.google.com/store/apps/details?id=$packageName',
      );

      await launchUrl(playStoreUrl, mode: LaunchMode.externalApplication);
    }
  }

  void _saveLastVisitedScreen() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('last_visited_screen', 'HomeScreen');
    debugPrint("Saved last visited screen: HomeScreen");
  }

  bool isValidUrl(String url) {
    RegExp urlRegExp = RegExp(
      r"^(http|https):\/\/(?:www\.)?[\w\.-]+(?:\.[a-zA-Z]{2,}){1,}(?:\/[\w\.-]*)*\/?$",
      caseSensitive: false,
      multiLine: false,
    );

    RegExp youtubeRegExp = RegExp(
      r"^(https?:\/\/)?(www\.)?(youtube\.com\/(?:[^\/\n\s]+\/\S+\/|(?:v|e(?:mbed)?)\/|\S*?[?&]v=)|youtu\.be\/)([a-zA-Z0-9_-]{11})",
      caseSensitive: false,
      multiLine: false,
    );

    return urlRegExp.hasMatch(url) || youtubeRegExp.hasMatch(url);
  }

  @override
  Widget build(BuildContext context) {
    var pro = Provider.of<FileProvider>(context, listen: false);
    var selectedLang = Provider.of<updatelang>(
      context,
      listen: false,
    ).selectedLang;

    MediaQuery.sizeOf(context);
    return Directionality(
      textDirection: TextDirection.ltr,
      child: WillPopScope(
        onWillPop: () async {
          if (isDownloading == true) {
            return false;
          } else {
            final result = await showDialog<bool>(
              context: context,
              builder: (context) => const RateUsDialog(),
            );
            return result ?? false;
          }
        },
        child: Scaffold(
          backgroundColor: primaryColor,
          appBar: AppBar(
            foregroundColor: Colors.black,
            backgroundColor: const Color(0xffFF900E),
            title: FadeInDownBig(child: Text('Movie Finder'.tr)),
            actions: [
              FadeInDownBig(
                child: GestureDetector(
                  onTap: () async {
                    try {
                      log("Starting widget render...");

                      // Precache the app icon to ensure it's loaded before rendering
                      await precacheImage(
                        const AssetImage('assets/images/app-icon.jpg'),
                        context,
                      );
                      // Small delay to ensure the image is ready in the engine
                      await Future.delayed(const Duration(milliseconds: 500));
                      if (!context.mounted) return;

                      final path = await HomeWidget.renderFlutterWidget(
                        const HomeScreenWidgetUI(),
                        key: 'filename',
                        logicalSize: const Size(400, 100),
                        pixelRatio: MediaQuery.of(context).devicePixelRatio,
                      );
                      log("Widget rendered to path: $path");
                      if (!context.mounted) return;

                      await HomeWidget.saveWidgetData('filename', path);
                      log("Widget data saved.");
                      if (!context.mounted) return;

                      final isSupported =
                          await HomeWidget.isRequestPinWidgetSupported();
                      log("Is pin widget supported: $isSupported");
                      if (isSupported == true) {
                        log(
                          "Requesting pin for: com.appexsoft.cinelens.moviefinder.HomeScreenWidgetProvider",
                        );
                        analytics.logEvent(
                          name: 'add_widget_clicked',
                          parameters: {
                            'date': DateTime.now().toString(),
                            'action': 'click',
                          },
                        );
                        await HomeWidget.requestPinWidget(
                          name: 'HomeScreen Widget', // Matches manifest label
                          androidName: 'HomeScreenWidgetProvider',
                        );
                        log("Pin request completed.");

                        // Force an update to ensure the image shows up immediately
                        await HomeWidget.updateWidget(
                          androidName: 'HomeScreenWidgetProvider',
                        );
                        log("Widget update triggered.");
                        
                        isPinningWidget = true;
                      } else {
                        log("Pinning is not supported on this device.");
                        EasyLoading.showInfo(
                          "pinning_not_supported".tr,
                        );
                      }
                    } catch (e) {
                      log("Error pinning widget: $e");
                      EasyLoading.showError(
                        "${'failed_add_widget'.tr}. Error: $e",
                      );
                    }
                  },
                  child: Padding(
                    padding: const EdgeInsets.only(right: 16.0),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Image.asset(
                          'assets/images/home_widget_icon.png',
                          height: 28,
                          width: 28,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Add Widget'.tr,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.black,
                            fontWeight: FontWeight.w600,
                            height: 1.1,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
          drawer: isDownloading == true ? null : const DrawerWidget(),
          body: Container(
            width: mywidth,
            height: myheight,
            decoration: const BoxDecoration(
              // image: DecorationImage(
              //   fit: BoxFit.fill,
              //   image: AssetImage('assets/images/background.png'),
              // ),
            ),
            child: Stack(
              children: [
                Column(
                  children: [
                    Expanded(
                      child: Column(
                        children: [
                          Expanded(
                            child: Container(
                              margin: const EdgeInsets.only(top: 10),
                              width: mywidth,
                              child: Stack(
                                children: [
                                  ListView(
                                    physics: const BouncingScrollPhysics(
                                      parent: AlwaysScrollableScrollPhysics(),
                                    ),
                                    padding: const EdgeInsets.only(bottom: 8),
                                    children: [
                                      FadeInRightBig(
                                        child: Material(
                                          color: Colors.transparent,
                                          child: InkWell(
                                            splashColor: Colors.grey,
                                            onTap: isDownloading == true
                                                ? null
                                                : () async {
                                                    analytics.logEvent(
                                                      name:
                                                          'find_movie_by_image_clicked',
                                                      parameters: {
                                                        'date': DateTime.now()
                                                            .toString(),
                                                        'action': 'click',
                                                      },
                                                    );
                                                    showopenad = true;
                                                    pro.pickImage(1, true).then((
                                                      File? file,
                                                    ) {
                                                      if (file != null) {
                                                        apiHandler
                                                            .getMovieDetails(
                                                              file.path,
                                                              context,
                                                            );
                                                        Navigator.of(
                                                          context,
                                                        ).push(
                                                          MaterialPageRoute(
                                                            builder: (context) =>
                                                                LoadingScreenV2(
                                                                  // type:
                                                                  //     InputType.image,
                                                                ),
                                                          ),
                                                        );
                                                      }
                                                    });
                                                  },
                                            //this is the  container
                                            child: Container(
                                              alignment: Alignment.center,
                                              height: myheight * 0.12,
                                              width: mywidth,
                                              margin:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: 15,
                                                    vertical: 8,
                                                  ),
                                              decoration: const BoxDecoration(
                                                image: DecorationImage(
                                                  fit: BoxFit.fill,
                                                  image: AssetImage(
                                                    'assets/images/search by image.png',
                                                  ),
                                                ),
                                              ),
                                              child: Padding(
                                                padding: EdgeInsets.only(
                                                  left:
                                                      selectedLang
                                                              .toLowerCase() ==
                                                          'es'
                                                      ? 86
                                                      : selectedLang
                                                                .toLowerCase() ==
                                                            'pt'
                                                      ? 90
                                                      : 70,
                                                ),
                                                child: Text(
                                                  'Find Movie By Image'.tr,
                                                  style: TextStyle(
                                                    color: Colors.black,
                                                    fontSize:
                                                        selectedLang
                                                                .toLowerCase() ==
                                                            'ur'
                                                        ? 13
                                                        : 16,
                                                    fontWeight: FontWeight.bold,
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                      FadeInLeftBig(
                                        child: Material(
                                          color: Colors.transparent,
                                          child: InkWell(
                                            splashColor: Colors.grey,
                                            onTap: isDownloading == true
                                                ? null
                                                : () async {
                                                    analytics.logEvent(
                                                      name:
                                                          'find_movie_by_video_clicked',
                                                      parameters: {
                                                        'date': DateTime.now()
                                                            .toString(),
                                                        'action': 'click',
                                                      },
                                                    );
                                                    void executeAction() async {
                                                      estimatedDuration =
                                                          const Duration(
                                                            seconds: 30,
                                                          );
                                                      showopenad = true;
                                                      await pro.pickVideo(
                                                        context,
                                                      );
                                                    }

                                                    if (PurchaseController
                                                        .isPremiumUnlocked) {
                                                      executeAction();
                                                    } else {
                                                      showDialog(
                                                        context: context,
                                                        builder: (context) =>
                                                            PurchaseDialog(
                                                          lang: selectedLang,
                                                          onWatchAd: () {
                                                            ads.showRewardedAd(
                                                              onEarnedReward:
                                                                  () {
                                                                executeAction();
                                                              },
                                                            );
                                                          },
                                                        ),
                                                      );
                                                    }
                                                  },
                                            child: Container(
                                              alignment: Alignment.center,
                                              height: myheight * 0.12,
                                              width: mywidth,
                                              margin:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: 15,
                                                    vertical: 8,
                                                  ),
                                              decoration: const BoxDecoration(
                                                image: DecorationImage(
                                                  fit: BoxFit.fill,
                                                  image: AssetImage(
                                                    'assets/images/search by video.png',
                                                  ),
                                                ),
                                              ),
                                              child: Padding(
                                                padding: const EdgeInsets.only(
                                                  right: 70,
                                                ),
                                                child: Stack(
                                                  clipBehavior: Clip.none,
                                                  children: [
                                                    Text(
                                                      'Find Movie By Video Clip'
                                                          .tr,
                                                      style: TextStyle(
                                                        color: Colors.black,
                                                        fontSize:
                                                            selectedLang
                                                                    .toLowerCase() ==
                                                                'ur'
                                                            ? 13
                                                            : selectedLang
                                                                      .toLowerCase() ==
                                                                  'es'
                                                            ? 15
                                                            : selectedLang
                                                                      .toLowerCase() ==
                                                                  'pt'
                                                            ? 15
                                                            : 16,
                                                        fontWeight:
                                                            FontWeight.bold,
                                                      ),
                                                    ),
                                                    if (!PurchaseController
                                                        .isPremiumUnlocked)
                                                      Positioned(
                                                        top: -18,
                                                        left: -50,
                                                        child: Transform.rotate(
                                                          angle: -0.35,
                                                          child: Image.asset(
                                                            'assets/images/premium_icon.gif',
                                                            height: 45,
                                                            width: 45,
                                                          ),
                                                        ),
                                                      ),
                                                  ],
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                      FadeInRightBig(
                                        child: Material(
                                          color: Colors.transparent,
                                          child: InkWell(
                                            splashColor: Colors.grey,
                                            onTap: isDownloading == true
                                                ? null
                                                : () async {
                                                    analytics.logEvent(
                                                      name:
                                                          'find_movie_by_url_clicked',
                                                      parameters: {
                                                        'date': DateTime.now()
                                                            .toString(),
                                                        'action': 'click',
                                                      },
                                                    );
                                                    void executeAction() {
                                                      _showEnterUrlDialog(context);
                                                    }

                                                    if (PurchaseController
                                                        .isPremiumUnlocked) {
                                                      executeAction();
                                                    } else {
                                                      showDialog(
                                                        context: context,
                                                        builder: (context) =>
                                                            PurchaseDialog(
                                                          lang: selectedLang,
                                                          onWatchAd: () {
                                                            ads.showRewardedAd(
                                                              onEarnedReward:
                                                                  () {
                                                                executeAction();
                                                              },
                                                            );
                                                          },
                                                        ),
                                                      );
                                                    }
                                                  },
                                            child: Container(
                                              alignment: Alignment.center,
                                              height: myheight * 0.12,
                                              width: mywidth,
                                              margin:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: 15,
                                                    vertical: 8,
                                                  ),
                                              decoration: const BoxDecoration(
                                                image: DecorationImage(
                                                  fit: BoxFit.fill,
                                                  image: AssetImage(
                                                    'assets/images/search by url.png',
                                                  ),
                                                ),
                                              ),
                                              child: SingleChildScrollView(
                                                child: Padding(
                                                  padding:
                                                      const EdgeInsets.only(
                                                        left: 70,
                                                      ),
                                                  child: Stack(
                                                    clipBehavior: Clip.none,
                                                    children: [
                                                      Text(
                                                        'Find Movie By URL'.tr,
                                                        style: TextStyle(
                                                          color: Colors.black,
                                                          fontSize:
                                                              selectedLang
                                                                      .toLowerCase() ==
                                                                  'ur'
                                                              ? 13
                                                              : 16,
                                                          fontWeight:
                                                              FontWeight.bold,
                                                        ),
                                                      ),
                                                      if (!PurchaseController
                                                          .isPremiumUnlocked)
                                                        Positioned(
                                                          top: -18,
                                                          right: -60,
                                                          child: Transform.rotate(
                                                            angle: 0.35,
                                                            child: Image.asset(
                                                              'assets/images/premium_icon.gif',
                                                              height: 45,
                                                              width: 45,
                                                            ),
                                                          ),
                                                        ),
                                                    ],
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                      FadeInLeftBig(
                                        child: Material(
                                          color: Colors.transparent,
                                          child: InkWell(
                                            splashColor: Colors.grey,
                                            onTap: () {
                                              analytics.logEvent(
                                                name: 'trending_movies_clicked',
                                                parameters: {
                                                  'date': DateTime.now()
                                                      .toString(),
                                                  'action': 'click',
                                                },
                                              );
                                              Navigator.of(context).push(
                                                FadePageRouteBuilder(
                                                  page: const TendingScreen(),
                                                ),
                                              );
                                            },
                                            child: Container(
                                              alignment: Alignment.center,
                                              height: myheight * 0.12,
                                              width: mywidth,
                                              margin:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: 15,
                                                    vertical: 8,
                                                  ),
                                              decoration: const BoxDecoration(
                                                image: DecorationImage(
                                                  fit: BoxFit.fill,
                                                  image: AssetImage(
                                                    'assets/images/Trending Movies & Shows.png',
                                                  ),
                                                ),
                                              ),
                                              child: SingleChildScrollView(
                                                child: Padding(
                                                  padding:
                                                      const EdgeInsets.only(
                                                        right: 70,
                                                      ),
                                                  child: Text(
                                                    'Trending Movies & Shows'.tr,
                                                    style: TextStyle(
                                                      color: Colors.black,
                                                      fontSize:
                                                          selectedLang
                                                                  .toLowerCase() ==
                                                              'ur'
                                                          ? 13
                                                          : 16,
                                                      fontWeight:
                                                          FontWeight.bold,
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                      FadeInRightBig(
                                        child: Material(
                                          color: Colors.transparent,
                                          child: InkWell(
                                            splashColor: Colors.grey,
                                            onTap: _launchVrMovies,
                                            child: Container(
                                              alignment: Alignment.center,
                                              height: myheight * 0.12,
                                              width: mywidth,
                                              margin:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: 15,
                                                    vertical: 8,
                                                  ),
                                              decoration: const BoxDecoration(
                                                image: DecorationImage(
                                                  fit: BoxFit.fill,
                                                  image: AssetImage(
                                                    'assets/images/vr_movies_card.png',
                                                  ),
                                                ),
                                              ),
                                              child: SingleChildScrollView(
                                                child: Padding(
                                                  padding:
                                                      const EdgeInsets.only(
                                                        left: 70,
                                                      ),
                                                  child: Text(
                                                    'VR Movies & 3D Videos'.tr,
                                                    style: TextStyle(
                                                      color: Colors.black,
                                                      fontSize:
                                                          selectedLang
                                                                  .toLowerCase() ==
                                                              'ur'
                                                          ? 13
                                                          : 16,
                                                      fontWeight:
                                                          FontWeight.bold,
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                      FadeInLeftBig(
                                        child: Material(
                                          color: Colors.transparent,
                                          child: InkWell(
                                            splashColor: Colors.grey,
                                            onTap: _launchVocalRemover,
                                            child: Container(
                                              alignment: Alignment.center,
                                              height: myheight * 0.12,
                                              width: mywidth,
                                              margin:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: 15,
                                                    vertical: 8,
                                                  ),
                                              decoration: const BoxDecoration(
                                                image: DecorationImage(
                                                  fit: BoxFit.fill,
                                                  image: AssetImage(
                                                    'assets/images/vocal_remover_card.png',
                                                  ),
                                                ),
                                              ),
                                              child: SingleChildScrollView(
                                                child: Padding(
                                                  padding:
                                                      const EdgeInsets.only(
                                                        right: 70,
                                                      ),
                                                  child: Text(
                                                    'Karaoke & Vocal Remover'
                                                        .tr,
                                                    style: TextStyle(
                                                      color: Colors.black,
                                                      fontSize:
                                                          selectedLang
                                                                  .toLowerCase() ==
                                                              'ur'
                                                          ? 13
                                                          : 16,
                                                      fontWeight:
                                                          FontWeight.bold,
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 50),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Enter URL Dialog
  void _showEnterUrlDialog(BuildContext context) {
    final TextEditingController searchController = TextEditingController();

    void submitUrl(BuildContext dialogContext) {
      final url = searchController.text.trim();
      if (url.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('enter_valid_url'.tr)),
        );
        return;
      }

      Navigator.of(dialogContext).pop();

      final apiHandler = Provider.of<APIHandler>(context, listen: false);
      apiHandler.isLoading = true;
      apiHandler.detailsModel3 = null;

      apiHandler.processVideo(url, context, VideoInputType.url);

      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (context) => const LoadingScreenV3(),
        ),
      );
    }

    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return Dialog(
          backgroundColor: Colors.transparent,
          elevation: 0,
          insetPadding: const EdgeInsets.symmetric(horizontal: 20),
          child: Container(
            width: 500,
            height: 200,
            decoration: const BoxDecoration(
              image: DecorationImage(
                image: AssetImage('assets/images/enter_url.png'),
                fit: BoxFit.contain,
              ),
            ),
            child: Center(
              child: Padding(
                padding: const EdgeInsets.only(top: 22),
                child: SizedBox(
                  width: 250,
                  child: TextField(
                    style: const TextStyle(color: Colors.black),
                    cursorColor: Colors.black,
                    controller: searchController,
                    onSubmitted: (val) => submitUrl(dialogContext),
                    decoration: InputDecoration(
                      focusColor: Colors.black,
                      hintText: 'enter_movie_url'.tr,
                      hintStyle: const TextStyle(color: Colors.black),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide.none,
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      suffixIcon: IconButton(
                        icon: const Icon(
                          Icons.search,
                          color: Colors.black,
                        ),
                        onPressed: () => submitUrl(dialogContext),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
