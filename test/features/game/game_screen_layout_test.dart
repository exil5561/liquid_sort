import 'package:flutter/material.dart';
import 'package:liquid_sort/features/game/presentation/widgets/guide.dart';
import 'package:liquid_sort/features/game/application/game_controller.dart';
import 'package:liquid_sort/features/game/application/tempo_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_sort/core/ads/ad_service.dart';
import 'package:liquid_sort/core/audio/audio_service.dart';
import 'package:liquid_sort/core/l10n/locale_controller.dart';
import 'package:liquid_sort/features/game/data/campaign_levels.dart';
import 'package:liquid_sort/features/game/domain/game_economy.dart';
import 'package:liquid_sort/features/game/domain/game_status.dart';
import 'package:liquid_sort/features/game/presentation/game_screen.dart';
import 'package:liquid_sort/features/game/presentation/widgets/game_controls.dart';
import 'package:liquid_sort/features/game/presentation/premium/premium_tube_board.dart';
import 'package:liquid_sort/features/game/presentation/premium/premium_visuals.dart';
import 'package:liquid_sort/features/progress/data/progress_repository.dart';
import 'package:liquid_sort/l10n/l10n_extensions.dart';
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
    AdService? ads,
    String difficulty = 'normal',
    int coins = 12345,
  }) async {
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = size;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({
      'difficulty': difficulty,
      'colorAccessibilityEnabled': colourPatterns,
      'coins': coins,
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
          if (ads != null) adServiceProvider.overrideWithValue(ads),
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

  for (final doubleCoins in [false, true]) {
    testWidgets('easy L5 win, rewarded choice $doubleCoins', (tester) async {
      final ads = _TestAds();
      addTearDown(ads.dispose);
      await open(
        tester,
        level: 5,
        size: const Size(320, 568),
        ads: ads,
        difficulty: 'easy',
        textScale: 1.2,
      );
      final container = ProviderScope.containerOf(
        tester.element(find.byType(GameScreen)),
      );
      final rewards =
          container.read(progressRepositoryProvider)
              as RewardProgressRepository;
      final before = rewards.coins;
      for (final move in '34 35 34 25 12 15 12 13 34'.split(' ')) {
        for (final digit in move.split('')) {
          await tester.tap(find.byKey(ValueKey('tube-t$digit')));
          await tester.pump();
        }
        await tester.pump(const Duration(milliseconds: 1300));
        await tester.pump();
      }
      await tester.pump(const Duration(seconds: 2));
      await tester.pump(const Duration(seconds: 1));
      final earned = rewards.coins - before;
      expect(earned, greaterThan(0));
      final bonus = find.byKey(const ValueKey('double-reward-button'));
      expect(bonus, findsOneWidget);
      if (doubleCoins) {
        await tester.ensureVisible(bonus);
        await tester.pump();
        await tester.tap(bonus);
        await tester.pump();
        expect(rewards.coins, before + earned);
        ads.earned = true;
        await tester.ensureVisible(bonus);
        await tester.pump();
        await tester.tap(bonus);
        await tester.pump();
        expect(rewards.coins, before + 2 * earned);
        expect(bonus, findsNothing);
      }
      final next = find.byKey(const ValueKey('next-level-button'));
      await tester.ensureVisible(next);
      await tester.pump();
      await tester.tap(next);
      await tester.pump();
      expect(ads.interstitials, doubleCoins ? 0 : 1);
      expect(container.read(gameControllerProvider).currentLevel, 6);
      await tester.pumpWidget(const SizedBox());
    });
  }

  testWidgets('a rewarded hint requires consent and pauses the timer', (
    tester,
  ) async {
    final ads = _TestAds()..earned = true;
    addTearDown(ads.dispose);
    await open(
      tester,
      level: 2,
      size: const Size(360, 720),
      ads: ads,
      coins: 0,
    );
    final container = ProviderScope.containerOf(
      tester.element(find.byType(GameScreen)),
    );
    final rewards =
        container.read(progressRepositoryProvider) as RewardProgressRepository;
    final before = rewards.freeHintTokens;
    await tester.tap(find.byKey(const ValueKey('hint-button')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(container.read(tempoControllerProvider).running, isFalse);
    expect(rewards.freeHintTokens, before);
    await tester.tap(find.text('Reklam izle'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(rewards.freeHintTokens, before + 1);
    expect(rewards.coins, 0);
    expect(container.read(tempoControllerProvider).running, isTrue);
    await tester.pumpWidget(const SizedBox());
  });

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

  testWidgets('level 7 dead end pauses the clock and offers undo or retry', (
    tester,
  ) async {
    await open(tester, level: 7, size: const Size(360, 804));
    final container = ProviderScope.containerOf(
      tester.element(find.byType(GameScreen)),
    );
    final controller = container.read(gameControllerProvider.notifier);
    final progress = container.read(progressRepositoryProvider);
    final rewards = progress as RewardProgressRepository;
    final before = rewards.coins;
    await tester.tap(find.byIcon(Icons.add_circle_outline_rounded));
    await tester.pump();
    Future<void> pour(String move) async {
      for (final digit in move.split('')) {
        await tester.tap(find.byKey(ValueKey('tube-t$digit')));
        await tester.pump();
      }
      await tester.pump(const Duration(milliseconds: 1300));
      await tester.pump();
    }

    // Reproduce the phone board: two red, two blue, all yellow sealed.
    for (final move in '15 26 25 36 32 13 15 43 41 46 34'.split(' ')) {
      await pour(move);
    }
    expect(container.read(gameControllerProvider).moveCount, 11);
    expect(controller.failureReason, GameFailureReason.noMoves);
    expect(find.text('Hamle kalmadı'), findsOneWidget);
    expect(container.read(tempoControllerProvider).running, isFalse);
    expect(rewards.coins, before);
    await tester.tap(find.widgetWithText(OutlinedButton, 'Geri al'));
    await tester.pump();
    expect(container.read(gameControllerProvider).moveCount, 10);
    expect(controller.failureReason, isNull);
    expect(container.read(tempoControllerProvider).running, isTrue);
    expect(rewards.coins, before - GameEconomy.undoCoinCost);
    expect(progress.failureCountFor(7), 0);
    await pour('34');
    await tester.tap(find.text('Yeniden dene'));
    await tester.pump();
    final restarted = container.read(gameControllerProvider);
    expect(restarted.status, GameStatus.playing);
    expect(restarted.moveCount, 0);
    expect(restarted.extraTubeUsed, isFalse);
    expect(progress.failureCountFor(7), 1);
    expect(
      rewards.coins,
      before - GameEconomy.undoCoinCost - GameEconomy.failurePenaltyCoins,
    );
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('an impossible hint is refunded and explains the dead end', (
    tester,
  ) async {
    await open(tester, level: 7, size: const Size(320, 568));
    final container = ProviderScope.containerOf(
      tester.element(find.byType(GameScreen)),
    );
    final controller = container.read(gameControllerProvider.notifier);
    final rewards =
        container.read(progressRepositoryProvider) as RewardProgressRepository;
    final before = rewards.coins;
    for (final move in '15 26 25 36 32 13 15 43 41 46'.split(' ')) {
      controller.tapTube('t${move[0]}');
      controller.commitPour(controller.tapTube('t${move[1]}')!);
      controller.finishPourAnimation();
    }
    await tester.pump();
    final controls = tester.widget<GameControls>(find.byType(GameControls));
    await tester.runAsync(() async {
      controls.onHint();
      // The hint runs in a real isolate, outside Flutter's fake clock.
      for (var i = 0; i < 200 && controller.failureReason == null; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 10));
      }
    });
    await tester.pump();
    expect(find.text('Çözüm kalmadı'), findsOneWidget);
    expect(find.text('Şu an uygun ipucu bulunamadı.'), findsNothing);
    expect(rewards.coins, before);
    expect(container.read(gameControllerProvider).hintUses, 0);
    expect(container.read(tempoControllerProvider).running, isFalse);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('guided taps solve practice without a clock or spending hints', (
    tester,
  ) async {
    await open(tester, level: 1, size: const Size(360, 640));
    final container = ProviderScope.containerOf(
      tester.element(find.byType(GameScreen)),
    );
    expect(container.read(tempoControllerProvider).enabled, isFalse);
    for (var move = 0; move < 10; move++) {
      if (container.read(gameControllerProvider).isSolved) break;
      for (var tap = 0; tap < 2; tap++) {
        final hand = tester.widget<GuideHand>(find.byType(GuideHand));
        final tube = find.byKey(ValueKey('tube-${hand.contents.id}'));
        await tester.tap(tube);
        await tester.pump();
      }
      expect(find.byType(GuideHand), findsNothing);
      await tester.pump(const Duration(milliseconds: 1300));
      await tester.pump();
    }
    await tester.pump(const Duration(seconds: 2));
    await tester.pump(const Duration(seconds: 1));
    final game = container.read(gameControllerProvider);
    expect(game.isSolved, isTrue);
    expect(game.hintUses, 0);
    expect(find.byKey(const ValueKey('next-level-button')), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets(
    'guidance adapts to another source and can be dismissed and restored',
    (tester) async {
      await open(
        tester,
        level: 1,
        size: const Size(320, 568),
        colourPatterns: true,
      );
      final initial = tester
          .widget<GuideHand>(find.byType(GuideHand))
          .contents
          .id;
      final other = initial == 't1' ? 't2' : 't1';
      await tester.tap(find.byKey(ValueKey('tube-$other')));
      await tester.pump();
      expect(
        tester.widget<GuideHand>(find.byType(GuideHand)).contents.isEmpty,
        isTrue,
      );
      await tester.tap(find.byIcon(Icons.close_rounded));
      await tester.pump();
      expect(find.byType(GuideHand), findsNothing);
      await tester.tap(find.byKey(const ValueKey('hint-button')));
      await tester.pump();
      expect(find.byType(GuideHand), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    },
  );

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

  for (final patterns in [true, false]) {
    testWidgets('tube colours and hidden layers with patterns=$patterns', (
      tester,
    ) async {
      final level = CampaignLevels.all.firstWhere(
        (level) => level.hiddenTubeId != null,
      );
      await open(
        tester,
        level: level.number,
        size: const Size(390, 844),
        colourPatterns: patterns,
      );
      expect(
        find.byType(PremiumTubeBoard),
        patterns ? findsNothing : findsOneWidget,
      );
      final l = tester.element(find.byType(GameScreen)).l10n;
      for (final (index, tube) in level.tubes.indexed) {
        final node = tester.getSemantics(
          find.byKey(ValueKey('tube-${tube.id}')),
        );
        expect(
          node.label,
          l.tubeSemantics('${index + 1}', tube.liquids.length),
        );
        final hidden = tube.id == level.hiddenTubeId && tube.liquids.length > 1;
        final visible = hidden ? [tube.topColor!] : tube.liquids.reversed;
        expect(
          node.value,
          [
            for (final colour in visible) colour.localizedName(l),
            if (hidden) l.hiddenLiquid,
          ].join(', '),
        );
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

class _TestAds extends AdService {
  _TestAds() : super(const _SilentAudio()) {
    rewardedReady.value = true;
  }

  bool earned = false;
  int interstitials = 0;

  @override
  Future<bool> showRewarded() async => earned;

  @override
  Future<void> showInterstitial() async => interstitials++;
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
