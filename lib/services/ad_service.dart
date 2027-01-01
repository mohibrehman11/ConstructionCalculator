import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

/// Centralized Google AdMob manager for PrimeBuild.
///
/// - Automatically uses official Google test ad unit IDs in debug/profile builds
///   and production PrimeBuild ad unit IDs strictly in release builds (`kReleaseMode`).
/// - Fails gracefully when offline so all calculators stay 100% usable without internet.
/// - Enforces standard policy-safe pacing for App Open and Interstitial ads.
class AdService {
  AdService._();

  static final AdService instance = AdService._();

  // Production AdMob Ad Unit IDs (PrimeBuild)
  static const String _prodBannerId = 'ca-app-pub-2680165054071022/8069971671';
  static const String _prodInterstitialId = 'ca-app-pub-2680165054071022/8062854939';
  static const String _prodNativeId = 'ca-app-pub-2680165054071022/3802735245';
  static const String _prodAppOpenId = 'ca-app-pub-2680165054071022/7184887533';

  // Official Google AdMob Test Ad Unit IDs
  static const String _testAndroidBannerId = 'ca-app-pub-3940256099942544/9214589741';
  static const String _testAndroidInterstitialId = 'ca-app-pub-3940256099942544/1033173712';
  static const String _testAndroidNativeId = 'ca-app-pub-3940256099942544/2247696110';
  static const String _testAndroidAppOpenId = 'ca-app-pub-3940256099942544/9257395921';

  static const String _testIosBannerId = 'ca-app-pub-3940256099942544/2435281174';
  static const String _testIosInterstitialId = 'ca-app-pub-3940256099942544/4411468910';
  static const String _testIosNativeId = 'ca-app-pub-3940256099942544/3986624511';
  static const String _testIosAppOpenId = 'ca-app-pub-3940256099942544/5575463023';

  static bool get isSupported =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  static bool get _isIos => defaultTargetPlatform == TargetPlatform.iOS;

  static String get bannerAdUnitId {
    if (kReleaseMode) return _prodBannerId;
    return _isIos ? _testIosBannerId : _testAndroidBannerId;
  }

  static String get interstitialAdUnitId {
    if (kReleaseMode) return _prodInterstitialId;
    return _isIos ? _testIosInterstitialId : _testAndroidInterstitialId;
  }

  static String get nativeAdUnitId {
    if (kReleaseMode) return _prodNativeId;
    return _isIos ? _testIosNativeId : _testAndroidNativeId;
  }

  static String get appOpenAdUnitId {
    if (kReleaseMode) return _prodAppOpenId;
    return _isIos ? _testIosAppOpenId : _testAndroidAppOpenId;
  }

  // AdMob App Open ads expire 4 hours after loading.
  static const Duration _appOpenMaxCacheAge = Duration(hours: 4);
  static const Duration _appOpenCooldown = Duration(seconds: 60);
  static const Duration _interstitialCooldown = Duration(seconds: 90);
  static const int _interstitialEveryNTransitions = 3;

  bool _initialized = false;
  bool _isShowingFullscreenAd = false;

  // App Open Ad state
  AppOpenAd? _appOpenAd;
  DateTime? _appOpenLoadTime;
  DateTime? _lastFullscreenShownAt;
  bool _isLoadingAppOpen = false;

  // Interstitial Ad state
  InterstitialAd? _interstitialAd;
  bool _isLoadingInterstitial = false;
  int _transitionCounter = 0;

  /// Non-blocking initialization so offline launches are never delayed.
  Future<void> initialize() async {
    if (!isSupported || _initialized) return;
    _initialized = true;
    try {
      await MobileAds.instance.initialize();
      loadAppOpenAd();
      loadInterstitialAd();
    } catch (_) {
      // Remain fully functional offline or if Google Play Services is unavailable.
    }
  }

  // ---------------------------------------------------------------------------
  // App Open Ad (shown on foreground resume)
  // ---------------------------------------------------------------------------

  bool get _isAppOpenAdAvailable {
    if (_appOpenAd == null || _appOpenLoadTime == null) return false;
    final age = DateTime.now().difference(_appOpenLoadTime!);
    if (age >= _appOpenMaxCacheAge) {
      _appOpenAd?.dispose();
      _appOpenAd = null;
      _appOpenLoadTime = null;
      return false;
    }
    return true;
  }

