// Regenerates the campaign and its verified solutions:
//
//   dart run tool/generate_levels.dart
//
// Seeded and node-capped, so the same source always yields the same levels.
import 'dart:convert';
import 'dart:io';
import 'dart:isolate';
import 'dart:math' as math;

import 'package:liquid_sort/features/game/data/level_spec.dart';
import 'package:liquid_sort/features/game/domain/campaign_solver.dart';

const levelCount = 200;
const candidatesPerLevel = 48;

enum Mech { hidden, mix, frozen, locked, heat, portal, bomb, valve, narrow, moving }

// The opening 50 levels keep the original teaching order.
const debut = <Mech, Set<int>>{
  Mech.mix: {5, 7, 9, 12, 15, 18, 21, 24, 27, 30, 33, 36, 39, 42, 45, 48, 50},
  Mech.hidden: {4, 9, 10, 12, 15, 19, 21, 22, 25, 27, 28, 30, 32, 38, 44, 48, 50},
  Mech.frozen: {6, 10, 13, 18, 22, 25, 27, 30, 31, 35, 40, 43, 47, 50},
  Mech.locked: {8, 14, 16, 20, 24, 28, 30, 34, 38, 41, 46, 49, 50},
  Mech.heat: {11, 17, 23, 26, 29, 30, 32, 36, 40, 44, 48, 50},
  Mech.portal: {14, 20, 32, 36, 40, 44, 48, 50},
  Mech.bomb: {16, 20, 34, 38, 40, 46, 50},
  Mech.valve: {12, 24, 35, 41, 47, 50},
  Mech.moving: {25, 37, 43, 49, 50},
  Mech.narrow: {18, 28, 39, 45, 50},
};

/// Saw-tooth curve: every chapter of ten climbs to its boss, then eases off.
double targetDifficulty(int number) {
  const rhythm = [-10, -5, -9, -2, 0, -6, 3, 1, 5, 10];
  final base = number <= 50
      ? 6 + 44 * math.pow(number / 50, .8)
      : 50 + 36 * (number - 50) / 150;
  final swing = rhythm[(number - 1) % 10] * math.min(1, number / 20);
  return (base + swing).clamp(4, 96).toDouble();
}

Set<Mech> mechanicsFor(int number, math.Random random) {
  if (number <= 50) {
    return {
      for (final entry in debut.entries)
        if (entry.value.contains(number)) entry.key,
    };
  }
  final chapter = (number - 51) ~/ 10;
  final position = (number - 1) % 10;
  final count = const [1, 2, 0, 2, 2, 1, 3, 1, 3, 3][position];
  final pool = [...Mech.values]..shuffle(random);
  // Every chapter has a signature mechanic so it feels distinct.
  final signature = Mech.values[(chapter * 3 + 1) % Mech.values.length];
  return {signature, ...pool.where((m) => m != signature)}.take(count).toSet();
}

int colorsFor(int number, math.Random random) {
  if (number <= 50) {
    const steps = [2, 5, 10, 17, 25, 35, 42, 49];
    var colors = 2;
    for (final step in steps) {
      if (number > step) colors++;
    }
    // Candidates may use fewer colours when the mechanics are already hard.
    return number <= 10
        ? colors
        : math.max(4, colors - random.nextInt(4));
  }
  final low = number <= 100 ? 5 : 6;
  return low + random.nextInt(11 - low);
}

class Built {
  Built(this.spec, this.score, this.solution);
  final Map<String, Object?> spec;
  final double score;
  final List<SolverMove> solution;
}

String source(Map<String, Object?> s) {
  final named = [
    for (final entry in s.entries)
      if (entry.key != 'tubes' && entry.value != null && entry.value != 0)
        '${entry.key}: ${entry.value is String ? "'${entry.value}'" : entry.value}',
  ];
  return "  LevelSpec('${s['tubes']}', ${named.join(', ')}),";
}

LevelSpec specOf(Map<String, Object?> s) => LevelSpec(
  s['tubes']! as String,
  par: s['par']! as int,
  difficulty: s['difficulty']! as int,
  hidden: s['hidden'] as String?,
  frozen: s['frozen'] as String?,
  frozenMoves: s['frozenMoves'] as int? ?? 0,
  locked: s['locked'] as String?,
  heat: s['heat'] as int? ?? 0,
  portalA: s['portalA'] as String?,
  portalB: s['portalB'] as String?,
  bomb: s['bomb'] as String?,
  bombMoves: s['bombMoves'] as int?,
  moving: s['moving'] as int? ?? 0,
  recipes: s['recipes'] as int? ?? 0,
  moveLimit: s['moveLimit'] as int?,
);

