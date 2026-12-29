import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_sort/core/l10n/locale_controller.dart';
import 'package:liquid_sort/core/services/feedback_service.dart';
import 'package:liquid_sort/features/game/application/game_controller.dart';
import 'package:liquid_sort/features/game/data/campaign_levels.dart';
import 'package:liquid_sort/features/game/domain/campaign_solver.dart';
import 'package:liquid_sort/features/game/domain/game_state.dart';
import 'package:liquid_sort/features/game/domain/game_status.dart';
import 'package:liquid_sort/features/progress/data/progress_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// These tests play through the real [GameController], so a level that passes
/// here can be finished in the app without the extra tube, undo or hints.
void main() {
  late ProviderContainer container;
  late GameController game;

  final solutions = (jsonDecode(
    File('test/fixtures/campaign_solutions.json').readAsStringSync(),
  ) as Map<String, Object?>).map(
    (level, line) => MapEntry(int.parse(level), [
      for (final move in (line! as String).split(' '))
        (source: move.split('>')[0], destination: move.split('>')[1]),
    ]),
  );

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    container = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(preferences),
        progressRepositoryProvider.overrideWithValue(
          SharedPreferencesProgressRepository(preferences),
        ),
        feedbackServiceProvider.overrideWithValue(const _SilentFeedback()),
      ],
    );
    game = container.read(gameControllerProvider.notifier);
  });
  tearDown(() => container.dispose());

  GameState state() => container.read(gameControllerProvider);

  /// Taps source then destination exactly like a player would.
  bool tryMove(String source, String destination) {
    if (state().selectedTubeId case final selected?) game.tapTube(selected);
    game.tapTube(source);
    if (state().selectedTubeId != source) return false;
    final result = game.tapTube(destination);
    if (!(result?.isSuccess ?? false)) return false;
    game.commitPour(result!);
    game.finishPourAnimation();
    return true;
  }

  test('campaign has 200 levels, each with a stored solution', () {
    expect(CampaignLevels.all, hasLength(CampaignLevels.count));
    expect(solutions.keys.toSet(), {
      for (var n = 1; n <= CampaignLevels.count; n++) n,
    });
  });

  test('every level can be completed within its limits', () {
    for (final level in CampaignLevels.all) {
      game.startLevel(level.number);
      for (final move in solutions[level.number]!) {
        expect(
          tryMove(move.source, move.destination),
          isTrue,
          reason: 'Level ${level.number}: $move rejected; regenerate levels.',
        );
      }
      expect(
        state().status,
        GameStatus.completed,
        reason: 'Level ${level.number} is not finished by its solution.',
      );
      expect(
        state().moveCount,
        lessThanOrEqualTo(level.parMoves),
        reason: 'Level ${level.number}: par is unreachable.',
      );
    }
  });

  test('solver and game agree on legal moves throughout random play', () {
    final random = math.Random(3);
    for (final level in CampaignLevels.all) {
      game.startLevel(level.number);
      final played = <SolverMove>[];
      for (var step = 0; step < 12; step++) {
        if (state().status != GameStatus.playing) break;
        final legal = CampaignSolver(
          level,
          tubes: state().tubes,
          moveCount: state().moveCount,
          heatRemaining: game.heatUnitsRemaining,
        ).legalMoves().toSet();
        final ids = [for (final tube in state().tubes) tube.id];
        final accepted = <SolverMove>{};
        for (final source in ids) {
          for (final destination in ids) {
            if (source == destination) continue;
            if (state().selectedTubeId case final id?) game.tapTube(id);
            game.tapTube(source);
            if (state().selectedTubeId != source) continue;
            final result = game.tapTube(destination);
            if (!(result?.isSuccess ?? false)) continue;
            accepted.add((source: source, destination: destination));
            // Play it, then undo, to probe the next pair from the same board.
            game.commitPour(result!);
            game.finishPourAnimation();
            if (state().status == GameStatus.playing) {
              game.undo(consumeFreeCharge: false);
            } else {
              // That pour ended the level: replay up to this position.
              game.startLevel(level.number);
              for (final move in played) {
                expect(tryMove(move.source, move.destination), isTrue);
              }
            }
          }
        }
        expect(legal, accepted, reason: 'Level ${level.number}, step $step');
        if (legal.isEmpty) break;
        final next = legal.elementAt(random.nextInt(legal.length));
        expect(tryMove(next.source, next.destination), isTrue);
        played.add(next);
      }
    }
  });

  test('no two levels are the same puzzle recoloured', () {
    final seen = <String, int>{};
    for (final level in CampaignLevels.all) {
      final names = <int, int>{};
      final board = [
        for (final tube in level.tubes)
          [
            for (final color in tube.liquids)
              names.putIfAbsent(color.index, () => names.length),
          ].join(','),
      ].join('|');
      expect(
        seen[board],
        isNull,
        reason: 'Levels ${seen[board]} and ${level.number} match.',
      );
      seen[board] = level.number;
    }
  });

  test('difficulty rises across the campaign', () {
    double average(int from, int to) {
      var total = 0;
      for (var n = from; n <= to; n++) {
        total += CampaignLevels.difficultyOf(n);
      }
      return total / (to - from + 1);
    }

    final blocks = [
      for (var start = 1; start < CampaignLevels.count; start += 50)
        average(start, start + 49),
    ];
    for (var i = 1; i < blocks.length; i++) {
      expect(blocks[i], greaterThan(blocks[i - 1]), reason: '$blocks');
    }
  });

  test('a legal pour can remain even when level 7 has no solution', () async {
    game.startLevel(7);
    for (final move in '15 26 25 36 32 13 15 43 41 46'.split(' ')) {
      expect(tryMove('t${move[0]}', 't${move[1]}'), isTrue);
    }
    expect(state().status, GameStatus.playing);
    await game.showHint();
    expect(state().status, GameStatus.failed);
    expect(game.failureReason, GameFailureReason.unsolvable);
    expect(state().hintUses, 0);
    expect(game.canUseExtraTubeAtDeadEnd, isFalse);
    expect(game.undo(), isTrue);
    expect(game.failureReason, isNull);
    expect(state().status, GameStatus.playing);
    game.failLevel();
    expect(game.undo(), isFalse);
    expect(game.failureReason, GameFailureReason.time);
  });

  test('hints lead to a win on every mechanic', () async {
    for (final number in const [14, 20, 30, 50, 200]) {
      game.startLevel(number);
      for (var i = 0; i < 80 && state().status == GameStatus.playing; i++) {
        await game.showHint();
        final hint = state();
        expect(hint.hintSourceId, isNotNull, reason: 'Level $number, move $i');
        expect(tryMove(hint.hintSourceId!, hint.hintDestinationId!), isTrue);
      }
      expect(state().status, GameStatus.completed, reason: 'Level $number');
    }
  });
}

class _SilentFeedback implements FeedbackService {
  const _SilentFeedback();
  @override
  Future<void> button() async {}
  @override
  Future<void> completion() async {}
  @override
  Future<void> invalid() async {}
  @override
  Future<void> pour() async {}
  @override
  Future<void> selection() async {}
  @override
  Future<void> undo() async {}
}
