import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_sort/core/audio/audio_service.dart';
import 'package:liquid_sort/core/l10n/locale_controller.dart';
import 'package:liquid_sort/features/progress/data/progress_repository.dart';
import 'package:liquid_sort/features/home/presentation/home_screen.dart';
import 'package:liquid_sort/features/home/presentation/splash_screen.dart';
import 'package:liquid_sort/features/settings/presentation/settings_screen.dart';
import 'package:liquid_sort/features/level_selection/presentation/level_selection_screen.dart';
import 'package:liquid_sort/app/theme/app_theme.dart';
import 'package:liquid_sort/core/l10n/app_locale.dart';
import 'package:liquid_sort/l10n/app_localizations.dart';
import 'package:liquid_sort/main.dart' show loadPreferences;
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('failed storage opens a playable temporary session', (
    tester,
  ) async {
    final prefs = await loadPreferences(
      open: () async => throw PlatformException(code: 'store-unavailable'),
    );
    expect(prefs, isNull);
    final progress = SharedPreferencesProgressRepository(prefs);
    await progress.setReducedAnimations(true);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          progressRepositoryProvider.overrideWithValue(progress),
          audioServiceProvider.overrideWithValue(_FakeAudio()),
        ],
        child: const MaterialApp(
          locale: Locale('tr'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: SplashScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle(const Duration(milliseconds: 700));
    expect(find.textContaining('kaydedilmeyecek'), findsOneWidget);
    await tester.tap(find.byType(TextButton).last);
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsNothing);
    expect(find.byKey(const ValueKey('campaign-button')), findsOneWidget);
    await progress.saveLevelCompleted(1, 3);
    expect(progress.highestUnlockedLevel, 2);
    expect(progress.completedLevels, {1});
  });

  testWidgets('a late read never replaces or overwrites existing saves', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({'highestLevel': 97, 'coins': 73});
    final original = await SharedPreferences.getInstance();
    final pending = Completer<SharedPreferences>();
    final loading = loadPreferences(open: () => pending.future);
    await tester.pump(const Duration(seconds: 4));
    final temporary = SharedPreferencesProgressRepository(await loading);
    pending.complete(original);
    await tester.pump();
    await temporary.grantCoins(5);
    await temporary.saveLevelCompleted(1, 3);
    expect(temporary.coins, 5);
    expect(original.getInt('coins'), 73);
    expect(original.getInt('highestLevel'), 97);
    expect(original.containsKey('completedLevels'), isFalse);
    expect(await loadPreferences(), same(original));
  });

  test('malformed preference values do not block valid progress', () async {
    SharedPreferences.setMockInitialValues({
      'reducedAnimations': 'invalid',
      'highestLevel': 9,
      'completedLevels': ['1', 'oops', '-2', '4'],
    });
    final repo = SharedPreferencesProgressRepository(await loadPreferences());
    expect(repo.reducedAnimations, isFalse);
    expect(repo.highestUnlockedLevel, 9);
    expect(repo.completedLevels, {1, 4});
  });

  Future<SharedPreferences> open(
    WidgetTester tester, {
    required Locale locale,
    Widget child = const HomeScreen(),
    int level = 1,
  }) async {
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = const Size(320, 568);
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({
      'highestLevel': level,
      'reducedAnimations': true,
    });
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(
      ProviderScope(
        key: UniqueKey(),
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          progressRepositoryProvider.overrideWithValue(
            SharedPreferencesProgressRepository(prefs),
          ),
          audioServiceProvider.overrideWithValue(_FakeAudio()),
        ],
        child: MaterialApp(
          theme: AppTheme.dark,
          locale: locale,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: child,
        ),
      ),
    );
    await tester.pump();
    return prefs;
  }

  testWidgets(
    'iOS has a report action even without a loaded ad',
    (tester) async {
      await open(
        tester,
        locale: const Locale('en'),
        child: const SettingsScreen(),
      );
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text('Report an ad'),
        230,
        scrollable: find
            .descendant(
              of: find.byKey(const ValueKey('general-settings')),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      await tester.pumpAndSettle();
      Uri? draft;
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        const MethodChannel('plugins.flutter.io/url_launcher'),
        (call) async {
          draft = Uri.parse(call.arguments['url'] as String);
          return false;
        },
      );
      await tester.ensureVisible(find.text('Report an ad'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Report an ad'));
      await tester.pump();
      await tester.pumpAndSettle();
      expect(draft?.scheme, 'mailto');
      expect(draft?.path, 'support@taslaktech.com');
      expect(
        find.byWidgetPredicate(
          (w) => w is SelectableText && w.data == 'support@taslaktech.com',
        ),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    },
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
  );

  testWidgets('reduced motion shows the logo then opens the menu', (
    tester,
  ) async {
    await open(tester, locale: const Locale('tr'), child: const SplashScreen());
    expect(
      find.image(const AssetImage('assets/video/intro-end.webp')),
      findsOneWidget,
    );
    await tester.pump(const Duration(milliseconds: 650));
    await tester.pumpAndSettle();
    expect(find.byType(SplashScreen), findsNothing);
    expect(find.byType(HomeScreen), findsOneWidget);
  });

  testWidgets('tapping the splash skips it without a second navigation', (
    tester,
  ) async {
    await open(tester, locale: const Locale('tr'), child: const SplashScreen());
    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();
    expect(find.byType(HomeScreen), findsOneWidget);
    await tester.pump(const Duration(seconds: 6));
    expect(tester.takeException(), isNull);
    expect(Navigator.canPop(tester.element(find.byType(HomeScreen))), isFalse);
  });

  testWidgets('home and studio fit all launch locales on a small phone', (
    tester,
  ) async {
    for (final locale in AppLocale.supported) {
      await open(tester, locale: locale);
      expect(find.byKey(const ValueKey('campaign-button')), findsOneWidget);
      await tester.tap(find.byIcon(Icons.info_outline_rounded));
      await tester.pumpAndSettle();
      expect(find.text('Hexa Bloom'), findsOneWidget);
      expect(tester.takeException(), isNull, reason: locale.toString());
    }
  });
  testWidgets('theme choice persists and immediately updates the menu', (
    tester,
  ) async {
    final prefs = await open(tester, locale: const Locale('tr'));
    await tester.tap(find.text('Koleksiyon'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('sky-ocean')));
    await tester.pumpAndSettle();
    expect(prefs.getString('sky'), 'ocean');
  });
  testWidgets('map opens on the last unlocked page', (tester) async {
    await open(
      tester,
      locale: const Locale('tr'),
      child: const LevelSelectionScreen(),
      level: 181,
    );
    expect(find.byKey(const ValueKey('level-181')), findsOneWidget);
    expect(find.byKey(const ValueKey('level-1')), findsNothing);
  });
}

class _FakeAudio implements AudioService {
  bool musicEnabled = true;

  @override
  Future<void> dispose() async {}
  @override
  Future<void> unlock() async {}
  @override
  Future<void> play(GameSound sound, {double volume = 1}) async {}
  @override
  Future<void> setMusicEnabled(bool enabled) async => musicEnabled = enabled;
  @override
  Future<void> setUrgency(bool urgent) async {}
  @override
  Future<void> startMusic() async => musicEnabled = true;
  @override
  Future<void> pauseMusic() async {}
  @override
  Future<void> resumeMusic() async {}
  @override
  Future<void> stopEffects() async {}
  @override
  Future<void> stopMusic() async => musicEnabled = false;
}
