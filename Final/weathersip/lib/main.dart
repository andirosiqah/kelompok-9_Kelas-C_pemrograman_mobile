import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';

import 'firebase_options.dart';
import 'providers/water_provider.dart';
import 'screens/auth_gate.dart';
import 'theme/app_theme.dart';
import 'providers/weather_provider.dart';
import 'services/notification_service.dart';  

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  await NotificationService.instance.init();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => WaterProvider()),
        ChangeNotifierProvider(create: (_) => WeatherProvider()..load()),
      ],
      child: const WeatherSipApp(),
    ),
  );
}

class WeatherSipApp extends StatelessWidget {
  const WeatherSipApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      scaffoldMessengerKey: NotificationService.messengerKey, 
      navigatorKey: NotificationService.navigatorKey,
      title: 'WeatherSip',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: const AuthGate(),
    );
  }
}
