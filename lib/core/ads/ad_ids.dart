import 'package:flutter/foundation.dart';

abstract final class AdIds {
  static bool get enabled =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.iOS;

  static const testMode =
      !kReleaseMode || bool.fromEnvironment('ADMOB_TEST_ADS');
  static const rewarded = testMode
      ? 'ca-app-pub-3940256099942544/1712485313'
      : 'ca-app-pub-4359580057098135/7546948252';
  static const interstitial = testMode
      ? 'ca-app-pub-3940256099942544/4411468910'
      : 'ca-app-pub-4359580057098135/4920784912';
}
