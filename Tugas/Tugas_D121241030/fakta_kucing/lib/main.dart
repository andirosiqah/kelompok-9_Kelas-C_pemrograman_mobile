import 'package:flutter/material.dart';

import 'ui/screens/home_screen.dart';
import 'ui/widgets/cat_palette.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Fakta Meong',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: CatPalette.background,
        colorScheme: ColorScheme.fromSeed(
          seedColor: CatPalette.amber,
          brightness: Brightness.dark,
        ),
      ),
      home: const HomeScreen(),
    );
  }
}