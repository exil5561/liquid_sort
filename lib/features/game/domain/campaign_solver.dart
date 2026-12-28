import 'dart:collection';
import 'dart:math' as math;
import 'dart:typed_data';

import 'level_definition.dart';
import 'liquid_color_id.dart';
import 'tube_model.dart';

/// One pour, expressed with the same tube ids the player taps.
typedef SolverMove = ({String source, String destination});

class SolverResult {
  const SolverResult({required this.moves, required this.exhausted});

  /// The winning line, or `null` when none was found.
  final List<SolverMove>? moves;

  /// True when every reachable position was visited, so `moves == null` proves
  /// the position is lost rather than merely hard.
  final bool exhausted;

  bool get isSolved => moves != null;
}

/// Solver that understands every campaign mechanic (mix, heat, portal, valve,
/// ice, lock, narrow tubes, bomb and move limits).
///
/// Positions are packed into small integers, so it is fast enough for the level
/// generator and for in-game hints. The rules mirror `PourRules` and
/// `GameController`; `campaign_solvability_test.dart` guards that equivalence.
class CampaignSolver {
  CampaignSolver(
    this.level, {
    List<TubeModel>? tubes,
    this.moveCount = 0,
    int? heatRemaining,
  }) : _tubes = tubes ?? level.tubes,
       _heat = heatRemaining ?? level.heatUnitCapacity {
    int indexOf(String? id) =>
        id == null ? -1 : _tubes.indexWhere((tube) => tube.id == id);
    _frozen = indexOf(level.frozenTubeId);
    _locked = indexOf(level.lockedTubeId);
    _heater = indexOf(level.heatedTubeId);
    _valve = indexOf(level.valveTubeId);
    _portalA = indexOf(level.portalTubeA);
    _portalB = indexOf(level.portalTubeB);
    _bomb = indexOf(level.bombTubeId);
    _capacity = [for (final tube in _tubes) tube.capacity];
    _special = [
      for (var index = 0; index < _tubes.length; index++)
        index == _frozen ||
            index == _locked ||
            index == _heater ||
            index == _valve ||
            index == _portalA ||
            index == _portalB ||
            index == _bomb,
    ];
    for (final recipe in level.mixRecipes) {
      final a = recipe.first.index + 1;
      final b = recipe.second.index + 1;
      _mix[a * 16 + b] = recipe.result.index + 1;
      _mix[b * 16 + a] = recipe.result.index + 1;
    }
    final counts = <LiquidColorId, int>{};
    for (final tube in _tubes) {
      for (final color in tube.liquids) {
        counts[color] = (counts[color] ?? 0) + 1;
      }
    }
    if (_heater >= 0) {
      for (final entry in counts.entries) {
        if (entry.value < 4) _waste[entry.key.index + 1] = true;
      }
    }
  }

  final LevelDefinition level;
  final int moveCount;
  final List<TubeModel> _tubes;
  final int _heat;

  late final int _frozen;
  late final int _locked;
  late final int _heater;
  late final int _valve;
  late final int _portalA;
  late final int _portalB;
  late final int _bomb;
  late final List<int> _capacity;
  late final List<bool> _special;
  final Uint8List _mix = Uint8List(256);
  final List<bool> _waste = List.filled(16, false);

  // A tube is four 4-bit cells, bottom cell in the lowest bits, 0 = empty.
  static int _length(int tube) => tube == 0
      ? 0
      : tube < 0x10
      ? 1
      : tube < 0x100
      ? 2
      : tube < 0x1000
      ? 3
      : 4;

  static bool _uniform(int tube) => tube == (tube & 15) * _ones[_length(tube)];
  static const _ones = [0, 0x1, 0x11, 0x111, 0x1111];

  static int _topGroup(int tube, int length) {
    final color = (tube >> (4 * (length - 1))) & 15;
    var count = 1;
    while (count < length &&
        (tube >> (4 * (length - 1 - count))) & 15 == color) {
      count++;
    }
    return count;
  }

  static bool _completed(int tube) => tube >= 0x1000 && _uniform(tube);

  Uint16List _pack() {
    final state = Uint16List(_tubes.length);
    for (var index = 0; index < state.length; index++) {
      final liquids = _tubes[index].liquids;
      for (var unit = 0; unit < liquids.length; unit++) {
        state[index] |= (liquids[unit].index + 1) << (4 * unit);
      }
    }
    return state;
  }

