import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:get/get.dart';

class NotificationService {
  static bool _permissionRequested = false;
  static bool _fcmListenerRegistered = false;

  FirebaseMessaging messaging = FirebaseMessaging.instance;
  final FlutterLocalNotificationsPlugin _flutterLocalNotificationsPlugin =
      FlutterLocalNotificationsPlugin();
  bool _localInitialized = false;

  Future<void> initLocalNotifications(
    BuildContext context,
    RemoteMessage message,
  ) async {
    await _ensureLocalInitialized();
  }

  Future<void> _ensureLocalInitialized() async {
    if (_localInitialized) return;
    const androidInitialization =
        AndroidInitializationSettings("@mipmap/ic_launcher");
    const iosInitialization = DarwinInitializationSettings();
    const initializationsettings = InitializationSettings(
      android: androidInitialization,
      iOS: iosInitialization,
    );
    await _flutterLocalNotificationsPlugin.initialize(
      initializationsettings,
      onDidReceiveNotificationResponse: (payload) {},
    );
    _localInitialized = true;
  }

  Future<void> requestNotificationPermissionOnce() async {
    if (_permissionRequested) return;
    _permissionRequested = true;
    await requestNotificationPermission();
  }

  Future<void> requestNotificationPermission() async {
    _permissionRequested = true;
    try {
      final settings = await messaging.requestPermission(
        alert: true,
        announcement: true,
        badge: true,
        carPlay: true,
        criticalAlert: true,
        provisional: true,
        sound: true,
      );

      if (settings.authorizationStatus == AuthorizationStatus.authorized) {
        debugPrint("allowed permission");
      } else if (settings.authorizationStatus ==
          AuthorizationStatus.provisional) {
        debugPrint("provisional permission");
      } else {
        debugPrint("denied permission");
      }
    } catch (e) {
      debugPrint("requestNotificationPermission error: $e");
    }
  }

  Future<String?> getDevicetoken() async {
    try {
      return await messaging.getToken();
    } catch (e) {
      debugPrint("getDevicetoken error: $e");
      return null;
    }
  }

  void firebasenotificationinit() {
    if (_fcmListenerRegistered) return;
    _fcmListenerRegistered = true;
    FirebaseMessaging.onMessage.listen((message) {
      showNotification(message);
    });
  }

  Future<void> showNotification(RemoteMessage message) async {
    try {
      await _ensureLocalInitialized();

      final notification = message.notification;
      final title = notification?.title ??
          message.data['title']?.toString() ??
          'Movie Finder'.tr;
      final body =
          notification?.body ?? message.data['body']?.toString() ?? '';
      if (body.isEmpty && notification == null) return;

      const AndroidNotificationChannel channel = AndroidNotificationChannel(
        'high_importance_channel',
        'High Importance Notifications',
        description: 'This channel is used for important notifications.',
        importance: Importance.high,
        playSound: true,
      );
      final AndroidNotificationDetails androidNotificationDetails =
          AndroidNotificationDetails(
        channel.id,
        channel.name,
        channelDescription: channel.description,
        importance: Importance.high,
        priority: Priority.high,
        playSound: true,
        icon: "@mipmap/ic_launcher",
      );
      const DarwinNotificationDetails darwinNotificationDetails =
          DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
      );
      final NotificationDetails notificationDetails = NotificationDetails(
        android: androidNotificationDetails,
        iOS: darwinNotificationDetails,
      );

      await _flutterLocalNotificationsPlugin.show(
        notification?.hashCode ?? message.hashCode,
        title,
        body,
        notificationDetails,
      );
    } catch (e) {
      debugPrint("showNotification error: $e");
    }
  }

  Future<void> processcompleteNotification(String message) async {
    try {
      await _ensureLocalInitialized();

      const AndroidNotificationChannel channel = AndroidNotificationChannel(
        'high_importance_channel',
        'High Importance Notifications',
        description: 'This channel is used for important notifications.',
        importance: Importance.high,
        playSound: true,
      );
      final AndroidNotificationDetails androidNotificationDetails =
          AndroidNotificationDetails(
        channel.id,
        channel.name,
        channelDescription: channel.description,
        importance: Importance.high,
        priority: Priority.high,
        playSound: true,
        icon: "@mipmap/ic_launcher",
      );
      const DarwinNotificationDetails darwinNotificationDetails =
          DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
      );
      final NotificationDetails notificationDetails = NotificationDetails(
        android: androidNotificationDetails,
        iOS: darwinNotificationDetails,
      );
      await _flutterLocalNotificationsPlugin.show(
        1,
        'Movie Finder'.tr,
        message,
        notificationDetails,
      );
    } catch (e) {
      debugPrint("processcompleteNotification error: $e");
    }
  }
}
