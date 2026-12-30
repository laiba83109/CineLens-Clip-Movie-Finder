import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:movie_finder/constants/colors.dart';
import 'package:url_launcher/url_launcher.dart';

Future<void> LaunchUrl(String url) async {
  final Uri _url = Uri.parse(url);
  if (!await launchUrl(_url)) {
    throw Exception('Could not launch $_url');
  }
}

void setupFCM() {
  FirebaseMessaging messaging = FirebaseMessaging.instance;

  Future(() async {
    try {
      await messaging.requestPermission();
      final token = await messaging.getToken();
      debugPrint('FCM Token: $token');
    } catch (e) {
      debugPrint('setupFCM error: $e');
    }
  });

  FirebaseMessaging.onMessage.listen((RemoteMessage message) {
    debugPrint('Message received: ${message.notification?.title}');
  });

  FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
    debugPrint('App opened by notification: ${message.notification?.title}');
  });
}

// Sending Analytics
// Future<void> sendAnalytics(FirebaseAnalytics analytics, String name) async {
//   await analytics.logEvent(name: name, parameters: <String, dynamic>{});
// }

/// Custom toast function with app theme color (orange)
void showThemeToast(String message) {
  // Store previous colors
  final previousBgColor = EasyLoading.instance.backgroundColor;
  final previousIndicatorColor = EasyLoading.instance.indicatorColor;

  // Set theme colors for this toast
  EasyLoading.instance.backgroundColor = appThemeColor;
  EasyLoading.instance.indicatorColor = appThemeColor;

  EasyLoading.showToast(
    message,
    toastPosition: EasyLoadingToastPosition.center,
    duration: const Duration(seconds: 2),
    maskType: EasyLoadingMaskType.clear,
    dismissOnTap: true,
  );

  // Reset to original colors after delay
  Future.delayed(const Duration(milliseconds: 2100), () {
    EasyLoading.instance.backgroundColor = previousBgColor;
    EasyLoading.instance.indicatorColor = previousIndicatorColor;
  });
}
