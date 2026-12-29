import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_sort/app/theme/app_theme.dart';
import 'package:liquid_sort/core/audio/audio_service.dart';
import 'package:liquid_sort/core/l10n/locale_controller.dart';
import 'package:liquid_sort/features/game/presentation/game_screen.dart';
import 'package:liquid_sort/features/game/presentation/premium/premium_visuals.dart';
import 'package:liquid_sort/features/home/presentation/home_screen.dart';
import 'package:liquid_sort/features/level_selection/presentation/level_selection_screen.dart';
import 'package:liquid_sort/features/progress/data/progress_repository.dart';
import 'package:liquid_sort/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  const device = String.fromEnvironment('DEVICE', defaultValue: 'iphone');
  const tablet = device == 'ipad';
  const size = tablet ? Size(1032, 1376) : Size(440, 956);
  const ratio = tablet ? 2.0 : 3.0;
  const safe = EdgeInsets.only(top: tablet ? 24 : 62, bottom: tablet ? 20 : 34);
  final solutions =
      jsonDecode(
            File('test/fixtures/campaign_solutions.json').readAsStringSync(),
          )
          as Map;
  final out = Directory('build/store/$device')..createSync(recursive: true);
  testWidgets('Store scenes $device', (tester) async {
    await tester.runAsync(() async {
      final root = File(Platform.resolvedExecutable).parent;
      final sdk = Platform.environment['FLUTTER_ROOT'] ?? 'C:/src/flutter';
      for (final font in [500, 700, 900]) {
        await ui.loadFontFromList(
          File('assets/fonts/Nunito-$font.ttf').readAsBytesSync(),
          fontFamily: 'Nunito',
        );
      }
      await ui.loadFontFromList(
        File(
          '$sdk/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
        ).readAsBytesSync(),
        fontFamily: 'MaterialIcons',
      );
      final symbols = File('C:/Windows/Fonts/seguisym.ttf');
      if (symbols.existsSync()) {
        await ui.loadFontFromList(
          symbols.readAsBytesSync(),
          fontFamily: 'Symbols',
        );
      }
      expect(
        await PremiumVisuals.load(),
        isNotNull,
        reason: 'Shader missing in $root',
      );
    });
    tester.view
      ..devicePixelRatio = ratio
      ..physicalSize = size * ratio;
    addTearDown(tester.view.reset);
    final key = GlobalKey();
    Future<void> open(
      Widget child,
      String sky, {
      int at = 196,
      bool patterns = false,
      String difficulty = 'normal',
    }) async {
      await tester.pumpWidget(const SizedBox());
      // Flutter capture test lives under tool/ so CI skips the image exports.
      // ignore: invalid_use_of_visible_for_testing_member
      SharedPreferences.setMockInitialValues({
        'highestLevel': at,
        'coins': 180 + 4 * at,
        'totalStars': 3 * (at - 1) - ((at + 2) ~/ 5),
        'freeHintTokens': 3,
        'soundEnabled': false,
        'musicEnabled': false,
        'hapticsEnabled': false,
        'completedLevels': [for (var n = 1; n < at; n++) '$n'],
        for (var n = 1; n < at; n++) 'stars.$n': n % 5 == 2 ? 2 : 3,
        'difficulty': difficulty,
        'sky': sky,
        'colorAccessibilityEnabled': patterns,
      });
      final prefs = await SharedPreferences.getInstance();
      await tester.pumpWidget(
        RepaintBoundary(
          key: key,
          child: ProviderScope(
            overrides: [
              sharedPreferencesProvider.overrideWithValue(prefs),
              progressRepositoryProvider.overrideWithValue(_SeenIntros(prefs)),
              audioServiceProvider.overrideWithValue(const _SilentAudio()),
            ],
            child: MaterialApp(
              debugShowCheckedModeBanner: false,
              theme: AppTheme.dark.copyWith(platform: TargetPlatform.iOS),
              locale: const Locale('en'),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              builder: (context, child) => MediaQuery(
                data: MediaQuery.of(
                  context,
                ).copyWith(padding: safe, viewPadding: safe),
                child: child!,
              ),
              home: child,
            ),
          ),
        ),
      );
      await tester.pump();
      await tester.runAsync(() async {
        await precacheImage(
          const AssetImage('assets/images/hero.png'),
          key.currentContext!,
        );
        await precacheImage(
          const AssetImage('assets/images/final_reactor_boss.png'),
          key.currentContext!,
        );
      });
      await tester.pump(const Duration(milliseconds: 950));
      await tester.pump(const Duration(milliseconds: 400));
    }

    Future<void> save(String name) async {
      // flutter_tester defaults to Ahem boxes for unstyled Material text.
      // Supply the app typeface and a fallback for the star glyph.
      for (final p in tester.renderObjectList<RenderParagraph>(
        find.byType(RichText),
      )) {
        final span = p.text;
        if (span is! TextSpan || span.text == null) continue;
        if (span.style?.fontFamily == null || span.text!.contains('★')) {
          p.text = TextSpan(
            text: span.text,
            children: span.children,
            style: (span.style ?? const TextStyle()).copyWith(
              fontFamily: 'Nunito',
              fontFamilyFallback: const ['Symbols'],
            ),
          );
        }
      }
      await tester.pump();
      final boundary =
          key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      expect(tester.takeException(), isNull);
      await tester.runAsync(() async {
        final shot = await boundary.toImage(pixelRatio: ratio);
        final png = await shot.toByteData(format: ui.ImageByteFormat.png);
        File(
          '${out.path}/$name.png',
        ).writeAsBytesSync(png!.buffer.asUint8List());
        shot.dispose();
      });
    }

    Future<void> game(
      int level,
      String theme, {
      int moves = 0,
      bool pouring = false,
      bool pattern = false,
      bool easy = false,
    }) async {
      await open(
        GameScreen(level: level),
        theme,
        at: level,
        patterns: pattern,
        difficulty: easy ? 'easy' : 'normal',
      );
      final line = (solutions['$level'] as String).split(' ');
      for (var i = 0; i < moves; i++) {
        for (final tube in line[i].split('>')) {
          await tester.tap(find.byKey(ValueKey('tube-$tube')));
          await tester.pump();
        }
        await tester.pump(
          Duration(milliseconds: i == moves - 1 && pouring ? 450 : 1300),
        );
        await tester.pump();
      }
      if (moves == line.length) {
        await tester.pump(const Duration(milliseconds: 1700));
        await tester.pump(const Duration(milliseconds: 1200));
      }
      await save('level-$level');
    }

    await game(193, 'galaxy', moves: 1, pouring: true);
    await game(192, 'ocean');
    await game(81, 'sunset', moves: 2, pouring: true);
    await game(132, 'galaxy');
    await game(52, 'ocean', moves: 3, pouring: true);
    await game(3, 'sunset', moves: 9);
    await open(const LevelSelectionScreen(), 'ocean');
    await save('map');
    await open(const HomeScreen(), 'galaxy', at: 49);
    await save('home');
    await tester.pumpWidget(const SizedBox());
  }, timeout: const Timeout(Duration(minutes: 5)));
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
