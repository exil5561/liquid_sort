import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../l10n/l10n_extensions.dart';
import '../../domain/game_state.dart';
import '../../domain/tube_model.dart';
import '../../domain/game_status.dart';
import '../../domain/puzzle_solver.dart';

/// Re-evaluate after each pour or undo. The first puzzle has only two
/// colors, so the bounded search stays small even with a spare tube.
String? guideTarget(GameState game, {required bool teaching}) {
  if (game.status != GameStatus.playing) return null;
  final selected = game.selectedTubeId;
  final hint = selected == null ? game.hintSourceId : game.hintDestinationId;
  if (hint != null) return hint;
  if (!teaching || game.currentLevel != 1) return null;
  if (selected == null) {
    return const PuzzleSolver(
      maxNodes: 500,
    ).solve(game.tubes)?.firstOrNull?.sourceTubeId;
  }
  final source = game.tubes.firstWhere((t) => t.id == selected);
  final matches = game.tubes.where(
    (t) => t.id != selected && !t.isFull && t.topColor == source.topColor,
  );
  final empty = game.tubes.where((t) => t.isEmpty);
  // Tapping the selected tube again cancels an unhelpful selection.
  return matches.firstOrNull?.id ??
      (source.isUniform ? null : empty.firstOrNull?.id) ??
      selected;
}

class GuideMessage extends StatelessWidget {
  const GuideMessage({
    super.key,
    required this.game,
    required this.target,
    required this.onClose,
  });
  final GameState game;
  final String? target;
  final VoidCallback onClose;
  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final to = game.tubes.where((t) => t.id == target).firstOrNull;
    final text = to == null
        ? l.guideGoal
        : game.selectedTubeId == null
        ? (game.moveCount == 0 ? l.guidePick : l.guideGoal)
        : to.id == game.selectedTubeId
        ? l.cancel
        : to.isEmpty
        ? l.guideEmpty
        : l.guideMatch;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      child: Row(
        children: [
          Image.asset(
            'assets/images/drop.png',
            width: 52,
            height: 52,
            cacheWidth: 180,
            excludeFromSemantics: true,
          ),
          const SizedBox(width: 4),
          Expanded(
            child: Semantics(
              liveRegion: true,
              child: Text(
                text,
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                  fontSize: 15,
                  height: 1.15,
                ),
              ),
            ),
          ),
          IconButton(
            tooltip: l.close,
            onPressed: onClose,
            icon: const Icon(Icons.close_rounded, size: 20),
          ),
        ],
      ),
    );
  }
}

class GuideHand extends StatefulWidget {
  const GuideHand({
    super.key,
    required this.position,
    required this.tube,
    required this.contents,
    required this.still,
  });
  final Offset position;
  final Size tube;
  final TubeModel contents;
  final bool still;

  @override
  State<GuideHand> createState() => _GuideHandState();
}

class _GuideHandState extends State<GuideHand>
    with SingleTickerProviderStateMixin {
  late final _tap = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1150),
  );

  @override
  void initState() {
    super.initState();
    if (!widget.still) _tap.repeat();
  }

  @override
  void didUpdateWidget(GuideHand oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.still) {
      _tap.stop();
    } else if (!_tap.isAnimating) {
      _tap.repeat();
    }
  }

  @override
  void dispose() {
    _tap.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Aim at the center of the topmost unit instead of the tube center.
    final fill = widget.contents.liquids.length;
    final y = fill == 0
        ? 0.46
        : 0.96 - 0.78 * (fill - .5) / widget.contents.capacity;
    final center =
        widget.position +
        Offset(widget.tube.width * .5, widget.tube.height * y);
    return Positioned(
      left: center.dx - 36,
      top: center.dy - 33,
      width: 72,
      height: 88,
      child: IgnorePointer(
        child: ExcludeSemantics(
          child: AnimatedBuilder(
            animation: _tap,
            builder: (context, _) {
              final pulse = widget.still ? 0.4 : _tap.value;
              final lift = widget.still
                  ? 0.0
                  : math.pow(math.sin(pulse * math.pi), 2) * 9;
              return Stack(
                alignment: Alignment.topCenter,
                clipBehavior: Clip.none,
                children: [
                  Positioned(
                    top: 23 - pulse * 19,
                    child: Container(
                      width: 26 + pulse * 38,
                      height: 26 + pulse * 38,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppColors.cyan.withValues(
                          alpha: .25 * (1 - pulse),
                        ),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 1 - pulse),
                          width: 2,
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    top: 29 - lift.toDouble(),
                    left: 13,
                    child: Transform.rotate(
                      angle: -.28,
                      child: const Icon(
                        Icons.touch_app_rounded,
                        size: 53,
                        color: Colors.white,
                        shadows: [
                          Shadow(
                            color: Color(0xFF0B1445),
                            blurRadius: 5,
                            offset: Offset(1, 3),
                          ),
                          Shadow(color: Colors.black87, blurRadius: 3),
                        ],
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
