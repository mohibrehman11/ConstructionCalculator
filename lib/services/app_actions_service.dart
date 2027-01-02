import 'package:flutter/services.dart';

class AppActionsService {
  static const MethodChannel _channel = MethodChannel(
    'com.primebuild.constructioncalculator/actions',
  );

  static const String appVersion = '1.1.4';
  static const String packageId = 'com.primebuild.constructioncalculator';
  static const String playStoreUrl =
      'https://play.google.com/store/apps/details?id=$packageId';
  static const String developerName = 'Wishpool';
  static const String developerUrl =
      'https://play.google.com/store/apps/developer?id=$developerName';
  static const String supportEmail = 'support@primebuild.app';

  static Future<bool> shareApp() async {
    const shareText =
        'Check out PrimeBuild — Construction Calculator! 23 offline tools for concrete, bricks, steel rebar, roofing, stairs, and unit conversion.\n\n$playStoreUrl';
    try {
      final ok = await _channel.invokeMethod<bool>('shareText', {
        'subject': 'PrimeBuild — Construction Calculator',
        'text': shareText,
      });
      if (ok == true) return true;
    } catch (_) {
      // Fallback on platforms without native channel implementation
    }
    await Clipboard.setData(const ClipboardData(text: shareText));
    return false;
  }

  static Future<bool> shareReport({
    required String title,
    required String body,
  }) async {
    try {
      final ok = await _channel.invokeMethod<bool>('shareText', {
        'subject': title,
        'text': body,
      });
      if (ok == true) return true;
    } catch (_) {
      // Fallback below
    }
    await Clipboard.setData(ClipboardData(text: body));
    return false;
  }

  static Future<bool> openPlayStore() async {
    try {
      final ok = await _channel.invokeMethod<bool>('openStore');
      if (ok == true) return true;
    } catch (_) {
      // Fallback below
    }
    await Clipboard.setData(const ClipboardData(text: playStoreUrl));
    return false;
  }

  static Future<bool> openMoreApps() async {
    try {
      final ok = await _channel.invokeMethod<bool>('openMoreApps', {
        'developer': developerName,
        'url': developerUrl,
      });
      if (ok == true) return true;
    } catch (_) {
      // Fallback below
    }
    await Clipboard.setData(const ClipboardData(text: developerUrl));
    return false;
  }

  static Future<bool> sendFeedback({
    required String category,
    required String message,
  }) async {
    final subject = 'PrimeBuild Feedback: $category';
    final body = '$message\n\n---\nApp: PrimeBuild (v$appVersion)\nPackage: $packageId';
    try {
      final ok = await _channel.invokeMethod<bool>('sendEmail', {
        'to': supportEmail,
        'subject': subject,
        'body': body,
      });
      if (ok == true) return true;
    } catch (_) {
      // Fallback below
    }
    await Clipboard.setData(ClipboardData(text: '$subject\n\n$body'));
    return false;
  }
}
