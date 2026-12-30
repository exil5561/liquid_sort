import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/audio/audio_service.dart';
import '../../../core/l10n/locale_controller.dart';
import '../../../l10n/l10n_extensions.dart';
import '../../../core/widgets/cosmic_backdrop.dart';
import '../../../core/widgets/scenes.dart';
import '../../game/presentation/game_screen.dart';
import '../../game/data/campaign_levels.dart';
import '../../settings/presentation/about_sheet.dart';
import '../../../core/widgets/premium_navigation.dart';
import '../../level_selection/presentation/level_selection_screen.dart';
import '../../progress/data/progress_repository.dart';
import '../../progress/presentation/achievements_dialog.dart';
import '../../progress/presentation/daily_reward_dialog.dart';
import '../../settings/presentation/settings_screen.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  @override
  void initState() {
    super.initState();
    // Ensure BGM is running on home even if splash kick-off was skipped.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (ref.read(sharedPreferencesProvider) == null) {
        showDialog<void>(
          context: context,
          builder: (context) => AlertDialog(
            scrollable: true,
            content: Text(context.l10n.temporarySession),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text(context.l10n.continueLabel),
              ),
            ],
          ),
        );
      }
      final audio = ref.read(audioServiceProvider);
      unawaited(audio.unlock());
      unawaited(audio.startMusic());
    });
  }

  Future<void> _openLevels() async {
    // Keep BGM going; only play the tap SFX (SFX no longer steals audio focus).
    unawaited(ref.read(audioServiceProvider).startMusic());
    unawaited(ref.read(audioServiceProvider).play(GameSound.button));
    if (!mounted) return;
    await Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const LevelSelectionScreen()),
    );
    if (mounted) setState(() {});
  }

  Future<void> _openSettings() async {
    unawaited(ref.read(audioServiceProvider).play(GameSound.button));
    if (!mounted) return;
    await Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: (_) => const SettingsScreen()));
    if (mounted) setState(() {});
  }

  Future<void> _play(int level) async {
    ref.read(audioServiceProvider).play(GameSound.button);
    final levels = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => GameScreen(level: level, fromHome: true),
      ),
    );
    if (!mounted) return;
    setState(() {});
    if (levels == true) await _openLevels();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final progress = ref.read(progressRepositoryProvider);
    final rewards = progress is RewardProgressRepository
        ? progress as RewardProgressRepository
        : null;
    final level = progress.highestUnlockedLevel.clamp(1, CampaignLevels.count);
    final gift = rewards?.canClaimDailyReward ?? false;
    return Scaffold(
      body: CosmicBackdrop(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 530),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 10, 18, 0),
                  child: Row(
                    children: [
                      Expanded(
                        child: Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: TextButton(
                            onPressed: _openAchievements,
                            style: TextButton.styleFrom(
                              backgroundColor: const Color(0x88101743),
                              side: const BorderSide(color: Colors.white24),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 10,
                              ),
                            ),
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  _Balance(
                                    Icons.star_rounded,
                                    rewards?.totalStars ?? 0,
                                    l.statStars,
                                  ),
                                  const SizedBox(width: 18),
                                  _Balance(
                                    Icons.monetization_on_rounded,
                                    rewards?.coins ?? 0,
                                    l.statCoins,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                      PremiumCircleButton(
                        icon: Icons.info_outline_rounded,
                        tooltip: l.aboutUs,
                        onPressed: () => showStudio(context),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: LayoutBuilder(
                    builder: (context, c) {
                      final tall = c.maxHeight > 520;
                      return SingleChildScrollView(
                        child: SizedBox(
                          height: c.maxHeight.clamp(406.0, double.infinity),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Spacer(flex: 2),
                              Flexible(
                                flex: 10,
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 20,
                                  ),
                                  child: FittedBox(
                                    child: Column(
                                      children: [
                                        Text(
                                          l.brandName,
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 58,
                                            height: 1.1,
                                            letterSpacing: -2.6,
                                            fontWeight: FontWeight.w900,
                                            shadows: [
                                              Shadow(
                                                color: Color(0xFF5341BB),
                                                offset: Offset(0, 4),
                                              ),
                                              Shadow(
                                                color: Color(0x994E8DFF),
                                                blurRadius: 22,
                                              ),
                                            ],
                                          ),
                                        ),
                                        const SizedBox(height: 5),
                                        Text(
                                          l.brandPuzzle,
                                          style: const TextStyle(
                                            color: Color(0xFF73F6FF),
                                            fontSize: 22,
                                            height: 1.1,
                                            letterSpacing: 8,
                                            fontWeight: FontWeight.w900,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                              const Spacer(),
                              Expanded(
                                flex: 27,
                                child: Image.asset(
                                  'assets/images/hero.png',
                                  fit: BoxFit.contain,
                                  excludeFromSemantics: true,
                                ),
                              ),
                              const Spacer(),
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 28,
                                ),
                                child: Column(
                                  children: [
                                    _PlayButton(
                                      label: l.playCta,
                                      level: l.levelNumber(level),
                                      onPressed: () => _play(level),
                                    ),
                                    SizedBox(height: tall ? 24 : 16),
                                    Row(
                                      children: [
                                        Expanded(
                                          child: _Shortcut(
                                            icon: Icons.card_giftcard_rounded,
                                            label: l.dailyReward,
                                            color: const Color(0xFFFFB751),
                                            onTap: _openDailyReward,
                                            ready: gift,
                                          ),
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: _Shortcut(
                                            icon: Icons.palette_rounded,
                                            label: l.collection,
                                            color: const Color(0xFFD6AAFF),
                                            onTap: () => showScenes(context),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                              const Spacer(flex: 3),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
                PremiumBottomBar(
                  activeIndex: 0,
                  items: [
                    PremiumBottomItem(
                      icon: Icons.home_rounded,
                      label: l.home,
                      onTap: () {},
                    ),
                    PremiumBottomItem(
                      icon: Icons.map_rounded,
                      label: l.levels,
                      onTap: _openLevels,
                    ),
                    PremiumBottomItem(
                      icon: Icons.emoji_events_rounded,
                      label: l.achievements,
                      onTap: _openAchievements,
                    ),
                    PremiumBottomItem(
                      icon: Icons.settings_rounded,
                      label: l.settings,
                      onTap: _openSettings,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _openDailyReward() async {
    unawaited(ref.read(audioServiceProvider).play(GameSound.button));
    final progress = ref.read(progressRepositoryProvider);
    final rewards = progress is RewardProgressRepository
        ? progress as RewardProgressRepository
        : null;
    if (rewards == null || !mounted) return;
    final claim = await showDailyRewardDialog(
      context: context,
      rewards: rewards,
    );
    if (!mounted) return;
    final l10n = context.l10n;
    setState(() {});
    if (claim != null) {
      ref.read(audioServiceProvider).play(GameSound.coinCount);
      final hintSuffix = claim.hintTokens > 0
          ? l10n.freeHintSuffix(claim.hintTokens)
          : '';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.dailyClaimSnack(claim.coins, hintSuffix)),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  Future<void> _openAchievements() async {
    unawaited(ref.read(audioServiceProvider).play(GameSound.button));
    final progress = ref.read(progressRepositoryProvider);
    final rewards = progress is RewardProgressRepository
        ? progress as RewardProgressRepository
        : null;
    if (!mounted) return;
    await showAchievementsDialog(
      context: context,
      progress: progress,
      rewards: rewards,
    );
  }
}

class _Balance extends StatelessWidget {
  const _Balance(this.icon, this.value, this.label);
  final IconData icon;
  final int value;
  final String label;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Icon(
        icon,
        color: const Color(0xFFFFCE53),
        size: 24,
        semanticLabel: label,
      ),
      const SizedBox(width: 5),
      Text(
        '$value',
        style: const TextStyle(
          color: Colors.white,
          fontSize: 17,
          fontWeight: FontWeight.w900,
        ),
      ),
    ],
  );
}

class _PlayButton extends StatelessWidget {
  const _PlayButton({
    required this.label,
    required this.level,
    required this.onPressed,
  });
  final String label, level;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(32),
      boxShadow: const [
        BoxShadow(color: Color(0xFF007D97), offset: Offset(0, 5)),
        BoxShadow(
          color: Color(0x550CEAD8),
          blurRadius: 26,
          offset: Offset(0, 6),
        ),
      ],
    ),
    child: Material(
      color: Colors.transparent,
      child: Ink(
        decoration: BoxDecoration(
          border: Border.all(color: const Color(0xFFA3FFF5), width: 1.6),
          borderRadius: BorderRadius.circular(32),
          gradient: const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF73FFE5), Color(0xFF19DFC5)],
          ),
        ),
        child: InkWell(
          key: const ValueKey('campaign-button'),
          onTap: onPressed,
          borderRadius: BorderRadius.circular(32),
          child: SizedBox(
            height: 68,
            child: Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.play_arrow_rounded,
                        color: Color(0xFF092E4C),
                        size: 38,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        label,
                        style: const TextStyle(
                          fontSize: 25,
                          fontWeight: FontWeight.w900,
                          color: Color(0xFF092E4C),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0x22033151),
                          borderRadius: BorderRadius.circular(24),
                        ),
                        child: Text(
                          level,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w900,
                            color: Color(0xFF092E4C),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

class _Shortcut extends StatelessWidget {
  const _Shortcut({
    required this.label,
    required this.color,
    required this.icon,
    required this.onTap,
    this.ready = false,
  });
  final IconData icon;
  final Color color;
  final String label;
  final VoidCallback onTap;
  final bool ready;
  @override
  Widget build(BuildContext context) => Material(
    color: const Color(0xAB292960),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(19),
      side: const BorderSide(color: Colors.white24),
    ),
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(19),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 15),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Badge(
                isLabelVisible: ready,
                backgroundColor: const Color(0xFFFF536E),
                child: Icon(
                  icon,
                  color: color,
                  size: 26,
                  semanticLabel: ready ? context.l10n.rewardReady : null,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                label,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w900,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
