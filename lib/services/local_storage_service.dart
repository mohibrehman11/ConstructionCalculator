import 'dart:convert';
import 'package:flutter/services.dart';
import '../models/calculator_models.dart';
import '../models/unit_system.dart';

class AppPersistedState {
  const AppPersistedState({
    required this.unitSystem,
    required this.isDarkMode,
    required this.currencySymbol,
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
        currencySymbol: '\$',
        favorites: defaultFavorites,
        history: [],
      );

  final UnitSystem unitSystem;
  final bool isDarkMode;
  final String currencySymbol;
  final Set<String> favorites;
  final List<HistoryEntry> history;

  Map<String, dynamic> toJson() => {
        'unitSystem': unitSystem.name,
        'isDarkMode': isDarkMode,
        'currencySymbol': currencySymbol,
        'favorites': favorites.toList(),
        'history': history.take(100).map((e) => e.toJson()).toList(),
      };

  factory AppPersistedState.fromJson(Map<String, dynamic> json) {
    final unitName = json['unitSystem']?.toString();
    final unit = unitName == UnitSystem.imperial.name
        ? UnitSystem.imperial
        : UnitSystem.metric;
    final dark = json['isDarkMode'] == true;
    final currency = (json['currencySymbol']?.toString() ?? '\$').trim();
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
      currencySymbol: currency.isEmpty ? '\$' : currency,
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
}
