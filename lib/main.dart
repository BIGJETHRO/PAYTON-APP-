import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:firebase_remote_config/firebase_remote_config.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:payton/ui/screens/splash_screen.dart';
import 'package:payton/ui/theme/theme.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';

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

// Initialize Firebase Remote Config
Future<FirebaseRemoteConfig> initializeRemoteConfig() async {
  final remoteConfig = FirebaseRemoteConfig.instance;

  // Set configuration settings
  await remoteConfig.setConfigSettings(RemoteConfigSettings(
    fetchTimeout: const Duration(minutes: 1),
    minimumFetchInterval: const Duration(hours: 1),
  ));

  // Set default values
  await remoteConfig.setDefaults(<String, dynamic>{
    'minimum_app_version': '1.0.0',
    'force_update': false,
    'update_message':
        'A new version of the app is available. Please update to continue using the app.',
    'update_button_text': 'Update Now',
  });

  try {
    // Fetch and activate the remote config
    await remoteConfig.fetchAndActivate();
    print("Remote Config fetched and activated successfully");
  } catch (e) {
    print("Failed to fetch remote config: $e");
  }

  return remoteConfig;
}

// Check if app needs update
Future<bool> checkForUpdate(FirebaseRemoteConfig remoteConfig) async {
  try {
    final PackageInfo packageInfo = await PackageInfo.fromPlatform();
    final String currentVersion = packageInfo.version;
    final String minimumVersion = remoteConfig.getString('minimum_app_version');

    print("Current version: $currentVersion");
    print("Minimum version: $minimumVersion");

    // Compare versions (simple string comparison - you might want to use a proper version comparison library)
    return _isVersionLower(currentVersion, minimumVersion);
  } catch (e) {
    print("Error checking for update: $e");
    return false;
  }
}

// Simple version comparison (you might want to use a proper version comparison library)
bool _isVersionLower(String currentVersion, String minimumVersion) {
  List<int> current = currentVersion.split('.').map(int.parse).toList();
  List<int> minimum = minimumVersion.split('.').map(int.parse).toList();

  // Pad with zeros if lengths are different
  while (current.length < minimum.length) current.add(0);
  while (minimum.length < current.length) minimum.add(0);

  for (int i = 0; i < current.length; i++) {
    if (current[i] < minimum[i]) return true;
    if (current[i] > minimum[i]) return false;
  }
  return false;
}

// Show update dialog
void showUpdateDialog(BuildContext context, FirebaseRemoteConfig remoteConfig) {
  final String message = remoteConfig.getString('update_message');
  final String buttonText = remoteConfig.getString('update_button_text');
  final bool forceUpdate = remoteConfig.getBool('force_update');

  showDialog(
    context: context,
    barrierDismissible: !forceUpdate,
    builder: (BuildContext context) {
      return PopScope(
        canPop: !forceUpdate,
        child: AlertDialog(
          title: const Text('Update Required'),
          content: Text(message),
          actions: [
            if (!forceUpdate)
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Later'),
              ),
            ElevatedButton(
              onPressed: () => _launchPlayStore(),
              child: Text(buttonText),
            ),
          ],
        ),
      );
    },
  );
}

// Launch Play Store
Future<void> _launchPlayStore() async {
  try {
    final PackageInfo packageInfo = await PackageInfo.fromPlatform();
    final String packageName = packageInfo.packageName;
    final Uri playStoreUri =
        Uri.parse('https://play.google.com/store/apps/details?id=$packageName');

    if (await canLaunchUrl(playStoreUri)) {
      await launchUrl(playStoreUri, mode: LaunchMode.externalApplication);
    } else {
      print('Could not launch Play Store');
    }
  } catch (e) {
    print('Error launching Play Store: $e');
  }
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
  await dotenv.load(fileName: ".env");
  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);

  // Initialize Firebase before using any Firebase services
  await Firebase.initializeApp();

  // Initialize notifications handling
  await initializeNotifications();

  // Setup FCM token after Firebase initialization
  await setupToken();

  // Initialize Remote Config
  final remoteConfig = await initializeRemoteConfig();

  runApp(ProviderScope(
    child: MyApp(remoteConfig: remoteConfig),
  ));
}

class MyApp extends StatefulWidget {
  final FirebaseRemoteConfig remoteConfig;

  const MyApp({super.key, required this.remoteConfig});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  @override
  void initState() {
    super.initState();
    // Check for updates after the app is built
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkForUpdates();
    });
  }

  Future<void> _checkForUpdates() async {
    final needsUpdate = await checkForUpdate(widget.remoteConfig);
    if (needsUpdate && mounted) {
      showUpdateDialog(context, widget.remoteConfig);
    }
  }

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