  bool _solved(Uint16List state) {
    for (final tube in state) {
      if (tube != 0 && !_completed(tube)) return false;
    }
    return true;
  }

  bool _failed(Uint16List state, int moves) {
    if (_bomb >= 0 &&
        moves >= level.bombMoveLimit! &&
        !_completed(state[_bomb])) {
      return true;
    }
    return level.moveLimit != null && moves >= level.moveLimit!;
  }

  void _expand(
    Uint16List state,
    int moves,
    int heat,
    void Function(Uint16List next, int heat, int source, int destination) visit,
  ) {
    var completed = 0;
    if (_locked >= 0) {
      for (final tube in state) {
        if (_completed(tube)) completed++;
      }
    }
    bool blocked(int index) =>
        (index == _frozen && moves < level.frozenForMoves) ||
        (index == _locked && completed < level.unlockAfterCompletedTubes);

    for (var source = 0; source < state.length; source++) {
      final from = state[source];
      if (from == 0 || source == _valve || _completed(from)) continue;
      if (blocked(source)) continue;
      final fromLength = _length(from);
      final group = _topGroup(from, fromLength);
      final color = (from >> (4 * (fromLength - 1))) & 15;

      for (var tapped = 0; tapped < state.length; tapped++) {
        if (tapped == source || blocked(tapped)) continue;
        if (tapped == _heater) {
          if (heat <= 0) continue;
          final amount = math.min(group, heat);
          final next = Uint16List.fromList(state);
          next[source] = from & ((1 << (4 * (fromLength - amount))) - 1);
          visit(next, heat - amount, source, tapped);
          continue;
        }
        final target = tapped == _portalA
            ? _portalB
            : tapped == _portalB
            ? _portalA
            : tapped;
        if (target == source || (target != tapped && blocked(target))) continue;
        final into = state[target];
        final intoLength = _length(into);
        final free = _capacity[target] - intoLength;
        if (free <= 0) continue;

        var amount = math.min(group, free);
        var result = into;
        if (into == 0) {
          if (group == fromLength) continue; // Useless move.
          result = color * _ones[amount];
        } else {
          final top = (into >> (4 * (intoLength - 1))) & 15;
          if (top == color) {
            result |= (color * _ones[amount]) << (4 * intoLength);
          } else {
            final mixed = _mix[top * 16 + color];
            if (mixed == 0) continue;
            amount = math.min(amount, _topGroup(into, intoLength));
            final keep = intoLength - amount;
            result =
                (into & ((1 << (4 * keep)) - 1)) |
                (mixed * _ones[amount * 2]) << (4 * keep);
          }
        }
        final next = Uint16List.fromList(state);
        next[source] = from & ((1 << (4 * (fromLength - amount))) - 1);
        next[target] = result;
        visit(next, heat, source, tapped);
      }
    }
  }

  /// Every legal pour from the current position.
  List<SolverMove> legalMoves() {
    final moves = <SolverMove>[];
    _expand(_pack(), moveCount, _heat, (_, _, source, destination) {
      moves.add((
        source: _tubes[source].id,
        destination: _tubes[destination].id,
      ));
    });
    return moves;
  }

  /// Position after [move], which must be legal here.
  ({List<TubeModel> tubes, int heatRemaining}) apply(SolverMove move) {
    ({List<TubeModel> tubes, int heatRemaining})? applied;
    _expand(_pack(), moveCount, _heat, (next, heat, source, destination) {
      if (_tubes[source].id != move.source ||
          _tubes[destination].id != move.destination) {
        return;
      }
      applied = (
        tubes: [
          for (var index = 0; index < next.length; index++)
            _tubes[index].copyWith(
              liquids: [
                for (var rest = next[index]; rest != 0; rest >>= 4)
                  LiquidColorId.values[(rest & 15) - 1],
              ],
            ),
        ],
        heatRemaining: heat,
      );
    });
    return applied ?? (throw ArgumentError.value(move, 'move', 'Illegal move'));
  }

  String _key(Uint16List state, int moves) {
    // Interchangeable tubes are sorted so mirrored positions collapse.
    final plain = <int>[];
    final fixed = <int>[];
    for (var index = 0; index < state.length; index++) {
      if (_special[index] || _capacity[index] != 4) {
        fixed.add(state[index]);
      } else {
        plain.add(state[index]);
      }
    }
    plain.sort();
    return String.fromCharCodes([
      math.min(moves, level.frozenForMoves),
      ...fixed,
      ...plain,
    ]);
  }

