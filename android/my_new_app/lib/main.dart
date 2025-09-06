import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:my_new_app/Profile.dart';
import 'package:my_new_app/notification/Notification.dart';
import 'package:my_new_app/pages/OTP.dart';
import 'package:my_new_app/pages/Signin.dart';
import 'package:my_new_app/pages/Signup.dart';
import 'package:my_new_app/pages/api_handlers/ApiHandlers.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';
import 'package:my_new_app/pages/HomePage.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'dart:io' as platform;
import 'dart:developer' as developer;

final FlutterLocalNotificationsPlugin initialPlugin =
    FlutterLocalNotificationsPlugin();

Future<void> requestPermission() async {
  final status = await Permission.notification.status;
  if (status.isDenied || status.isRestricted || status.isLimited) {
    final result = await Permission.notification.request();
    developer.log('Notification permission result: $result');
  } else {
    developer.log('Notification permission already granted.');
  }
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  tzdata.initializeTimeZones();

  const AndroidInitializationSettings androidSettings =
      AndroidInitializationSettings('@mipmap/ic_launcher');
  const InitializationSettings initializationSettings = InitializationSettings(
    android: androidSettings,
  );

  await initialPlugin.initialize(
    initializationSettings,
    onDidReceiveNotificationResponse: (NotificationResponse response) {
      final payload = response.payload;
      if (payload == 'instant_react') {
        navigatorKey.currentState?.pushNamedAndRemoveUntil(
          '/otp/${response.id}',
          (route) => false,
        );
      }
    },
  );

  if (platform.Platform.isAndroid) {
    await requestPermission();
  }

  runApp(const MyApp());
}

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    _loadVerificationStatus();
  }

  Future<void> _loadVerificationStatus() async {
    final prefs = await SharedPreferences.getInstance();
    bool verified = prefs.getBool('is_logged') ?? false;
    isVarified.value = verified;
    print(isVarified.value);
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [ChangeNotifierProvider(create: (_) => Apihandlers())],
      child: ValueListenableBuilder<bool>(
        valueListenable: isVarified,
        builder: (context, value, _) {
          return MaterialApp(
            debugShowCheckedModeBanner: false,
            navigatorKey: navigatorKey,
            home: value ? const Profile() : const Signin(),
            routes: {'/signup': (context) => const Signup()},
            onGenerateRoute: (settings) {
              if (settings.name != null && settings.name!.startsWith('/otp/')) {
                final email = settings.name!.replaceFirst('/otp/', '');
                return MaterialPageRoute(
                  builder: (context) => Otp(email: email, number: 'dsfsf'),
                );
              }
              return MaterialPageRoute(builder: (_) => const Homepage());
            },
          );
        },
      ),
    );
  }
}
