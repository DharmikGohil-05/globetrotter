import 'package:flutter/material.dart';
import 'constants/colors.dart';
import 'screens/splash_screen.dart';

void main() {
  runApp(const GlobeTrotterApp());
}

class GlobeTrotterApp extends StatelessWidget {
  const GlobeTrotterApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'GlobeTrotter',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: AppColors.warmCream,
        colorScheme: const ColorScheme.light(
          primary: AppColors.sageGreen,
          secondary: AppColors.deepForest,
          surface: AppColors.warmCream,
          onPrimary: AppColors.softWhite,
          onSecondary: AppColors.softWhite,
          onSurface: AppColors.deepCharcoal,
        ),
      ),
      home: const SplashScreen(),
    );
  }
}