  void loadAppOpenAd() {
    if (!isSupported || !_initialized || _isLoadingAppOpen || _isAppOpenAdAvailable) {
      return;
    }
    _isLoadingAppOpen = true;
    AppOpenAd.load(
      adUnitId: appOpenAdUnitId,
      request: const AdRequest(),
      adLoadCallback: AppOpenAdLoadCallback(
        onAdLoaded: (ad) {
          _isLoadingAppOpen = false;
          _appOpenAd = ad;
          _appOpenLoadTime = DateTime.now();
        },
        onAdFailedToLoad: (_) {
          _isLoadingAppOpen = false;
          _appOpenAd = null;
          _appOpenLoadTime = null;
        },
      ),
    );
  }

  /// Displays a cached App Open Ad when returning to the foreground.
  void showAppOpenAdIfAvailable() {
    if (!isSupported || !_initialized || _isShowingFullscreenAd) return;

    if (!_isAppOpenAdAvailable) {
      loadAppOpenAd();
      return;
    }

    if (_lastFullscreenShownAt != null &&
        DateTime.now().difference(_lastFullscreenShownAt!) < _appOpenCooldown) {
      return;
    }

    final ad = _appOpenAd;
    if (ad == null) return;

    ad.fullScreenContentCallback = FullScreenContentCallback<AppOpenAd>(
      onAdShowedFullScreenContent: (_) {
        _isShowingFullscreenAd = true;
        _lastFullscreenShownAt = DateTime.now();
      },
      onAdDismissedFullScreenContent: (ad) {
        _isShowingFullscreenAd = false;
        ad.dispose();
        _appOpenAd = null;
        _appOpenLoadTime = null;
        loadAppOpenAd();
      },
      onAdFailedToShowFullScreenContent: (ad, _) {
        _isShowingFullscreenAd = false;
        ad.dispose();
        _appOpenAd = null;
        _appOpenLoadTime = null;
        loadAppOpenAd();
      },
    );

    _appOpenAd = null;
    _appOpenLoadTime = null;
    ad.show();
  }

  // ---------------------------------------------------------------------------
  // Interstitial Ad (shown at natural calculator navigation transitions)
  // ---------------------------------------------------------------------------

  void loadInterstitialAd() {
    if (!isSupported || !_initialized || _isLoadingInterstitial || _interstitialAd != null) {
      return;
    }
    _isLoadingInterstitial = true;
    InterstitialAd.load(
      adUnitId: interstitialAdUnitId,
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) {
          _isLoadingInterstitial = false;
          _interstitialAd = ad;
        },
        onAdFailedToLoad: (_) {
          _isLoadingInterstitial = false;
          _interstitialAd = null;
        },
      ),
    );
  }

  /// Shows an interstitial on every Nth transition (with cooldown), then runs [onComplete].
  /// Always invokes [onComplete] immediately if no ad is ready or when offline.
  void maybeShowInterstitial(VoidCallback onComplete) {
    _transitionCounter++;

    final withinCooldown = _lastFullscreenShownAt != null &&
        DateTime.now().difference(_lastFullscreenShownAt!) < _interstitialCooldown;
    final shouldShow = _transitionCounter % _interstitialEveryNTransitions == 0 && !withinCooldown;

    if (!isSupported || !_initialized || _isShowingFullscreenAd || !shouldShow) {
      if (_interstitialAd == null) loadInterstitialAd();
      onComplete();
      return;
    }

    final ad = _interstitialAd;
    if (ad == null) {
      loadInterstitialAd();
      onComplete();
      return;
    }

    bool completed = false;
    void finish() {
      if (completed) return;
      completed = true;
      onComplete();
    }

    ad.fullScreenContentCallback = FullScreenContentCallback<InterstitialAd>(
      onAdShowedFullScreenContent: (_) {
        _isShowingFullscreenAd = true;
        _lastFullscreenShownAt = DateTime.now();
      },
      onAdDismissedFullScreenContent: (ad) {
        _isShowingFullscreenAd = false;
        ad.dispose();
        loadInterstitialAd();
        finish();
      },
      onAdFailedToShowFullScreenContent: (ad, _) {
        _isShowingFullscreenAd = false;
        ad.dispose();
        loadInterstitialAd();
        finish();
      },
    );

    _interstitialAd = null;
    ad.show();
  }
}
