import 'dart:convert';
import 'dart:ui' show PlatformDispatcher;
import 'package:flutter/services.dart';
import '../models/calculator_models.dart';
import '../models/currency_catalog.dart';
import '../models/unit_system.dart';

class AppPersistedState {
  const AppPersistedState({
    required this.unitSystem,
    required this.isDarkMode,
    required this.currencyCode,
    required this.currencySymbol,
    required this.hasUserCurrency,
    required this.hasPromptedReview,
    required this.favorites,
    required this.history,
  });

  static const Set<String> defaultFavorites = {
    'concrete_slab',
    'brick_wall',
    'rebar_weight',
    'roof_pitch',
  };

  factory AppPersistedState.defaults() => const AppPersistedState(
        unitSystem: UnitSystem.metric,
        isDarkMode: false,
        currencyCode: 'USD',
        currencySymbol: '\$',
        hasUserCurrency: false,
        hasPromptedReview: false,
        favorites: defaultFavorites,
        history: [],
      );

  final UnitSystem unitSystem;
  final bool isDarkMode;
  final String currencyCode;
  final String currencySymbol;
  final bool hasUserCurrency;
  final bool hasPromptedReview;
  final Set<String> favorites;
  final List<HistoryEntry> history;

  CurrencyInfo get currency => CurrencyCatalog.byCodeOrSymbol(
        code: currencyCode,
        symbol: currencySymbol,
      );

  Map<String, dynamic> toJson() => {
        'unitSystem': unitSystem.name,
        'isDarkMode': isDarkMode,
        'currencyCode': currencyCode,
        'currencySymbol': currencySymbol,
        'hasUserCurrency': hasUserCurrency,
        'hasPromptedReview': hasPromptedReview,
        'favorites': favorites.toList(),
        'history': history.take(100).map((e) => e.toJson()).toList(),
      };

  factory AppPersistedState.fromJson(Map<String, dynamic> json) {
    final unitName = json['unitSystem']?.toString();
    final unit = unitName == UnitSystem.imperial.name
        ? UnitSystem.imperial
        : UnitSystem.metric;
    final dark = json['isDarkMode'] == true;
    final rawCode = json['currencyCode']?.toString();
    final rawSymbol = json['currencySymbol']?.toString();
    final resolved = CurrencyCatalog.byCodeOrSymbol(
      code: rawCode,
      symbol: rawSymbol,
    );
    final hasUserCur = json['hasUserCurrency'] == true;
    final hasPromptedRev = json['hasPromptedReview'] == true;

    final rawFavs = json['favorites'];
    final favs = rawFavs is List
        ? rawFavs.map((e) => e.toString()).toSet()
        : defaultFavorites;

    final rawHist = json['history'];
    final hist = <HistoryEntry>[];
    if (rawHist is List) {
      for (final item in rawHist) {
        if (item is Map<String, dynamic>) {
          final parsed = HistoryEntry.tryFromJson(item);
          if (parsed != null) hist.add(parsed);
        } else if (item is Map) {
          final parsed = HistoryEntry.tryFromJson(Map<String, dynamic>.from(item));
          if (parsed != null) hist.add(parsed);
        }
      }
    }

    return AppPersistedState(
      unitSystem: unit,
      isDarkMode: dark,
      currencyCode: resolved.code,
      currencySymbol: resolved.symbol,
      hasUserCurrency: hasUserCur,
      hasPromptedReview: hasPromptedRev,
      favorites: favs,
      history: hist,
    );
  }
}

class LocalStorageService {
  static const MethodChannel _channel = MethodChannel(
    'com.primebuild.constructioncalculator/actions',
  );

  static Future<AppPersistedState> load() async {
    try {
      final raw = await _channel.invokeMethod<String>('readStorage');
      if (raw != null && raw.isNotEmpty) {
        final decoded = jsonDecode(raw);
        if (decoded is Map<String, dynamic>) {
          return AppPersistedState.fromJson(decoded);
        }
      }
    } catch (_) {
      // Fallback cleanly to defaults on platforms without native storage channel
    }
    return AppPersistedState.defaults();
  }

  static Future<void> save(AppPersistedState state) async {
    try {
      await _channel.invokeMethod<bool>('writeStorage', {
        'content': jsonEncode(state.toJson()),
      });
    } catch (_) {
      // Ignore quietly on non-Android platforms
    }
  }

  /// Offline, zero-permission device currency detection:
  /// 1. SIM / Mobile Network ISO country (Android TelephonyManager, no permission needed)
  /// 2. Device Timezone (handles Wi-Fi tablets left on English US)
  /// 3. Device Locale country (Android & iOS/macOS/Web)
  /// 4. Safe USD fallback
  static Future<CurrencyInfo> detectDeviceCurrency() async {
    try {
      final raw = await _channel.invokeMethod<Map<dynamic, dynamic>>('getDeviceRegion');
      if (raw != null && raw.isNotEmpty) {
        final sim = raw['simCountry']?.toString().trim().toUpperCase() ?? '';
        final net = raw['networkCountry']?.toString().trim().toUpperCase() ?? '';
        final localeCountry = raw['localeCountry']?.toString().trim().toUpperCase() ?? '';
        final nativeCurrencyCode = raw['currencyCode']?.toString().trim().toUpperCase() ?? '';
        final tz = raw['timezone']?.toString().trim() ?? '';

        // If SIM or cellular network country is available, trust it directly
        if (sim.length == 2 || net.length == 2) {
          final carrierCountry = sim.length == 2 ? sim : net;
          return CurrencyCatalog.resolveFromRegion(
            countryCode: carrierCountry,
            currencyCode: nativeCurrencyCode,
            timezone: tz,
          );
        }

        // On Wi-Fi-only devices, if timezone indicates a non-US region while locale is default US,
        // prefer timezone so users in PK/UK/IN/UAE/EU get their local currency automatically.
        if (tz.isNotEmpty && !tz.startsWith('America/') && (localeCountry.isEmpty || localeCountry == 'US')) {
          final tzResolved = CurrencyCatalog.resolveFromRegion(timezone: tz);
          if (tzResolved.code != 'USD') return tzResolved;
        }

        return CurrencyCatalog.resolveFromRegion(
          countryCode: localeCountry,
          currencyCode: nativeCurrencyCode,
          timezone: tz,
        );
      }
    } catch (_) {
      // Fall through to Flutter PlatformDispatcher locale on non-Android platforms
    }

    final countryCode = PlatformDispatcher.instance.locale.countryCode;
    return CurrencyCatalog.resolveFromRegion(countryCode: countryCode);
  }
}
