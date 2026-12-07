import 'dart:io' show Platform;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

/// بانر تكيّفي ثابت أسفل الشاشة.
/// في وضع التطوير (debug) يستخدم معرّفات الاختبار تلقائياً،
/// وفي نسخة الإصدار (release) يستخدم معرّفاتك الحقيقية.
class AdBanner extends StatefulWidget {
  const AdBanner({super.key});

  @override
  State<AdBanner> createState() => _AdBannerState();
}

class _AdBannerState extends State<AdBanner> {
  // true = إعلانات اختبار (للتجربة). غيّرها إلى false قبل النشر على Google Play
  static const _useTestAds = true;

  // ضع معرّفاتك الحقيقية من AdMob هنا قبل النشر
  static const _androidRealId = 'ca-app-pub-XXXXXXXXXXXXXXXX/XXXXXXXXXX';
  static const _iosRealId = 'ca-app-pub-XXXXXXXXXXXXXXXX/XXXXXXXXXX';

  // معرّفات الاختبار الرسمية من Google
  static const _androidTestId = 'ca-app-pub-3940256099942544/6300978111';
  static const _iosTestId = 'ca-app-pub-3940256099942544/2934735716';

  BannerAd? _ad;
  bool _loaded = false;
  bool _requested = false;

  String get _unitId {
    final isAndroid = Platform.isAndroid;
    if (kReleaseMode && !_useTestAds) return isAndroid ? _androidRealId : _iosRealId;
    return isAndroid ? _androidTestId : _iosTestId;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_requested) return;
    _requested = true;
    _load();
  }

  Future<void> _load() async {
    final width = MediaQuery.of(context).size.width.truncate();
    final size =
        await AdSize.getCurrentOrientationAnchoredAdaptiveBannerAdSize(width);
    if (size == null || !mounted) return;

    final ad = BannerAd(
      adUnitId: _unitId,
      size: size,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: (ad) {
          if (!mounted) {
            ad.dispose();
            return;
          }
          setState(() {
            _ad = ad as BannerAd;
            _loaded = true;
          });
        },
        onAdFailedToLoad: (ad, error) {
          ad.dispose();
          debugPrint('Banner failed: ${error.code} ${error.message}');
        },
      ),
    );
    await ad.load();
  }

  @override
  void dispose() {
    _ad?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ad = _ad;
    // بدون إنترنت أو قبل التحميل: لا نترك فراغاً
    if (!_loaded || ad == null) return const SizedBox.shrink();
    return SafeArea(
      top: false,
      child: SizedBox(
        width: ad.size.width.toDouble(),
        height: ad.size.height.toDouble(),
        child: AdWidget(ad: ad),
      ),
    );
  }
}
