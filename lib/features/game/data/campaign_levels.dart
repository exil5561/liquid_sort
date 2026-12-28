import '../domain/level_definition.dart';
import '../domain/level_validator.dart';
import 'campaign_specs.g.dart';

/// The campaign, built from the generated, solver-verified level specs.
///
/// To change levels, edit and rerun `tool/generate_levels.dart`.
class CampaignLevels {
  CampaignLevels._();

  /// Known without building any level, so progress code can depend on it.
  static const count = 200;

  static final List<LevelDefinition> all = _buildLevels();

  static LevelDefinition byNumber(int number) => all[number - 1];

  /// Measured difficulty of a level, 0 (trivial) to 100.
  static int difficultyOf(int number) => campaignSpecs[number - 1].difficulty;

  static List<LevelDefinition> _buildLevels() {
    assert(campaignSpecs.length == count);
    final levels = [
      for (var index = 0; index < campaignSpecs.length; index++)
        campaignSpecs[index].toDefinition(index + 1),
    ];
    assert(() {
      const validator = LevelValidator();
      for (final level in levels) {
        validator.validate(level);
      }
      return true;
    }());
    return List.unmodifiable(levels);
  }
}
