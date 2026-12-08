import 'package:flutter/material.dart';
import 'models/unit_system.dart';
import 'screens/home_screen.dart';
import 'theme/app_theme.dart';

void main() {
  runApp(const ConstructionCalculatorApp());
}

class ConstructionCalculatorApp extends StatefulWidget {
  const ConstructionCalculatorApp({super.key});

  @override
  State<ConstructionCalculatorApp> createState() => _ConstructionCalculatorAppState();
}

class _ConstructionCalculatorAppState extends State<ConstructionCalculatorApp> {
  UnitSystem _unitSystem = UnitSystem.metric;
  ThemeMode _themeMode = ThemeMode.light;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Construction Calculator',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: _themeMode,
      home: HomeScreen(
        unitSystem: _unitSystem,
        onUnitSystemChanged: (u) => setState(() => _unitSystem = u),
        isDarkMode: _themeMode == ThemeMode.dark,
        onToggleTheme: () => setState(() {
          _themeMode = _themeMode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
        }),
      ),
    );
  }
}
