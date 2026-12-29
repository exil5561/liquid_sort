import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/app_colors.dart';
import '../../../core/audio/audio_service.dart';
import '../../../core/widgets/cosmic_backdrop.dart';
import '../../../core/widgets/glass_panel.dart';
import '../../../core/widgets/premium_navigation.dart';
import '../../../l10n/l10n_extensions.dart';
import '../../game/data/campaign_levels.dart';
import '../../game/presentation/game_screen.dart';
import '../../progress/data/progress_repository.dart';
import '../../progress/presentation/achievements_dialog.dart';
import '../../settings/presentation/settings_screen.dart';

class LevelSelectionScreen extends ConsumerStatefulWidget {
  const LevelSelectionScreen({super.key});

  @override
  ConsumerState<LevelSelectionScreen> createState() =>
      _LevelSelectionScreenState();
}

class _LevelSelectionScreenState extends ConsumerState<LevelSelectionScreen> {
  static const _perPage = 20;
  late int _page;
  late final PageController _pages;
  int get _currentPage =>
      (ref
              .read(progressRepositoryProvider)
              .highestUnlockedLevel
              .clamp(1, CampaignLevels.count) -
          1) ~/
      _perPage;
  @override
  void initState() {
    super.initState();
    _page = _currentPage;
    _pages = PageController(initialPage: _page);
  }

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  void _go(int page) {
    _pages.animateToPage(
      page,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOutCubic,
    );
  }

