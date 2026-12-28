import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_sort/features/game/data/campaign_levels.dart';
import 'package:liquid_sort/features/game/domain/game_state.dart';
import 'package:liquid_sort/features/game/domain/level_definition.dart';
import 'package:liquid_sort/features/game/domain/pour_result.dart';
import 'package:liquid_sort/features/game/domain/pour_rules.dart';
import 'package:liquid_sort/features/game/presentation/premium/premium_pour.dart';
import 'package:liquid_sort/features/game/presentation/premium/premium_tube_board.dart';
import 'package:liquid_sort/features/game/presentation/premium/premium_visuals.dart';
import 'package:liquid_sort/features/game/presentation/premium/tube_geometry.dart';
import 'package:liquid_sort/features/game/presentation/widgets/tube_board.dart';
import 'package:liquid_sort/l10n/app_localizations.dart';

void main() {
  const geometry = TubeGeometry(Size(60, 60 * TubeGeometry.aspect));

  test('liquid reaches the lip at the spill angle, never past horizontal', () {
    for (var units = 0; units <= 4; units++) {
      final level = geometry.levelY(units.toDouble(), 4);
      final angle = geometry.spillAngle(level);
      expect(angle, inInclusiveRange(0, math.pi / 2));
      // Height of the lip above the level surface once the tube has tilted.
      final lip = geometry.lip(1);
      final rise =
          (level - lip.dy) * math.cos(angle) -
          (lip.dx - geometry.size.width / 2) * math.sin(angle);
      expect(rise, closeTo(0, 1e-9), reason: '$units units');
    }
  });

  test('a pour starts and ends at rest and moves all of the liquid', () {
    PremiumPour at(double progress, Offset from, Offset to) => PremiumPour.at(
      progress,
      geometry: geometry,
      source: from,
      destination: to,
      boardWidth: 360,
      unitsBefore: 4,
      amount: 2,
      capacity: 4,
    );
    const left = Offset(10, 20);
    const right = Offset(290, 260);
    for (final (from, to) in [(left, right), (right, left)]) {
      for (final progress in [0.0, 1.0]) {
        final pose = at(progress, from, to);
        expect(pose.tilt, 0);
        expect(pose.isStreaming, isFalse);
        expect(pose.lip, from + geometry.lip(pose.direction));
        expect(pose.transferred, progress);
      }
      expect(at(.55, from, to).isStreaming, isTrue);
      expect(at(PremiumPour.commitAt, from, to).transferred, 1);
    }
  });

  test('a narrow tube is shorter but holds units of the same height', () {
    double unit(TubeGeometry g, int capacity) =>
        g.levelY(0, capacity) - g.levelY(1, capacity);
    final narrow = TubeGeometry.forCapacity(60, 2);
    expect(narrow.size.height, lessThan(geometry.size.height));
    expect(unit(narrow, 2), closeTo(unit(geometry, 4), 1e-9));
    expect(TubeGeometry.forCapacity(60, 4).size, geometry.size);
  });

  group('board', () {
    late AnimationController pour;
    late AnimationController idle;
    final first = CampaignLevels.byNumber(1);

    Future<void> pump(
      WidgetTester tester, {
      LevelDefinition? on,
      int shift = 0,
      PourResult? pending,
      bool patterns = false,
      double maxHeight = double.infinity,
      ValueChanged<String>? onTap,
    }) {
      final level = on ?? first;
      return tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: SingleChildScrollView(
              child: TubeBoard(
                gameState: GameState.fromLevel(level),
                animation: pour,
                shakeAnimation: idle,
                celebrationAnimation: idle,
                celebratingTubeId: null,
                frozenTubeIds: {?level.frozenTubeId},
                lockedTubeId: level.lockedTubeId,
                hiddenTubeId: level.hiddenTubeId,
                heatedTubeId: level.heatedTubeId,
                portalTubeA: level.portalTubeA,
                portalTubeB: level.portalTubeB,
                valveTubeId: level.valveTubeId,
                bombTubeId: level.bombTubeId,
                bombRemaining: level.bombMoveLimit,
                movingTubes: level.movingEveryMoves > 0,
                movingLayoutShift: shift,
                bottomTubeCount: level.tubes.where((t) => t.isEmpty).length,
                pendingPour: pending,
                accessibilityPatterns: patterns,
                premium: true,
                maxHeight: maxHeight,
                onTubeTap: onTap ?? (_) {},
              ),
            ),
          ),
        ),
      );
    }

    Future<void> prepare(WidgetTester tester) async {
      await tester.runAsync(PremiumVisuals.load);
      expect(PremiumVisuals.program, isNotNull, reason: 'Shader must compile.');
      pour = AnimationController(vsync: tester);
      idle = AnimationController(vsync: tester);
      addTearDown(pour.dispose);
      addTearDown(idle.dispose);
    }

    testWidgets('taps reach the right tube', (tester) async {
      await prepare(tester);
      final taps = <String>[];
      await pump(tester, onTap: taps.add);
      expect(find.byType(PremiumTubeBoard), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('tube-t1')));
      await tester.tap(find.byKey(const ValueKey('tube-t3')));
      expect(taps, ['t1', 't3']);
    });

    testWidgets('paints every stage of a pour without errors', (tester) async {
      await prepare(tester);
      final result = const PourRules().executePour(
        tubes: first.tubes,
        sourceTubeId: 't1',
        destinationTubeId: 't3',
        currentMoveCount: 0,
      );
      await pump(tester, pending: result);
      for (var step = 0; step <= 20; step++) {
        pour.value = step / 20;
        await tester.pump(const Duration(milliseconds: 50));
        expect(tester.takeException(), isNull, reason: 'step $step');
      }
    });

    testWidgets('draws every campaign level', (tester) async {
      await prepare(tester);
      for (final level in CampaignLevels.all) {
        await pump(tester, on: level);
        await tester.pump(const Duration(milliseconds: 50));
        expect(tester.takeException(), isNull, reason: 'level ${level.number}');
        expect(find.byType(PremiumTubeBoard), findsOneWidget);
      }
    });

    testWidgets('draws every kind of pour on special tubes', (tester) async {
      await prepare(tester);
      final seen = <String>{};
      for (final level in CampaignLevels.all) {
        final portals = level.portalTubeA == null
            ? const <String, String>{}
            : {
                level.portalTubeA!: level.portalTubeB!,
                level.portalTubeB!: level.portalTubeA!,
              };
        for (final source in level.tubes) {
          for (final target in level.tubes) {
            final result =
                PourRules(
                  mixRecipes: level.mixRecipes,
                  heatedTubeId: level.heatedTubeId,
                  heatUnitsRemaining: level.heatUnitCapacity,
                  portalPairs: portals,
                ).executePour(
                  tubes: level.tubes,
                  sourceTubeId: source.id,
                  destinationTubeId: target.id,
                  currentMoveCount: 0,
                );
            final move = result.move;
            if (move == null) continue;
            final kinds = {
              if (move.evaporated) 'heater',
              if (move.portalExitTubeId != null) 'portal',
              if (source.id == level.hiddenTubeId) 'hidden',
              if (target.isNarrow) 'narrow',
              if (target.id == level.valveTubeId) 'valve',
              if (move.createdMixedColor) 'mix',
            };
            if (seen.containsAll(kinds)) continue;
            seen.addAll(kinds);
            await pump(tester, on: level, pending: result);
            for (var step = 0; step <= 20; step++) {
              pour.value = step / 20;
              await tester.pump(const Duration(milliseconds: 30));
              expect(
                tester.takeException(),
                isNull,
                reason: 'level ${level.number} $kinds step $step',
              );
            }
          }
        }
      }
      expect(
        seen,
        containsAll(['heater', 'portal', 'hidden', 'narrow', 'valve']),
      );
    });

    testWidgets('moving tubes swap only once the pour is over', (tester) async {
      await prepare(tester);
      final level = CampaignLevels.all.firstWhere(
        (level) => level.movingEveryMoves > 0,
      );
      Offset at(int tube) => tester.getTopLeft(
        find.byKey(ValueKey('tube-${level.tubes[tube].id}')),
      );
      final empty = level.tubes.lastWhere((tube) => tube.isEmpty);
      final result = const PourRules().executePour(
        tubes: level.tubes,
        sourceTubeId: level.tubes.first.id,
        destinationTubeId: empty.id,
        currentMoveCount: 0,
      );
      await pump(tester, on: level);
      await tester.pump(const Duration(milliseconds: 50));
      final start = at(0);
      final next = at(1);

      await pump(tester, on: level, pending: result, shift: 1);
      for (var step = 0; step < 40; step++) {
        await tester.pump(const Duration(milliseconds: 16));
      }
      expect(at(0), start);

      await pump(tester, on: level, shift: 1);
      for (var step = 0; step < 40; step++) {
        await tester.pump(const Duration(milliseconds: 16));
      }
      expect(at(0), next);
    });

    testWidgets('board fits the visible height', (tester) async {
      await prepare(tester);
      await pump(tester, maxHeight: 440);
      final last = tester.getRect(
        find.byKey(ValueKey('tube-${first.tubes.last.id}')),
      );
      expect(last.bottom, lessThanOrEqualTo(440));
      expect(
        tester.getSize(find.byType(PremiumTubeBoard)).height,
        lessThanOrEqualTo(440.01),
      );
    });

    testWidgets('colour-blind patterns keep the classic tubes', (tester) async {
      await prepare(tester);
      await pump(tester, patterns: true);
      expect(find.byType(PremiumTubeBoard), findsNothing);
    });
  });
}
