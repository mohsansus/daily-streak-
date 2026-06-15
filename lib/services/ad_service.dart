import 'package:google_mobile_ads/google_mobile_ads.dart';

class AdService {
  // TEST IDs — replace with real IDs before production release
  static const String _bannerAdUnitId =
      'ca-app-pub-3940256099942544/6300978111';
  static const String _interstitialAdUnitId =
      'ca-app-pub-3940256099942544/1033173712';

  static InterstitialAd? _interstitialAd;
  static int _habitAddCount = 0;

  // BANNER AD
  static BannerAd createBannerAd() {
    return BannerAd(
      adUnitId: _bannerAdUnitId,
      size: AdSize.banner,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdFailedToLoad: (ad, error) => ad.dispose(),
      ),
    )..load();
  }

  // INTERSTITIAL AD — show every 3rd habit creation
  static Future<void> loadInterstitial() async {
    await InterstitialAd.load(
      adUnitId: _interstitialAdUnitId,
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) => _interstitialAd = ad,
        onAdFailedToLoad: (error) => _interstitialAd = null,
      ),
    );
  }

  static void onHabitAdded() {
    _habitAddCount++;
    if (_habitAddCount % 3 == 0) {
      showInterstitial();
    }
  }

  static void showInterstitial() {
    if (_interstitialAd != null) {
      _interstitialAd!.show();
      _interstitialAd = null;
      loadInterstitial(); // preload next
    }
  }
}
