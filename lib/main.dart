import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'screens/splash_screen.dart';
import 'theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: Palette.ink,
      systemNavigationBarIconBrightness: Brightness.light,
    ),
  );
  runApp(const BrownihaApp());
}

class BrownihaApp extends StatelessWidget {
  const BrownihaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'browniha',
      debugShowCheckedModeBanner: false,
      theme: buildBrownihaTheme(),
      home: const SplashScreen(),
    );
  }
}