Map<String, Object?>? draft(int number, math.Random random, Set<Mech> mechanics) {
  final units = <int>[];
  final used = <int>{};
  var recipes = 0;
  final colors = colorsFor(number, random);
  if (mechanics.contains(Mech.mix)) {
    recipes = number <= 5 ? 1 : number <= 7 ? 2 : 3;
    const parents = [[0, 3], [3, 1], [0, 1]];
    // Blended tubes plus ordinary colours that never take part in a recipe.
    final outputs = number <= 5
        ? 1
        : number <= 9
        ? 2
        : math.min(6, 2 + random.nextInt(number > 50 ? 5 : 3));
    final plain = (colors - outputs).clamp(
      number <= 9 ? 2 : 1,
      // Leave unused colours for the heater's waste.
      mechanics.contains(Mech.heat) ? 2 : 4,
    );
    for (var i = 0; i < outputs; i++) {
      final pair = parents[i < recipes ? i : random.nextInt(recipes)];
      units.addAll([pair[0], pair[0], pair[1], pair[1]]);
    }
    final extras = [6, 7, 8, 9]..shuffle(random);
    for (final color in extras.take(plain)) {
      units.addAll(List.filled(4, color));
    }
    used.addAll([0, 1, 2, 3, 4, 5, ...extras.take(plain)]);
  } else {
    final wantsHeat = mechanics.contains(Mech.heat);
    final palette = List.generate(10, (i) => i);
    if (number > 10) palette.shuffle(random);
    for (final color in palette.take(wantsHeat ? math.min(colors, 8) : colors)) {
      units.addAll(List.filled(4, color));
      used.add(color);
    }
  }
  units.shuffle(random);
  final filled = [
    for (var i = 0; i < units.length; i += 4) units.sublist(i, i + 4),
  ];
  if (filled.any((tube) => tube.toSet().length == 1)) return null;

  final tokens = [for (final tube in filled) tube.join()];
  var heat = 0;
  if (mechanics.contains(Mech.heat)) {
    final spare = [for (var c = 9; c >= 0; c--) if (!used.contains(c)) c];
    heat = math.min(spare.length, number == 11 ? 1 : number <= 23 ? 2 : 3);
    if (heat == 0) return null;
    tokens.add('w:${spare.take(heat).join()}');
  }
  final frozen = mechanics.contains(Mech.frozen);
  final locked = mechanics.contains(Mech.locked);
  final portal = mechanics.contains(Mech.portal);
  // A lock on either portal end closes both, so such boards get a free tube.
  // Without it the player has no opening move (the old levels 14 and 20).
  final spareEmpty = (portal && (locked || frozen)) || (frozen && locked);
  final empties = spareEmpty ? 3 : 2;
  final first = filled.length + 1;
  final open = 't${first + empties - 2}';
  final last = 't${first + empties - 1}';
  for (var i = 0; i < empties; i++) {
    final narrow = i == empties - 1 && mechanics.contains(Mech.narrow);
    tokens.add(narrow ? '-/2' : '-');
  }
  if (heat > 0) tokens.add('h:-');
  if (mechanics.contains(Mech.valve)) tokens.add('v:-');

  final targets = List.generate(filled.length, (i) => 't${i + 1}')
    ..shuffle(random);
  return {
    'tubes': tokens.join(' '),
    'par': 99,
    'difficulty': 0,
    if (mechanics.contains(Mech.hidden)) 'hidden': targets[0],
    if (frozen) 'frozen': open,
    if (frozen) 'frozenMoves': number < 18 ? 1 : number <= 80 ? 2 : 3,
    if (locked) 'locked': last,
    'heat': heat,
    if (portal) 'portalA': open,
    if (portal) 'portalB': last,
    if (mechanics.contains(Mech.bomb)) 'bomb': targets[1 % targets.length],
    if (mechanics.contains(Mech.bomb)) 'bombMoves': 999,
    'moving': mechanics.contains(Mech.moving) ? 3 : 0,
    'recipes': recipes,
  };
}

