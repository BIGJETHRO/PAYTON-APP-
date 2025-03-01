import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:payton/screens/splash_screen.dart';
import 'package:payton/theme/theme.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Handle background messages
@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();
  print("Handling background message: ${message.messageId}");
}

// Initialize the local notifications plugin
final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
    FlutterLocalNotificationsPlugin();

// Channel for Android notifications
const AndroidNotificationChannel channel = AndroidNotificationChannel(
  'high_importance_channel',
  'High Importance Notifications',
  description: 'This channel is used for important notifications.',
  importance: Importance.high,
);

// Setup and store FCM token
Future<void> setupToken() async {
  String? token = await FirebaseMessaging.instance.getToken();
  final SharedPreferences pref = await SharedPreferences.getInstance();

  await pref.setString('fcmToken', token!);
  print("FCM Token: $token");

  // Set up token refresh listener
  FirebaseMessaging.instance.onTokenRefresh.listen((newToken) async {
    await pref.setString('fcmToken', newToken);
    print("FCM Token refreshed: $newToken");
    // You might want to send the new token to your server here
  });
}

// Initialize notification settings and handlers
Future<void> initializeNotifications() async {
  // Request notification permission
  await FirebaseMessaging.instance.requestPermission(
    alert: true,
    badge: true,
    sound: true,
    provisional: false,
  );
  // Set up background message handler
  FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

  // Initialize local notifications plugin
  const AndroidInitializationSettings initializationSettingsAndroid =
      AndroidInitializationSettings('@mipmap/ic_launcher');

  const DarwinInitializationSettings initializationSettingsIOS =
      DarwinInitializationSettings(
    requestAlertPermission: true,
    requestBadgePermission: true,
    requestSoundPermission: true,
  );

  const InitializationSettings initializationSettings = InitializationSettings(
    android: initializationSettingsAndroid,
    iOS: initializationSettingsIOS,
  );

  await flutterLocalNotificationsPlugin.initialize(
    initializationSettings,
    onDidReceiveNotificationResponse: (NotificationResponse details) {
      // Handle notification tap when app is in foreground or background
      print("Notification tapped: ${details.payload}");
      // You can navigate to a specific screen based on the payload here
    },
  );

  // Create notification channel for Android
  await flutterLocalNotificationsPlugin
      .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>()
      ?.createNotificationChannel(channel);

  // Request permission for iOS
  await FirebaseMessaging.instance.setForegroundNotificationPresentationOptions(
    alert: true,
    badge: true,
    sound: true,
  );

// Handle foreground messages
  FirebaseMessaging.onMessage.listen((RemoteMessage message) {
    print("Foreground message received: ${message.notification?.title}");

    RemoteNotification? notification = message.notification;
    AndroidNotification? android = message.notification?.android;

    // Show notification if it has a notification payload
    if (notification != null) {
      flutterLocalNotificationsPlugin.show(
        notification.hashCode,
        notification.title,
        notification.body,
        NotificationDetails(
          android: AndroidNotificationDetails(
            channel.id,
            channel.name,
            channelDescription: channel.description,
            // Use the resource name directly instead of android.smallIcon
            //  icon: '@mipmap/ic_launcher', // or 'ic_launcher' if you don't have a custom icon
          ),
          iOS: const DarwinNotificationDetails(),
        ),
        payload: message.data['route'] ?? '',
      );
    }
  });
  // Handle notification click when app is terminated
  FirebaseMessaging.instance.getInitialMessage().then((RemoteMessage? message) {
    if (message != null) {
      print("App opened from terminated state via notification");
      // Navigate based on the deep link or payload
      // Navigator.pushNamed(context, route, arguments: message.data);
    }
  });

  // Handle notification click when app is in background
  FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
    print("App opened from background state via notification");
    // Navigate based on the deep link or payload
    // Navigator.pushNamed(context, route, arguments: message.data);
  });
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);

  // Initialize Firebase before using any Firebase services
  await Firebase.initializeApp();

  // Initialize notifications handling
  await initializeNotifications();

  // Setup FCM token after Firebase initialization
  await setupToken();

  runApp(const ProviderScope(
    child: MyApp(),
  ));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(builder: (_, child) {
      return MaterialApp(
        debugShowCheckedModeBanner: false,
        home: const SplashScreen(),
        theme: lightMode,
        darkTheme: darkMode,
      );
    });
  }
}
