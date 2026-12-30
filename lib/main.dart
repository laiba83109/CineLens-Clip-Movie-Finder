import 'dart:async';

import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:get/get_navigation/src/root/get_material_app.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:movie_finder/api/api_handler.dart';
import 'package:movie_finder/constants/colors.dart';
import 'package:movie_finder/constants/constants.dart';
import 'package:movie_finder/constants/languages.dart';
import 'package:movie_finder/firebase_options.dart';
import 'package:movie_finder/functions/custom_ad_service.dart';
import 'package:movie_finder/functions/notification_service.dart';
import 'package:movie_finder/providers/ads_Provider.dart';
import 'package:movie_finder/providers/file_provider.dart';
import 'package:movie_finder/providers/language_pro.dart';
import 'package:movie_finder/providers/purchase_controller.dart';
import 'package:movie_finder/screens/OnBoarding/SplashPage.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

late FirebaseAnalytics analytics;
late FirebaseAnalyticsObserver observer;
String? lang;

Future<void>? _mobileAdsInitFuture;

/// Ensures MobileAds.instance.initialize() runs once and lets ad callers await
/// completion so ad loads never force synchronous main-thread SDK init.
Future<void> ensureMobileAdsInitialized() {
  return _mobileAdsInitFuture ??= _initializeMobileAdsSafe();
}

Future<void> _initializeMobileAdsSafe() async {
  try {
    await MobileAds.instance.initialize();
  } catch (e) {
    debugPrint('MobileAds init error: $e');
  }
}

bool _isTransientError(Object error) {
  final msg = error.toString().toLowerCase();
  return msg.contains('socketexception') ||
      msg.contains('dioexception') ||
      msg.contains('connection abort') ||
      msg.contains('connection errored') ||
      msg.contains('already_active') ||
      msg.contains('already running') ||
      msg.contains('network_error') ||
      msg.contains('failed host lookup') ||
      msg.contains('software caused connection abort');
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  analytics = FirebaseAnalytics.instance;
  observer = FirebaseAnalyticsObserver(analytics: analytics);

  FlutterError.onError = (details) {
    FlutterError.presentError(details);
    FirebaseCrashlytics.instance.recordFlutterError(
      details,
      fatal: !_isTransientError(details.exception),
    );
  };

  PlatformDispatcher.instance.onError = (error, stack) {
    FirebaseCrashlytics.instance.recordError(
      error,
      stack,
      fatal: !_isTransientError(error),
    );
    return true;
  };

  // Initialize Preferences and hydrate entitlements synchronously before runApp.
  prefs = await SharedPreferences.getInstance();
  lang = prefs.getString('lang') ?? "en";
  PurchaseController.hydrateFromPrefs(prefs);

  // Check for Widget Launch
  bool isWidgetLaunch = false;
  const platform = MethodChannel('com.appexsoft.cinelens.moviefinder/widget');
  try {
    isWidgetLaunch =
        (await platform.invokeMethod<bool>('checkWidgetLaunch')) ?? false;
  } catch (e) {
    debugPrint("Error checking widget launch in main: $e");
  }

  // Configure EasyLoading style
  EasyLoading.instance.displayDuration = const Duration(seconds: 2);
  EasyLoading.instance.loadingStyle = EasyLoadingStyle.custom;
  EasyLoading.instance.backgroundColor = primaryColor;
  EasyLoading.instance.indicatorColor = const Color(0xffFF900E);
  EasyLoading.instance.textColor = Colors.white;
  EasyLoading.instance.toastPosition = EasyLoadingToastPosition.bottom;

  runApp(MyApp(lang: lang ?? "en", isWidgetLaunch: isWidgetLaunch));

  // Defer ads / FCM / remote config work until after the first frame so cold
  // start stays off the ANR path.
  WidgetsBinding.instance.addPostFrameCallback((_) {
    unawaited(_initDeferredServices());
  });
}

Future<void> _initDeferredServices() async {
  unawaited(SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge));

  // Let the first frame / window focus settle before heavy SDK work.
  await Future<void>.delayed(const Duration(milliseconds: 600));

  if (!PurchaseController.isAdFree) {
    await ensureMobileAdsInitialized();
  }

  try {
    NotificationService().firebasenotificationinit();
  } catch (e) {
    debugPrint('Notification init error: $e');
  }

  if (!PurchaseController.isAdFree) {
    unawaited(CustomAdService.fetchAds());
  }
}

class MyApp extends StatefulWidget {
  final String lang;
  final bool isWidgetLaunch;

  MyApp({super.key, required this.lang, required this.isWidgetLaunch});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> with WidgetsBindingObserver {
  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (context) => updatelang()),
        ChangeNotifierProvider(create: (context) => GoogleAdsController()),
        ChangeNotifierProvider(create: (context) => FileProvider()),
        ChangeNotifierProvider(create: (context) => APIHandler()),
        ChangeNotifierProvider(create: ((context) => PurchaseController())),
      ],
      child: GetMaterialApp(
        debugShowCheckedModeBanner: false,
        translations: languages(),
        locale: Locale(widget.lang.toString()),
        fallbackLocale: const Locale('en', 'US'),
        title: 'Movie Finder',
        theme: ThemeData.dark(useMaterial3: false),
        home: SplashScreen(
          lang: widget.lang,
          isWidgetLaunch: widget.isWidgetLaunch,
        ),
        builder: (context, child) {
          final MediaQueryData? data = MediaQuery.maybeOf(context);
          if (data != null) {
            myheight = data.size.height;
            mywidth = data.size.width;
          }
          return FlutterEasyLoading(child: child);
        },
      ),
    );
  }
}