Built? evaluate(int number, Map<String, Object?> spec) {
  final solver = CampaignSolver(specOf(spec).toDefinition(number));
  final result = solver.solve(weight: 3, maxNodes: 25000);
  if (result.moves == null) return null;
  final length = result.moves!.length;
  final winRate = solver.casualWinRate();
  final score = 60 * (1 - winRate) + 40 * math.min(1, length / 38);
  return Built(spec, score, result.moves!);
}

/// Move after which the bomb tube is defused in the reference solution.
int defusedAt(int number, Map<String, Object?> spec, List<SolverMove> solution) {
  final level = specOf(spec).toDefinition(number);
  var tubes = level.tubes;
  var heat = level.heatUnitCapacity;
  for (var i = 0; i < solution.length; i++) {
    final next = CampaignSolver(level, tubes: tubes, moveCount: i, heatRemaining: heat)
        .apply(solution[i]);
    tubes = next.tubes;
    heat = next.heatRemaining;
    if (tubes.firstWhere((t) => t.id == level.bombTubeId).isCompleted) return i + 1;
  }
  return solution.length;
}

(String, String, String) buildLevel(int number) {
  Built? best;
  final target = targetDifficulty(number);
  var accepted = 0;
  for (var attempt = 0; attempt < 400 && accepted < candidatesPerLevel; attempt++) {
    final random = math.Random(number * 7919 + attempt);
    // Past the taught levels the mechanic mix is fixed per level, not per try.
    final mechanics = mechanicsFor(number, math.Random(number));
    final spec = draft(number, random, mechanics);
    if (spec == null) continue;
    final built = evaluate(number, spec);
    if (built == null) continue;
    accepted++;
    if (best == null ||
        (built.score - target).abs() < (best.score - target).abs()) {
      best = built;
    }
  }
  if (best == null) throw StateError('Level $number: no solvable candidate.');

  final spec = best.spec;
  final short = CampaignSolver(specOf(spec).toDefinition(number))
      .solveShort(maxNodes: 60000);
  var solution = best.solution;
  if (short.moves != null && short.moves!.length < solution.length) {
    solution = short.moves!;
  }
  final length = solution.length;
  spec['par'] = length + math.max(1, (length * .1).round());
  spec['difficulty'] = best.score.round();
  if (spec['bomb'] != null) {
    spec['bombMoves'] = defusedAt(number, spec, solution) + math.max(3, length ~/ 6);
  }
  if (number % 10 == 0) spec['moveLimit'] = length + math.max(4, length ~/ 4);
  return (
    source(spec),
    solution.map((m) => '${m.source}>${m.destination}').join(' '),
    '$number len=$length diff=${best.score.round()} target=${target.round()}',
  );
}

Future<void> main() async {
  final rows = List<(String, String, String)?>.filled(levelCount, null);
  // Hard levels sit at the end; interleave so workers stay evenly loaded.
  final queue = List.generate(levelCount, (i) => i + 1);
  final workers = math.max(1, Platform.numberOfProcessors - 4);
  await Future.wait([
    for (var w = 0; w < workers; w++)
      Isolate.run(() => [
        for (var i = w; i < queue.length; i += workers)
          (queue[i], buildLevel(queue[i])),
      ]).then((done) {
        for (final (number, row) in done) {
          rows[number - 1] = row;
        }
      }),
  ]);

  final out = StringBuffer()
    ..writeln('// GENERATED by tool/generate_levels.dart - do not edit by hand.')
    ..writeln("import 'level_spec.dart';")
    ..writeln()
    ..writeln('const campaignSpecs = <LevelSpec>[');
  for (final row in rows) {
    out.writeln(row!.$1);
  }
  out.writeln('];');
  File('lib/features/game/data/campaign_specs.g.dart').writeAsStringSync('$out');
  Directory('test/fixtures').createSync(recursive: true);
  File('test/fixtures/campaign_solutions.json').writeAsStringSync(
    '${const JsonEncoder.withIndent('  ').convert({
      for (var i = 0; i < rows.length; i++) '${i + 1}': rows[i]!.$2,
    })}\n',
  );
  for (final row in rows) {
    stdout.writeln(row!.$3);
  }
}
