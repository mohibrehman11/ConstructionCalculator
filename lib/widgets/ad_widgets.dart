import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import '../services/ad_service.dart';
import '../theme/app_theme.dart';

/// Standard anchored adaptive banner ad placed at the bottom of a screen.
/// Collapses cleanly to zero height when offline or unavailable.
class AdaptiveBannerAdWidget extends StatefulWidget {
  const AdaptiveBannerAdWidget({super.key});

  @override
  State<AdaptiveBannerAdWidget> createState() => _AdaptiveBannerAdWidgetState();
}

class _AdaptiveBannerAdWidgetState extends State<AdaptiveBannerAdWidget> {
  BannerAd? _bannerAd;
  AdSize? _adSize;
  bool _isLoaded = false;
  int? _loadedWidth;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _loadAdIfNeeded();
  }

  Future<void> _loadAdIfNeeded() async {
    if (!AdService.isSupported) return;
    final width = MediaQuery.sizeOf(context).width.truncate();
    if (width <= 0 || _loadedWidth == width) return;
    _loadedWidth = width;

    final size = await AdSize.getLargeAnchoredAdaptiveBannerAdSize(width);
    if (!mounted || size == null) return;

    _bannerAd?.dispose();
    _isLoaded = false;
    _adSize = size;

    final banner = BannerAd(
      adUnitId: AdService.bannerAdUnitId,
      size: size,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: (ad) {
          if (!mounted) {
            ad.dispose();
            return;
          }
          setState(() {
            _bannerAd = ad as BannerAd;
            _isLoaded = true;
          });
        },
        onAdFailedToLoad: (ad, _) {
          ad.dispose();
          if (mounted) {
            setState(() {
              _bannerAd = null;
              _isLoaded = false;
            });
          }
        },
      ),
    );
    banner.load();
  }

  @override
  void dispose() {
    _bannerAd?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_isLoaded || _bannerAd == null || _adSize == null) {
      return const SizedBox.shrink();
    }
    final cs = Theme.of(context).colorScheme;
    return Container(
      decoration: BoxDecoration(
        color: cs.surface,
        border: Border(top: BorderSide(color: cs.outlineVariant, width: 0.7)),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          width: double.infinity,
          height: _adSize!.height.toDouble(),
          child: Center(
            child: SizedBox(
              width: _adSize!.width.toDouble(),
              height: _adSize!.height.toDouble(),
              child: AdWidget(ad: _bannerAd!),
            ),
          ),
        ),
      ),
    );
  }
}

/// Policy-compliant Native Template Ad card for the Home Dashboard.
/// Uses AdMob's official small native template styled to match Light/Dark mode.
/// Collapses cleanly to zero height when offline or unavailable.
class HomeNativeAdWidget extends StatefulWidget {
  const HomeNativeAdWidget({super.key});

  @override
  State<HomeNativeAdWidget> createState() => _HomeNativeAdWidgetState();
}

class _HomeNativeAdWidgetState extends State<HomeNativeAdWidget> {
  NativeAd? _nativeAd;
  bool _isLoaded = false;
  Brightness? _loadedBrightness;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final brightness = Theme.of(context).brightness;
    if (_loadedBrightness != brightness) {
      _loadedBrightness = brightness;
      _loadNativeAd(brightness == Brightness.dark);
    }
  }

  void _loadNativeAd(bool isDark) {
    if (!AdService.isSupported) return;

    _nativeAd?.dispose();
    _nativeAd = null;
    if (_isLoaded && mounted) {
      setState(() => _isLoaded = false);
    }

    final bgColor = isDark ? const Color(0xFF172731) : Colors.white;
    final primaryText = isDark ? const Color(0xFFF3F6F8) : const Color(0xFF11222C);
    final secondaryText = isDark ? const Color(0xFFA7BBC6) : const Color(0xFF5A6B76);

    final ad = NativeAd(
      adUnitId: AdService.nativeAdUnitId,
      request: const AdRequest(),
      listener: NativeAdListener(
        onAdLoaded: (loadedAd) {
          if (!mounted) {
            loadedAd.dispose();
            return;
          }
          setState(() {
            _nativeAd = loadedAd as NativeAd;
            _isLoaded = true;
          });
        },
        onAdFailedToLoad: (failedAd, _) {
          failedAd.dispose();
          if (mounted) {
            setState(() {
              _nativeAd = null;
              _isLoaded = false;
            });
          }
        },
      ),
      nativeTemplateStyle: NativeTemplateStyle(
        templateType: TemplateType.small,
        mainBackgroundColor: bgColor,
        cornerRadius: 12.0,
        callToActionTextStyle: NativeTemplateTextStyle(
          textColor: Colors.white,
          backgroundColor: AppTheme.copperPrimary,
          style: NativeTemplateFontStyle.bold,
          size: 13.0,
        ),
        primaryTextStyle: NativeTemplateTextStyle(
          textColor: primaryText,
          backgroundColor: bgColor,
          style: NativeTemplateFontStyle.bold,
          size: 14.0,
        ),
        secondaryTextStyle: NativeTemplateTextStyle(
          textColor: secondaryText,
          backgroundColor: bgColor,
          style: NativeTemplateFontStyle.normal,
          size: 12.0,
        ),
        tertiaryTextStyle: NativeTemplateTextStyle(
          textColor: secondaryText,
          backgroundColor: bgColor,
          style: NativeTemplateFontStyle.normal,
          size: 11.0,
        ),
      ),
    );
    ad.load();
  }

  @override
  void dispose() {
    _nativeAd?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_isLoaded || _nativeAd == null) {
      return const SizedBox.shrink();
    }
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: 96,
            maxHeight: 126,
          ),
          child: SizedBox(
            width: double.infinity,
            height: 112,
            child: AdWidget(ad: _nativeAd!),
          ),
        ),
      ),
    );
  }
}