  Future<void> _openLevel(int level) async {
    ref.read(audioServiceProvider).startMusic();
    ref.read(audioServiceProvider).play(GameSound.button);
    final before = _currentPage;
    await Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: (_) => GameScreen(level: level)));
    if (!mounted) return;
    setState(() {});
    if (_currentPage != before) _go(_currentPage);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final progress = ref.read(progressRepositoryProvider);
    final unlocked = progress.highestUnlockedLevel;
    final completed = progress.completedLevels;
    final totalLevels = CampaignLevels.all.length;
    final rewards = progress is RewardProgressRepository
        ? progress as RewardProgressRepository
        : null;
    return Scaffold(
      body: CosmicBackdrop(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 10, 14, 8),
              child: GlassPanel(
                padding: const EdgeInsets.fromLTRB(10, 9, 12, 11),
                borderRadius: BorderRadius.circular(20),
                child: Column(
                  children: [
                    Row(
                      children: [
                        PremiumCircleButton(
                          icon: Icons.arrow_back_rounded,
                          tooltip: l10n.back,
                          onPressed: () => Navigator.of(context).pop(),
                        ),
                        const SizedBox(width: 11),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                l10n.levels,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(context).textTheme.titleLarge,
                              ),
                              Text(
                                l10n.levelsCompletedProgress(
                                  completed.length,
                                  totalLevels,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: AppColors.textMuted,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                        _HeaderReward(
                          icon: Icons.star_rounded,
                          value: '${rewards?.totalStars ?? 0}',
                          color: const Color(0xFFFFC22B),
                        ),
                        const SizedBox(width: 6),
                        _HeaderReward(
                          icon: Icons.monetization_on_rounded,
                          value: '${rewards?.coins ?? 0}',
                          color: const Color(0xFFFF9D16),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: LinearProgressIndicator(
                        minHeight: 6,
                        value: completed.length / totalLevels,
                        backgroundColor: const Color(0xFF263148),
                        color: AppColors.cyan,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton(
                  tooltip: MaterialLocalizations.of(
                    context,
                  ).previousPageTooltip,
                  onPressed: _page == 0 ? null : () => _go(_page - 1),
                  icon: const Icon(Icons.chevron_left_rounded),
                ),
                SizedBox(
                  width: 150,
                  child: TextButton(
                    onPressed: () => _go(_currentPage),
                    child: Text(
                      '${_page * _perPage + 1}  –  ${((_page + 1) * _perPage).clamp(1, totalLevels)}',
                      textDirection: TextDirection.ltr,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w900,
                        fontSize: 18,
                      ),
                    ),
                  ),
                ),
                IconButton(
                  tooltip: MaterialLocalizations.of(context).nextPageTooltip,
                  onPressed: (_page + 1) * _perPage >= totalLevels
                      ? null
                      : () => _go(_page + 1),
                  icon: const Icon(Icons.chevron_right_rounded),
                ),
              ],
            ),
            Expanded(
              child: PageView.builder(
                controller: _pages,
                onPageChanged: (page) => setState(() => _page = page),
                itemCount: (totalLevels / _perPage).ceil(),
                itemBuilder: (context, page) => Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 530),
                    child: LayoutBuilder(
                      builder: (context, box) => GridView.builder(
                        key: PageStorageKey('chapter-$page'),
                        padding: const EdgeInsets.fromLTRB(14, 6, 14, 16),
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 4,
                          mainAxisSpacing: 10,
                          crossAxisSpacing: 9,
                          mainAxisExtent: ((box.maxHeight - 64) / 5).clamp(
                            76.0,
                            126.0,
                          ),
                        ),
                        itemCount: (totalLevels - page * _perPage).clamp(
                          0,
                          _perPage,
                        ),
                        itemBuilder: (context, index) {
                          final level = page * _perPage + index + 1;
                          final isUnlocked = level <= unlocked;
                          final isCompleted = completed.contains(level);
                          final best = progress.bestMovesFor(level);
                          final definition = CampaignLevels.byNumber(level);
                          return _LevelTile(
                            level: level,
                            isCurrent: level == unlocked,
                            isUnlocked: isUnlocked,
                            isCompleted: isCompleted,
                            playLabel: l10n.play,
                            stars: rewards != null
                                ? rewards.starsFor(level)
                                : !isCompleted
                                ? 0
                                : best != null && best <= definition.parMoves
                                ? 3
                                : 2,
                            mechanicIcon: definition.isBoss
                                ? Icons.local_fire_department_rounded
                                : definition.bombTubeId != null
                                ? Icons.timer_rounded
                                : definition.portalTubeA != null
                                ? Icons.sync_alt_rounded
                                : definition.valveTubeId != null
                                ? Icons.arrow_downward_rounded
                                : definition.movingEveryMoves > 0
                                ? Icons.swap_horiz_rounded
                                : definition.hasNarrowTube
                                ? Icons.compress_rounded
                                : definition.mixRecipes.isNotEmpty
                                ? Icons.science_rounded
                                : definition.heatedTubeId != null
                                ? Icons.local_fire_department_rounded
                                : definition.frozenTubeId != null
                                ? Icons.ac_unit_rounded
                                : definition.lockedTubeId != null
                                ? Icons.lock_rounded
                                : definition.hiddenTubeId != null
                                ? Icons.visibility_off_rounded
                                : null,
                            mechanicColor: definition.isBoss
                                ? AppColors.coral
                                : definition.bombTubeId != null
                                ? AppColors.coral
                                : definition.portalTubeA != null
                                ? AppColors.cyan
                                : definition.valveTubeId != null
                                ? const Color(0xFFFFC34A)
                                : definition.hasNarrowTube
                                ? const Color(0xFFFF8A5B)
                                : definition.mixRecipes.isNotEmpty
                                ? AppColors.mint
                                : definition.heatedTubeId != null
                                ? const Color(0xFFFF7A1A)
                                : AppColors.cyan,
                            onTap: isUnlocked ? () => _openLevel(level) : null,
                          );
                        },
                      ),
                    ),
                  ),
                ),
              ),
            ),
            PremiumBottomBar(
              activeIndex: 1,
              items: [
                PremiumBottomItem(
                  icon: Icons.home_rounded,
                  label: l10n.home,
                  onTap: () => Navigator.of(context).pop(),
                ),
                PremiumBottomItem(
                  icon: Icons.map_rounded,
                  label: l10n.levels,
                  onTap: () {},
                ),
                PremiumBottomItem(
                  icon: Icons.emoji_events_rounded,
                  label: l10n.achievements,
                  onTap: _showAchievements,
                ),
                PremiumBottomItem(
                  icon: Icons.settings_rounded,
                  label: l10n.settings,
                  onTap: () async {
                    await Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const SettingsScreen(),
                      ),
                    );
                    if (mounted) setState(() {});
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showAchievements() async {
    final progress = ref.read(progressRepositoryProvider);
    final rewards = progress is RewardProgressRepository
        ? progress as RewardProgressRepository
        : null;
    await showAchievementsDialog(
      context: context,
      progress: progress,
      rewards: rewards,
    );
  }
}

class _HeaderReward extends StatelessWidget {
  const _HeaderReward({
    required this.icon,
    required this.value,
    required this.color,
  });

  final IconData icon;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Icon(icon, color: color, size: 18),
      Text(
        value,
        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w900),
      ),
    ],
  );
}

