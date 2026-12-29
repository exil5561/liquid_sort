import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/ads/ad_service.dart';
import '../../../core/services/premium_feedback_service.dart';
import '../../progress/data/progress_repository.dart';
import '../../settings/domain/game_difficulty.dart';
import '../domain/achievement_result.dart';
import '../domain/flow_combo_state.dart';
import '../domain/level_result.dart';
import '../domain/reward_calculator.dart';
import '../domain/star_rating_service.dart';

final rewardControllerProvider =
    NotifierProvider<RewardController, LevelResult?>(RewardController.new);

class RewardController extends Notifier<LevelResult?> {
  static const _starRating = StarRatingService();
  static const _rewardCalculator = RewardCalculator();

  @override
  LevelResult? build() => null;

  void reset() => state = null;

  Future<LevelResult> completeLevel({
    required int level,
    required int moves,
    required int parMoves,
    required int? previousBest,
    required int undoUses,
    required int hintUses,
    required bool extraTubeUsed,
    required bool firstTry,
    required FlowComboState flow,
  }) async {
    final stars = _starRating.calculate(
      moves: moves,
      parMoves: parMoves,
      undoUses: undoUses,
      hintUses: hintUses,
      extraTubeUsed: extraTubeUsed,
    );
    final achievements = _achievements(
      moves: moves,
      parMoves: parMoves,
      previousBest: previousBest,
      undoUses: undoUses,
      hintUses: hintUses,
      extraTubeUsed: extraTubeUsed,
      firstTry: firstTry,
      highestFlow: flow.highestComboThisLevel,
    );
    final repository = ref.read(progressRepositoryProvider);
    final difficulty = repository is DifficultyPreferences
        ? (repository as DifficultyPreferences).difficulty
        : GameDifficulty.normal;
    final reward = _rewardCalculator.calculate(
      level: level,
      stars: stars,
      flow: flow,
      achievements: achievements,
      hintUses: hintUses,
      difficulty: difficulty,
    );
    final result = LevelResult(
      level: level,
      movesUsed: moves,
      parMoves: parMoves,
      previousBest: previousBest,
      highestFlowCombo: flow.highestComboThisLevel,
      undoUses: undoUses,
      hintUses: hintUses,
      extraTubeUsed: extraTubeUsed,
      stars: stars,
      reward: reward,
      achievements: achievements,
    );
    state = result;

    await repository.saveLevelCompleted(level, moves);
    final rewardRepository = repository is RewardProgressRepository
        ? repository as RewardProgressRepository
        : null;
    if (rewardRepository != null) {
      await rewardRepository.saveLevelRewards(
        level: level,
        stars: stars,
        coinsEarned: reward.totalCoins,
        highestCombo: flow.highestComboThisLevel,
        achievements: achievements.map((item) => item.id.name).toList(),
      );
    }
    unawaited(ref.read(premiumFeedbackServiceProvider).levelVictory());
    return result;
  }

  bool _claiming = false;

  Future<LevelResult?> doubleReward() async {
    final current = state;
    final progress = ref.read(progressRepositoryProvider);
    if (_claiming ||
        current == null ||
        current.reward.isDoubled ||
        current.reward.subtotal <= 0 ||
        progress is! RewardProgressRepository) {
      return null;
    }
    _claiming = true;
    try {
      final earned = await ref.read(adServiceProvider).showRewarded();
      if (!earned || !ref.mounted || !identical(state, current)) return null;
      await (progress as RewardProgressRepository).grantCoins(
        current.reward.subtotal,
      );
      if (!ref.mounted || !identical(state, current)) return null;
      return state = current.copyWith(
        reward: current.reward.copyWith(isDoubled: true),
      );
    } finally {
      _claiming = false;
    }
  }

  List<AchievementResult> _achievements({
    required int moves,
    required int parMoves,
    required int? previousBest,
    required int undoUses,
    required int hintUses,
    required bool extraTubeUsed,
    required bool firstTry,
    required int highestFlow,
  }) {
    final results = <AchievementResult>[];
    if (moves <= parMoves && undoUses == 0 && hintUses == 0) {
      results.add(const AchievementResult(id: AchievementId.perfectSort));
    } else if (moves <= parMoves) {
      results.add(const AchievementResult(id: AchievementId.underPar));
    }
    if (undoUses == 0) {
      results.add(const AchievementResult(id: AchievementId.noUndo));
    }
    if (hintUses == 0) {
      results.add(const AchievementResult(id: AchievementId.noHint));
    }
    if (highestFlow >= 5) {
      results.add(const AchievementResult(id: AchievementId.flowMaster));
    }
    if (previousBest == null || moves < previousBest) {
      results.add(const AchievementResult(id: AchievementId.newRecord));
    }
    if (firstTry) {
      results.add(const AchievementResult(id: AchievementId.firstTry));
    }
    if (!extraTubeUsed) {
      results.add(const AchievementResult(id: AchievementId.noExtraTube));
    }
    return results.take(4).toList(growable: false);
  }
}
