import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'models/calculator_models.dart';
import 'models/currency_catalog.dart';
import 'models/unit_system.dart';
import 'screens/home_screen.dart';
import 'screens/splash_screen.dart';
import 'services/ad_service.dart';
import 'services/local_storage_service.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await _initCrashlytics();
  runApp(const PrimeBuildApp());
}

Future<void> _initCrashlytics() async {
  if (kIsWeb ||
      (defaultTargetPlatform != TargetPlatform.android &&
          defaultTargetPlatform != TargetPlatform.iOS)) {
    return;
  }
  try {
    await Firebase.initializeApp();
    final crashlytics = FirebaseCrashlytics.instance;
    await crashlytics.setCrashlyticsCollectionEnabled(kReleaseMode);

    FlutterError.onError = (errorDetails) {
      crashlytics.recordFlutterFatalError(errorDetails);
    };
    PlatformDispatcher.instance.onError = (error, stack) {
      crashlytics.recordError(error, stack, fatal: true);
      return true;
    };
  } catch (_) {
    // Keep app fully usable if Firebase config is unavailable on non-Android targets.
  }
}

class PrimeBuildApp extends StatefulWidget {
  const PrimeBuildApp({super.key});

  @override
  State<PrimeBuildApp> createState() => _PrimeBuildAppState();
}

class _PrimeBuildAppState extends State<PrimeBuildApp> with WidgetsBindingObserver {
  UnitSystem _unitSystem = UnitSystem.metric;
  ThemeMode _themeMode = ThemeMode.light;
  CurrencyInfo _currency = CurrencyCatalog.defaultCurrency;
  bool _hasUserCurrency = false;
  bool _hasPromptedReview = false;
  Set<String> _favorites = Set<String>.from(AppPersistedState.defaultFavorites);
  List<HistoryEntry> _history = [];
  bool _showSplash = true;
  bool _wasBackgrounded = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _loadSavedState();
    AdService.instance.initialize();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused) {
      _wasBackgrounded = true;
    } else if (state == AppLifecycleState.resumed && _wasBackgrounded) {
      _wasBackgrounded = false;
      if (!_showSplash) {
        AdService.instance.showAppOpenAdIfAvailable();
      }
    }
  }

  Future<void> _loadSavedState() async {
    final saved = await LocalStorageService.load();
    CurrencyInfo resolvedCurrency = saved.currency;
    bool hasUserCur = saved.hasUserCurrency;

    if (!hasUserCur) {
      resolvedCurrency = await LocalStorageService.detectDeviceCurrency();
    }

    if (!mounted) return;
    setState(() {
      _unitSystem = saved.unitSystem;
      _themeMode = saved.isDarkMode ? ThemeMode.dark : ThemeMode.light;
      _currency = resolvedCurrency;
      _hasUserCurrency = hasUserCur;
      _hasPromptedReview = saved.hasPromptedReview;
      _favorites = Set<String>.from(saved.favorites);
      _history = List<HistoryEntry>.from(saved.history);
    });
  }

  void _persist() {
    LocalStorageService.save(
      AppPersistedState(
        unitSystem: _unitSystem,
        isDarkMode: _themeMode == ThemeMode.dark,
        currencyCode: _currency.code,
        currencySymbol: _currency.symbol,
        hasUserCurrency: _hasUserCurrency,
        hasPromptedReview: _hasPromptedReview,
        favorites: _favorites,
        history: _history,
      ),
    );
  }

  void _setUnitSystem(UnitSystem next) {
    setState(() => _unitSystem = next);
    _persist();
  }

  void _toggleTheme() {
    setState(() {
      _themeMode = _themeMode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    });
    _persist();
  }

  void _setCurrency(CurrencyInfo info) {
    setState(() {
      _currency = info;
      _hasUserCurrency = true;
    });
    _persist();
  }

  Future<CurrencyInfo> _resetCurrencyToDevice() async {
    final detected = await LocalStorageService.detectDeviceCurrency();
    if (!mounted) return detected;
    setState(() {
      _currency = detected;
      _hasUserCurrency = false;
    });
    _persist();
    return detected;
  }

  void _toggleFavorite(String id) {
    setState(() {
      if (!_favorites.remove(id)) {
        _favorites.add(id);
      }
    });
    _persist();
  }

  bool _addHistory(HistoryEntry entry) {
    bool shouldPrompt = false;
    setState(() {
      _history.insert(0, entry);
      if (!_hasPromptedReview && _history.length >= 3) {
        _hasPromptedReview = true;
        shouldPrompt = true;
      }
    });
    _persist();
    return shouldPrompt;
  }

  void _removeHistoryAt(int index) {
    if (index < 0 || index >= _history.length) return;
    setState(() => _history.removeAt(index));
    _persist();
  }

  void _clearHistory() {
    setState(() => _history.clear());
    _persist();
  }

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
                onUnitSystemChanged: _setUnitSystem,
                isDarkMode: _themeMode == ThemeMode.dark,
                onToggleTheme: _toggleTheme,
                currency: _currency,
                onCurrencyChanged: _setCurrency,
                onResetCurrencyToDevice: _resetCurrencyToDevice,
                favorites: _favorites,
                onToggleFavorite: _toggleFavorite,
                history: _history,
                onAddHistory: _addHistory,
                onRemoveHistoryAt: _removeHistoryAt,
                onClearHistory: _clearHistory,
              ),
      ),
    );
  }
}
