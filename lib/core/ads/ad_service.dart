import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import '../audio/audio_service.dart';
import 'ad_ids.dart';

final adServiceProvider = Provider<AdService>((ref) {
  final service = AdService(ref.read(audioServiceProvider));
  ref.onDispose(service.dispose);
  return service;
});

class AdService {
  AdService(this._audio);

  final AudioService _audio;
  final rewardedReady = ValueNotifier(false);
  final privacyRequired = ValueNotifier(false);
  String? _lastAdReference;
  String? get lastAdReference => _lastAdReference;
  static const _request = AdRequest(nonPersonalizedAds: true);
  final _rewarded = _Slot<RewardedAd>();
  final _interstitial = _Slot<InterstitialAd>();
  final _sinceAd = Stopwatch();
  bool _disposed = false;
  bool _presenting = false;
  bool _allowed = false;

  Future<void> initialize() async {
    if (!AdIds.enabled || _disposed) return;
    try {
      final updated = Completer<bool>();
      ConsentInformation.instance.requestConsentInfoUpdate(
        ConsentRequestParameters(),
        () => updated.complete(true),
        (error) => updated.complete(false),
      );
      if (await updated.future && !_disposed) {
        await ConsentForm.loadAndShowConsentFormIfRequired((error) {
          if (error != null) debugPrint('AdMob consent: ${error.message}');
        });
      }
      // On a failed refresh UMP may still have valid consent from a prior run.
      await _applyConsent();
    } catch (error) {
      debugPrint('AdMob unavailable: $error');
    }
  }

  Future<void> showPrivacyOptions() async {
    if (_disposed || !privacyRequired.value || _presenting) return;
    _allowed = false;
    _clearAds();
    try {
      await ConsentForm.showPrivacyOptionsForm((error) {
        if (error != null) debugPrint('AdMob privacy: ${error.message}');
      });
      await _applyConsent();
    } catch (error) {
      debugPrint('AdMob privacy unavailable: $error');
    }
  }

  Future<void> _applyConsent() async {
    final info = ConsentInformation.instance;
    final status = await info.getPrivacyOptionsRequirementStatus();
    if (_disposed) return;
    privacyRequired.value = status == PrivacyOptionsRequirementStatus.required;
    if (!await info.canRequestAds() || _disposed) return;
    await MobileAds.instance.updateRequestConfiguration(
      RequestConfiguration(maxAdContentRating: MaxAdContentRating.g),
    );
    if (_disposed) return;
    await MobileAds.instance.initialize();
    if (_disposed) return;
    _allowed = true;
    preload();
  }

  void preload() {
    if (!_allowed || _disposed || _presenting) return;
    if (!_rewarded.ready) rewardedReady.value = false;
    _rewarded.load(
      (loaded, failed) => RewardedAd.load(
        adUnitId: AdIds.rewarded,
        request: _request,
        rewardedAdLoadCallback: RewardedAdLoadCallback(
          onAdLoaded: loaded,
          onAdFailedToLoad: failed,
        ),
      ),
      onReady: () => rewardedReady.value = true,
    );
    _interstitial.load(
      (loaded, failed) => InterstitialAd.load(
        adUnitId: AdIds.interstitial,
        request: _request,
        adLoadCallback: InterstitialAdLoadCallback(
          onAdLoaded: loaded,
          onAdFailedToLoad: failed,
        ),
      ),
    );
  }

  Future<bool> showRewarded() async {
    if (!_allowed || _presenting || _disposed) return false;
    final ad = _rewarded.take();
    rewardedReady.value = false;
    if (ad == null) {
      preload();
      return false;
    }
    var earned = false;
    final shown = await _present(ad, (finish) {
      ad.fullScreenContentCallback = FullScreenContentCallback(
        onAdDismissedFullScreenContent: (_) => finish(true),
        onAdFailedToShowFullScreenContent: (_, _) => finish(false),
      );
      return ad.show(onUserEarnedReward: (_, _) => earned = true);
    });
    return shown && earned;
  }

  Future<void> showInterstitial() async {
    if (!_allowed || _presenting || _disposed) return;
    if (_sinceAd.isRunning && _sinceAd.elapsed < const Duration(minutes: 2)) {
      return;
    }
    // Never wait for a network request during navigation.
    final ad = _interstitial.take();
    if (ad == null) {
      preload();
      return;
    }
    await _present(ad, (finish) {
      ad.fullScreenContentCallback = FullScreenContentCallback(
        onAdDismissedFullScreenContent: (_) => finish(true),
        onAdFailedToShowFullScreenContent: (_, _) => finish(false),
      );
      return ad.show();
    });
  }

  Future<bool> _present(
    Ad ad,
    Future<void> Function(void Function(bool) finish) show,
  ) async {
    _presenting = true;
    final done = Completer<bool>();
    try {
      await _audio.pauseMusic();
      if (_disposed) return false;
      await show((success) {
        if (!done.isCompleted) done.complete(success);
      });
      final shown = await done.future;
      if (shown) {
        // Keep only the last placement in memory for player-initiated reports.
        _lastAdReference = [
          ad is RewardedAd ? 'Rewarded' : 'Interstitial',
          DateTime.now().toUtc().toIso8601String(),
          ?ad.responseInfo?.responseId,
        ].join(' / ');
        _sinceAd
          ..reset()
          ..start();
      }
      return shown;
    } catch (error) {
      debugPrint('AdMob presentation failed: $error');
      return false;
    } finally {
      _presenting = false;
      unawaited(ad.dispose());
      if (!_disposed) {
        unawaited(_audio.resumeMusic());
        preload();
      }
    }
  }

  void _clearAds() {
    _rewarded.clear();
    _interstitial.clear();
    rewardedReady.value = false;
  }

  void dispose() {
    _disposed = true;
    _clearAds();
    rewardedReady.dispose();
    privacyRequired.dispose();
  }
}

// Each loaded ad is single-use. Drop late callbacks after consent changes.
class _Slot<T extends Ad> {
  T? _ad;
  int _generation = 0;
  bool _loading = false;
  final _age = Stopwatch();

  bool get ready => _ad != null && _age.elapsed.inMinutes < 55;

  Future<void> load(
    Future<void> Function(void Function(T), void Function(LoadAdError)) start, {
    VoidCallback? onReady,
  }) async {
    if (_loading || ready) return;
    clear();
    final generation = _generation;
    _loading = true;
    try {
      await start(
        (ad) {
          if (generation != _generation) {
            unawaited(ad.dispose());
            return;
          }
          _loading = false;
          _ad = ad;
          _age
            ..reset()
            ..start();
          onReady?.call();
        },
        (error) {
          if (generation == _generation) _loading = false;
          debugPrint('AdMob load failed: ${error.code}');
        },
      );
    } catch (error) {
      if (generation == _generation) _loading = false;
      debugPrint('AdMob load failed: $error');
    }
  }

  T? take() {
    if (!ready) return null;
    final ad = _ad;
    _ad = null;
    return ad;
  }

  void clear() {
    _generation++;
    _loading = false;
    unawaited(_ad?.dispose());
    _ad = null;
  }
}