class _LevelTile extends StatelessWidget {
  const _LevelTile({
    required this.level,
    required this.isCurrent,
    required this.isUnlocked,
    required this.isCompleted,
    required this.playLabel,
    required this.stars,
    required this.mechanicIcon,
    required this.mechanicColor,
    required this.onTap,
  });

  final int level;
  final bool isCurrent;
  final bool isUnlocked;
  final bool isCompleted;
  final String playLabel;
  final int stars;
  final IconData? mechanicIcon;
  final Color mechanicColor;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final accent = isCurrent
        ? AppColors.cyan
        : isCompleted
        ? const Color(0xFF969EFF)
        : Colors.white24;
    final l = context.l10n;
    return Semantics(
      button: true,
      enabled: isUnlocked,
      selected: isCurrent,
      label:
          '${l.levelNumber(level)} ${isUnlocked
              ? isCompleted
                    ? "$stars ★"
                    : playLabel
              : l.locked}',
      onTap: onTap,
      excludeSemantics: true,
      child: Material(
        color: Colors.transparent,
        child: Ink(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(21),
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: isCurrent
                  ? const [Color(0xFF087CA0), Color(0xFF0A416E)]
                  : isCompleted
                  ? const [Color(0xFF504FA1), Color(0xFF2F2F74)]
                  : const [Color(0xAB28285B), Color(0xAA171A47)],
            ),
            border: Border.all(color: accent, width: isCurrent ? 2 : 1),
            boxShadow: _currentGlow(),
          ),
          child: InkWell(
            key: ValueKey('level-$level'),
            onTap: onTap,
            borderRadius: BorderRadius.circular(21),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 5),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '$level',
                      style: TextStyle(
                        color: isUnlocked
                            ? Colors.white
                            : const Color(0xFFAEAED4),
                        fontSize: 24,
                        fontWeight: FontWeight.w900,
                        height: 1.1,
                      ),
                    ),
                    const SizedBox(height: 4),
                    if (isCompleted)
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: List.generate(
                          3,
                          (i) => Icon(
                            Icons.star_rounded,
                            size: 18,
                            color: i < stars
                                ? const Color(0xFFFFD051)
                                : Colors.white24,
                          ),
                        ),
                      )
                    else if (isUnlocked)
                      const Icon(
                        Icons.play_circle_fill_rounded,
                        color: AppColors.cyan,
                        size: 22,
                      )
                    else
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.lock_rounded,
                            color: Colors.white38,
                            size: 15,
                          ),
                          if (mechanicIcon != null) ...[
                            const SizedBox(width: 4),
                            Icon(
                              mechanicIcon,
                              color: mechanicColor.withValues(alpha: .8),
                              size: 15,
                            ),
                          ],
                        ],
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  List<BoxShadow>? _currentGlow() => isCurrent
      ? [const BoxShadow(color: Color(0x550CEAD8), blurRadius: 14)]
      : null;
}