  final Int32List _bottoms = Int32List(16);

  int _estimate(Uint16List state) {
    _bottoms.fillRange(0, 16, 0);
    var estimate = 0;
    for (final tube in state) {
      if (tube == 0) continue;
      var previous = tube & 15;
      _bottoms[previous]++;
      if (_waste[previous]) estimate++;
      for (var rest = tube >> 4; rest != 0; rest >>= 4) {
        final color = rest & 15;
        if (color != previous) {
          estimate++;
          if (_waste[color]) estimate++;
        }
        previous = color;
      }
    }
    for (final count in _bottoms) {
      if (count > 1) estimate += count - 1;
    }
    return estimate;
  }

  /// Weighted best-first search. [weight] 1 favours short solutions, higher
  /// values favour speed. The node cap keeps results reproducible.
  SolverResult solve({int weight = 3, int maxNodes = 60000}) {
    final start = _Node(_pack(), moveCount, _heat, null, -1, -1);
    final best = <String, int>{_key(start.state, moveCount): moveCount};
    final open = SplayTreeMap<int, List<_Node>>();
    void push(_Node node) => (open[(node.moves - moveCount) +
            weight * _estimate(node.state)] ??= [])
        .add(node);
    push(start);

    var visited = 0;
    while (open.isNotEmpty) {
      final priority = open.firstKey()!;
      final bucket = open[priority]!;
      final node = bucket.removeLast();
      if (bucket.isEmpty) open.remove(priority);
      if (_solved(node.state)) {
        return SolverResult(moves: _path(node), exhausted: false);
      }
      if (_failed(node.state, node.moves)) continue;
      if (best[_key(node.state, node.moves)]! < node.moves) continue;
      if (++visited > maxNodes) {
        return const SolverResult(moves: null, exhausted: false);
      }
      _expand(node.state, node.moves, node.heat, (
        next,
        heat,
        source,
        destination,
      ) {
        final moves = node.moves + 1;
        final key = _key(next, moves);
        final known = best[key];
        if (known != null && known <= moves) return;
        best[key] = moves;
        push(_Node(next, moves, heat, node, source, destination));
      });
    }
    return const SolverResult(moves: null, exhausted: true);
  }

  /// Shortest line found across several search profiles.
  SolverResult solveShort({int maxNodes = 60000}) {
    var best = const SolverResult(moves: null, exhausted: false);
    for (final weight in const [4, 2, 1]) {
      final result = solve(weight: weight, maxNodes: maxNodes);
      if (result.exhausted) return result;
      if (result.moves != null &&
          (best.moves == null || result.moves!.length < best.moves!.length)) {
        best = result;
      }
    }
    return best;
  }

  List<SolverMove> _path(_Node end) {
    final moves = <SolverMove>[];
    for (var node = end; node.parent != null; node = node.parent!) {
      moves.add((
        source: _tubes[node.source].id,
        destination: _tubes[node.destination].id,
      ));
    }
    return moves.reversed.toList();
  }

  /// Share of games won by a casual player who prefers matching colours but
  /// never plans ahead. Move and bomb limits are ignored: this measures how
  /// easily the board itself dead-ends.
  double casualWinRate({int games = 80, int seed = 7}) {
    final random = math.Random(seed);
    var wins = 0;
    for (var game = 0; game < games; game++) {
      var state = _pack();
      var heat = _heat;
      for (var moves = moveCount; moves < moveCount + 160; moves++) {
        if (_solved(state)) {
          wins++;
          break;
        }
        Uint16List? chosen;
        var chosenHeat = heat;
        var total = 0;
        _expand(state, moves, heat, (next, nextHeat, source, destination) {
          final from = state[source];
          final color = (from >> (4 * (_length(from) - 1))) & 15;
          final int appeal;
          if (destination == _heater) {
            appeal = _waste[color] ? 12 : 1;
          } else {
            appeal = state[destination] == 0 ? 2 : 10;
          }
          total += appeal;
          if (random.nextInt(total) < appeal) {
            chosen = next;
            chosenHeat = nextHeat;
          }
        });
        if (chosen == null) break;
        state = chosen!;
        heat = chosenHeat;
      }
    }
    return wins / games;
  }
}

class _Node {
  const _Node(
    this.state,
    this.moves,
    this.heat,
    this.parent,
    this.source,
    this.destination,
  );

  final Uint16List state;
  final int moves;
  final int heat;
  final _Node? parent;
  final int source;
  final int destination;
}
