import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_sort/core/audio/audio_service.dart';
import 'package:liquid_sort/core/l10n/locale_controller.dart';
import 'package:liquid_sort/features/game/data/campaign_levels.dart';
import 'package:liquid_sort/features/game/presentation/game_screen.dart';
import 'package:liquid_sort/features/game/presentation/premium/premium_tube_board.dart';
import 'package:liquid_sort/features/game/presentation/premium/premium_visuals.dart';
import 'package:liquid_sort/features/progress/data/progress_repository.dart';
import 'package:liquid_sort/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Every tube must be fully visible between the header and the buttons, on
/// small phones, in long languages and with enlarged text.
void main() {
  final crowded = CampaignLevels.all.reduce(
    (a, b) => b.tubes.length > a.tubes.length ? b : a,
  );

  Future<void> open(
    WidgetTester tester, {
    required int level,
    required Size size,
    String language = 'tr',
    double textScale = 1,
    bool colourPatterns = false,
  }) async {
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = size;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({
      'difficulty': 'normal',
      'colorAccessibilityEnabled': colourPatterns,
      'coins': 12345,
      'bestMoves.$level': 48,
    });
    final preferences = await SharedPreferences.getInstance();
    await tester.runAsync(PremiumVisuals.load);
    await tester.pumpWidget(
      ProviderScope(
        key: UniqueKey(),
        overrides: [
          sharedPreferencesProvider.overrideWithValue(preferences),
          progressRepositoryProvider.overrideWithValue(
            _SeenIntros(preferences),
          ),
          audioServiceProvider.overrideWithValue(const _SilentAudio()),
        ],
        child: MaterialApp(
          theme: ThemeData.dark(),
          locale: Locale(language),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(
              context,
            ).copyWith(textScaler: TextScaler.linear(textScale)),
            child: child!,
          ),
          home: GameScreen(level: level),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
  }

  void expectTubesVisible(WidgetTester tester, String reason) {
    expect(tester.takeException(), isNull, reason: reason);
    final top = tester
        .getRect(find.byKey(const ValueKey('moves-counter')))
        .bottom;
    final bottom = tester
        .getRect(find.byKey(const ValueKey('undo-button')))
        .top;
    final tubes = find.byWidgetPredicate(
      (widget) => switch (widget.key) {
        ValueKey(value: final String key) =>
          widget is GestureDetector && key.startsWith('tube-'),
        _ => false,
      },
    );
    expect(tubes, findsWidgets);
    for (final element in tubes.evaluate()) {
      final rect = tester.getRect(find.byWidget(element.widget));
      expect(rect.top, greaterThan(top), reason: reason);
      expect(rect.bottom, lessThanOrEqualTo(bottom), reason: reason);
    }
  }

  for (final size in const [Size(360, 640), Size(360, 804), Size(412, 915)]) {
    testWidgets('tubes fit at $size', (tester) async {
      for (final level in {1, 14, 50, crowded.number, 200}) {
        await open(tester, level: level, size: size);
        expect(find.byType(PremiumTubeBoard), findsOneWidget);
        expectTubesVisible(tester, 'level $level at $size');
      }
      await tester.pumpWidget(const SizedBox());
    });
  }

  testWidgets('classic tubes with colour patterns fit too', (tester) async {
    for (final level in {1, 50, crowded.number}) {
      await open(
        tester,
        level: level,
        size: const Size(360, 640),
        colourPatterns: true,
      );
      expect(find.byType(PremiumTubeBoard), findsNothing);
      expectTubesVisible(tester, 'classic level $level');
    }
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('header and buttons survive long languages and big text', (
    tester,
  ) async {
    for (final language in const ['de', 'ru', 'ar', 'th', 'pt']) {
      await open(
        tester,
        level: crowded.number,
        size: const Size(360, 780),
        language: language,
        textScale: 1.3,
      );
      expectTubesVisible(tester, language);
    }
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the extra tube still fits and buttons stay easy to hit', (
    tester,
  ) async {
    await open(tester, level: crowded.number, size: const Size(360, 640));
    await tester.tap(find.byIcon(Icons.add_circle_outline_rounded));
    await tester.pump(const Duration(milliseconds: 600));
    expectTubesVisible(tester, 'extra tube');
    final button = tester.getSize(find.byKey(const ValueKey('undo-button')));
    expect(button.height, greaterThanOrEqualTo(48));
    expect(button.width, greaterThanOrEqualTo(48));
    await tester.pumpWidget(const SizedBox());
  });
}

class _SeenIntros extends SharedPreferencesProgressRepository {
  _SeenIntros(super.preferences);
  @override
  bool hasSeenMechanicIntro(String mechanicKey) => true;
}

class _SilentAudio implements AudioService {
  const _SilentAudio();
  @override
  Future<void> play(GameSound sound, {double volume = 1}) async {}
  @override
  Future<void> unlock() async {}
  @override
  Future<void> startMusic() async {}
  @override
  Future<void> pauseMusic() async {}
  @override
  Future<void> resumeMusic() async {}
  @override
  Future<void> stopMusic() async {}
  @override
  Future<void> setMusicEnabled(bool enabled) async {}
  @override
  Future<void> setUrgency(bool urgent) async {}
  @override
  Future<void> stopEffects() async {}
  @override
  Future<void> dispose() async {}
}
