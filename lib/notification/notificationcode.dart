import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;

class notification {
  final FlutterLocalNotificationsPlugin _flutterLocalNotificationsPlugin =
      FlutterLocalNotificationsPlugin();

  final AndroidInitializationSettings _androidInitializationSettings =
      AndroidInitializationSettings('AHAARBOX');

  void initialiseNotification() async {
    InitializationSettings initializationSettings =
        InitializationSettings(android: _androidInitializationSettings);
    await _flutterLocalNotificationsPlugin.initialize(initializationSettings);
  }

  void initLocalNotifications(
    BuildContext context,
    RemoteMessage message,
  ) async {
    print("load ${message.toString()}");
    var androidInitializationSettings =
        const AndroidInitializationSettings('@mipmap/ic_launcher');
    var initializationSetting = InitializationSettings(
      android: androidInitializationSettings,
    );
    await _flutterLocalNotificationsPlugin.initialize(initializationSetting,
        onDidReceiveNotificationResponse: (payload) {
      handleMessage(context, message);
    });
  }

  void handleMessage(BuildContext context, RemoteMessage message) {
    // Get.to( Videos_call());
  }

  Future<void> showNotification(RemoteMessage message) async {
    debugPrint("Message: ${message.data}");

    String? imageUrl = message.data['post_image']; // Get image URL
    print("Image URL: $imageUrl");

    AndroidNotificationChannel channel = AndroidNotificationChannel(
      Random.secure().nextInt(100000).toString(),
      "High Importance Notification",
      importance: Importance.max,
      playSound: true,
    );

    BigPictureStyleInformation? bigPictureStyle;

    // **Download the Image First**
    if (imageUrl != null && imageUrl.isNotEmpty) {
      try {
        final String localPath = await _downloadAndSaveImage(imageUrl, 'post_image.jpg');

        bigPictureStyle = BigPictureStyleInformation(
          FilePathAndroidBitmap(localPath), // Use the downloaded local image
          contentTitle: message.notification?.title,
          summaryText: message.notification?.body,
        );

      } catch (e) {
        print("Error downloading image: $e");
      }
    }

    AndroidNotificationDetails androidNotificationDetails =
    AndroidNotificationDetails(
      channel.id.toString(),
      channel.name.toString(),
      channelDescription: "Your Channel Description",
      importance: Importance.high,
      priority: Priority.high,
      ticker: "ticker",
      styleInformation: bigPictureStyle, // Apply image style if available
    );

    NotificationDetails notificationDetails =
    NotificationDetails(android: androidNotificationDetails);

    Future.delayed(Duration.zero, () {
      _flutterLocalNotificationsPlugin.show(
        0,
        message.notification?.title ?? "No Title",
        message.notification?.body ?? "No Body",
        notificationDetails,
      );
    });
  }

  Future<String> _downloadAndSaveImage(String url, String fileName) async {
    final response = await http.get(Uri.parse(url)); // Download image
    final Directory directory = await getApplicationDocumentsDirectory();
    final String filePath = '${directory.path}/$fileName';
    final File file = File(filePath);
    await file.writeAsBytes(response.bodyBytes); // Save file locally
    return filePath; // Return local path
  }

  void firebaseinit(BuildContext context) {
    FirebaseMessaging.onMessage.listen((message) async {
      var shared_preferences = await SharedPreferences.getInstance();

      initLocalNotifications(context, message);
      showNotification(message);
      if (message.data["call"] != null) {
      } else {
        initLocalNotifications(context, message);
        showNotification(message);
      }
    });
  }

  void ifAcceptedThenRedirectToAgora(channelname, token) {}
}
