import '../domain/color_mix_recipe.dart';
import '../domain/level_definition.dart';
import '../domain/liquid_color_id.dart';
import '../domain/tube_model.dart';

/// Compact, const-friendly description of a generated level.
///
/// [tubes] lists tubes separated by spaces, liquids bottom to top as
/// `LiquidColorId` indices: `0123` a filled tube, `-` an empty one, `-/2` an
/// empty narrow tube. The prefixes `w:`, `h:` and `v:` mark the waste, heater
/// and valve tubes; every other tube gets the id `t1`, `t2`, ... in order.
class LevelSpec {
  const LevelSpec(
    this.tubes, {
    required this.par,
    required this.difficulty,
    this.hidden,
    this.frozen,
    this.frozenMoves = 0,
    this.locked,
    this.heat = 0,
    this.portalA,
    this.portalB,
    this.bomb,
    this.bombMoves,
    this.moving = 0,
    this.recipes = 0,
    this.moveLimit,
  });

  static const orangeRecipe = ColorMixRecipe(
    first: LiquidColorId.red,
    second: LiquidColorId.yellow,
    result: LiquidColorId.orange,
  );
  static const greenRecipe = ColorMixRecipe(
    first: LiquidColorId.yellow,
    second: LiquidColorId.blue,
    result: LiquidColorId.green,
  );
  static const purpleRecipe = ColorMixRecipe(
    first: LiquidColorId.red,
    second: LiquidColorId.blue,
    result: LiquidColorId.purple,
  );
  static const allRecipes = [orangeRecipe, greenRecipe, purpleRecipe];

  final String tubes;
  final int par;

  /// Measured by `tool/generate_levels.dart`, 0 (trivial) to 100.
  final int difficulty;
  final String? hidden;
  final String? frozen;
  final int frozenMoves;
  final String? locked;
  final int heat;
  final String? portalA;
  final String? portalB;
  final String? bomb;
  final int? bombMoves;
  final int moving;

  /// How many of [allRecipes] are active.
  final int recipes;
  final int? moveLimit;

  LevelDefinition toDefinition(int number) {
    var plain = 0;
    String? heater;
    String? valve;
    final models = <TubeModel>[];
    for (final token in tubes.split(' ')) {
      var body = token;
      final String id;
      if (token.startsWith('w:')) {
        id = 'waste-$number';
        body = token.substring(2);
      } else if (token.startsWith('h:')) {
        id = heater = 'heater-$number';
        body = token.substring(2);
      } else if (token.startsWith('v:')) {
        id = valve = 'valve-$number';
        body = token.substring(2);
      } else {
        id = 't${++plain}';
      }
      final parts = body.split('/');
      models.add(
        TubeModel(
          id: id,
          capacity: parts.length > 1 ? int.parse(parts[1]) : 4,
          liquids: [
            if (parts.first != '-')
              for (final digit in parts.first.split(''))
                LiquidColorId.values[int.parse(digit)],
          ],
        ),
      );
    }
    return LevelDefinition(
      number: number,
      parMoves: par,
      tubes: models,
      hiddenTubeId: hidden,
      frozenTubeId: frozen,
      frozenForMoves: frozenMoves,
      lockedTubeId: locked,
      unlockAfterCompletedTubes: locked == null ? 0 : 1,
      heatedTubeId: heater,
      heatUnitCapacity: heat,
      showHeatGuide: number == 11,
      portalTubeA: portalA,
      portalTubeB: portalB,
      valveTubeId: valve,
      bombTubeId: bomb,
      bombMoveLimit: bombMoves,
      movingEveryMoves: moving,
      mixRecipes: allRecipes.sublist(0, recipes),
      showMixGuide: recipes > 0 && number <= 9,
      isBoss: moveLimit != null,
      moveLimit: moveLimit,
    );
  }
}
