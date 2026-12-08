import 'package:flutter/material.dart';
import 'models/unit_system.dart';
import 'screens/home_screen.dart';
import 'screens/splash_screen.dart';
import 'theme/app_theme.dart';

void main() {
  runApp(const PrimeBuildApp());
}

class PrimeBuildApp extends StatefulWidget {
  const PrimeBuildApp({super.key});

  @override
  State<PrimeBuildApp> createState() => _PrimeBuildAppState();
}

class _PrimeBuildAppState extends State<PrimeBuildApp> {
  UnitSystem _unitSystem = UnitSystem.metric;
  ThemeMode _themeMode = ThemeMode.light;
  bool _showSplash = true;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'PrimeBuild',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: _themeMode,
      home: AnimatedSwitcher(
        duration: const Duration(milliseconds: 360),
        switchInCurve: Curves.easeOut,
        switchOutCurve: Curves.easeIn,
        child: _showSplash
            ? SplashScreen(
                key: const ValueKey('splash'),
                onFinished: () => setState(() => _showSplash = false),
              )
            : HomeScreen(
                key: const ValueKey('home'),
                unitSystem: _unitSystem,
                onUnitSystemChanged: (u) => setState(() => _unitSystem = u),
                isDarkMode: _themeMode == ThemeMode.dark,
                onToggleTheme: () => setState(() {
                  _themeMode =
                      _themeMode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
                }),
              ),
      ),
    );
  }
}
