import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../l10n/l10n_extensions.dart';
import '../../domain/game_move.dart';
import '../../domain/game_state.dart';
import '../widgets/guide.dart';
import '../../domain/pour_result.dart';
import '../../domain/tube_model.dart';
import '../widgets/glass_tube_widget.dart' show TubeCelebrationPainter;
import 'premium_pour.dart';
import 'tube_decor.dart';
import 'tube_geometry.dart';

/// 2.5D board: shader-lit glass, liquid that stays level and sloshes, and a
/// pour that runs over the lip. All tubes share one painter and one ticker, so
/// animating never rebuilds widgets.
class PremiumTubeBoard extends StatefulWidget {
  const PremiumTubeBoard({
    super.key,
    required this.program,
    required this.gameState,
    this.guideId,
    required this.pourAnimation,
    required this.shakeAnimation,
    required this.celebrationAnimation,
    required this.celebratingTubeId,
    required this.invalidTubeId,
    required this.bottomTubeCount,
    required this.pendingPour,
    required this.reducedMotion,
    required this.maxHeight,
    required this.onTubeTap,
    this.frozenTubeIds = const {},
    this.lockedTubeId,
    this.hiddenTubeId,
    this.heatedTubeId,
    this.portalTubeA,
    this.portalTubeB,
    this.valveTubeId,
    this.bombTubeId,
    this.bombRemaining,
    this.movingTubes = false,
    this.movingLayoutShift = 0,
  });

  final ui.FragmentProgram program;
  final GameState gameState;
  final String? guideId;
  final Animation<double> pourAnimation;
  final Animation<double> shakeAnimation;
  final Animation<double> celebrationAnimation;
  final String? celebratingTubeId;
  final String? invalidTubeId;
  final int bottomTubeCount;
  final PourResult? pendingPour;
  final bool reducedMotion;
  final double maxHeight;
  final ValueChanged<String> onTubeTap;
  final Set<String> frozenTubeIds;
  final String? lockedTubeId;
  final String? hiddenTubeId;
  final String? heatedTubeId;
  final String? portalTubeA;
  final String? portalTubeB;
  final String? valveTubeId;
  final String? bombTubeId;
  final int? bombRemaining;

  /// Whether the upper tubes change places, and by how many slots so far.
  final bool movingTubes;
  final int movingLayoutShift;

  @override
  State<PremiumTubeBoard> createState() => _PremiumTubeBoardState();
}

class _PremiumTubeBoardState extends State<PremiumTubeBoard>
    with SingleTickerProviderStateMixin {
  final _frame = _FrameNotifier();
  final Map<String, _TubeMotion> _motions = {};
  late final Ticker _ticker;
  Duration _lastTick = Duration.zero;
  double _time = 0;
  _BoardLayout? _layout;
  late int _shift = widget.movingLayoutShift;

  @override
  void initState() {
    super.initState();
    _ticker = createTicker(_tick);
    widget.pourAnimation.addListener(_onAnimation);
    widget.shakeAnimation.addListener(_onAnimation);
    widget.celebrationAnimation.addListener(_onAnimation);
    _syncTicker();
  }

  @override
  void didUpdateWidget(PremiumTubeBoard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.pourAnimation != widget.pourAnimation) {
      oldWidget.pourAnimation.removeListener(_onAnimation);
      widget.pourAnimation.addListener(_onAnimation);
    }
    if (oldWidget.shakeAnimation != widget.shakeAnimation) {
      oldWidget.shakeAnimation.removeListener(_onAnimation);
      widget.shakeAnimation.addListener(_onAnimation);
    }
    if (oldWidget.celebrationAnimation != widget.celebrationAnimation) {
      oldWidget.celebrationAnimation.removeListener(_onAnimation);
      widget.celebrationAnimation.addListener(_onAnimation);
    }
    if (oldWidget.gameState.currentLevel != widget.gameState.currentLevel) {
      for (final motion in _motions.values) {
        motion.dispose();
      }
      _motions.clear();
    }
    // The move counts as soon as the liquid lands; tubes that swap places wait
    // until the pouring tube is back on its shelf.
    if (widget.pendingPour == null) _shift = widget.movingLayoutShift;
    _syncTicker();
  }

  @override
  void dispose() {
    widget.pourAnimation.removeListener(_onAnimation);
    widget.shakeAnimation.removeListener(_onAnimation);
    widget.celebrationAnimation.removeListener(_onAnimation);
    _ticker.dispose();
    _frame.dispose();
    for (final motion in _motions.values) {
      motion.dispose();
    }
    super.dispose();
  }

  // With reduced motion there is no simulation; explicit animations still run.
  void _syncTicker() {
    if (widget.reducedMotion && _ticker.isActive) _ticker.stop();
    if (!widget.reducedMotion && !_ticker.isActive) {
      _lastTick = Duration.zero;
      _ticker.start();
    }
  }

  void _onAnimation() {
    if (widget.reducedMotion) _frame.notify();
  }

  void _tick(Duration elapsed) {
    final delta = (elapsed - _lastTick).inMicroseconds / 1e6;
    _lastTick = elapsed;
    // Long gaps (a paused app) must not explode the springs.
    final step = delta.clamp(0.0, 1 / 30);
    _time += step;
    final layout = _layout;
    if (layout != null && step > 0) {
      final tubes = widget.gameState.tubes;
      for (var index = 0; index < tubes.length; index++) {
        _motionFor(tubes[index].id).moveTo(layout.positions[index], step);
      }
      // Read the pour outside the loop; see [_BoardPainter.paint].
      final pour = _pourFor(layout);
      String? sourceId;
      String? fillingId;
      double? pourX;
      if (pour != null) {
        sourceId = pour.move.sourceTubeId;
        pourX = pour.pose.lip.dx;
        if (pour.pose.isStreaming) fillingId = tubes[pour.receiver].id;
      }
      for (final tube in tubes) {
        final motion = _motionFor(tube.id);
        motion.advance(
          step,
          width: layout.geometry.size.width,
          selected: widget.gameState.selectedTubeId == tube.id,
          carriedX: sourceId == tube.id
              ? pourX
              : motion.isSliding
              ? motion.place!.dx
              : null,
          frozen: widget.frozenTubeIds.contains(tube.id),
          locked: widget.lockedTubeId == tube.id,
          filling: fillingId == tube.id,
          shaking:
              widget.invalidTubeId == tube.id &&
              widget.shakeAnimation.value < 1,
        );
      }
    }
    _frame.notify();
  }

  _TubeMotion _motionFor(String id) => _motions.putIfAbsent(
    id,
    () => _TubeMotion(widget.program.fragmentShader(), id.hashCode % 97),
  );

  TubeGeometry _geometryOf(_BoardLayout layout, TubeModel tube) => tube.isNarrow
      ? TubeGeometry.forCapacity(layout.geometry.size.width, tube.capacity)
      : layout.geometry;

  /// Top left of the tube's box, which stands on the shelf of its cell.
  Offset _originOf(_BoardLayout layout, int index) {
    final tube = widget.gameState.tubes[index];
    final cell = layout.positions[index];
    final place = widget.reducedMotion ? cell : _motionFor(tube.id).place;
    return (place ?? cell) +
        Offset(
          0,
          layout.geometry.size.height - _geometryOf(layout, tube).size.height,
        );
  }

  _ActivePour? _pourFor(_BoardLayout layout) {
    final move = widget.pendingPour?.move;
    if (move == null) return null;
    final tubes = move.beforeTubes;
    final source = tubes.indexWhere((tube) => tube.id == move.sourceTubeId);
    final destination = tubes.indexWhere(
      (tube) => tube.id == move.destinationTubeId,
    );
    final exit = tubes.indexWhere((tube) => tube.id == move.portalExitTubeId);
    if (source < 0 || destination < 0) return null;
    return _ActivePour(
      move,
      source,
      destination,
      exit < 0 ? destination : exit,
      PremiumPour.at(
        widget.pourAnimation.value,
        geometry: _geometryOf(layout, tubes[source]),
        source: _originOf(layout, source),
        destination: _originOf(layout, destination),
        boardWidth: layout.width,
        unitsBefore: tubes[source].liquids.length.toDouble(),
        amount: move.amount,
        capacity: tubes[source].capacity,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pixelRatio = MediaQuery.devicePixelRatioOf(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        final tubes = widget.gameState.tubes;
        final layout = _layout = _BoardLayout.fit(
          width: constraints.maxWidth,
          maxHeight: widget.maxHeight,
          tubeCount: tubes.length,
          bottomCount:
              widget.bottomTubeCount + (widget.gameState.extraTubeUsed ? 1 : 0),
          shift: _shift,
        );
        final size = layout.geometry.size;
        return SizedBox(
          height: layout.height,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned.fill(
                child: RepaintBoundary(
                  child: CustomPaint(
                    painter: _BoardPainter(
                      state: this,
                      board: widget,
                      layout: layout,
                      pixelRatio: pixelRatio,
                    ),
                  ),
                ),
              ),
              for (var index = 0; index < tubes.length; index++)
                AnimatedPositioned(
                  key: ValueKey('position-${tubes[index].id}'),
                  duration: widget.reducedMotion
                      ? Duration.zero
                      : _TubeMotion.slideDuration,
                  curve: _TubeMotion.slideCurve,
                  left: layout.positions[index].dx,
                  top: layout.positions[index].dy,
                  width: size.width,
                  height: size.height,
                  child: Semantics(
                    button: true,
                    selected:
                        widget.gameState.selectedTubeId == tubes[index].id,
                    label: context.l10n.tubeSemantics(
                      '${index + 1}',
                      tubes[index].liquids.length,
                    ),
                    value: tubes[index].spokenContents(
                      context.l10n,
                      hideLowerLiquids: tubes[index].id == widget.hiddenTubeId,
                      locked: tubes[index].id == widget.lockedTubeId,
                      frozen: widget.frozenTubeIds.contains(tubes[index].id),
                    ),
                    child: GestureDetector(
                      key: ValueKey('tube-${tubes[index].id}'),
                      behavior: HitTestBehavior.opaque,
                      onTap: () => widget.onTubeTap(tubes[index].id),
                    ),
                  ),
                ),
              for (var i = 0; i < tubes.length; i++)
                if (tubes[i].id == widget.guideId)
                  GuideHand(
                    key: ValueKey('guide-${tubes[i].id}'),
                    position:
                        layout.positions[i] +
                        Offset(
                          0,
                          size.height -
                              _geometryOf(layout, tubes[i]).size.height,
                        ),
                    tube: _geometryOf(layout, tubes[i]).size,
                    contents: tubes[i],
                    still: widget.reducedMotion,
                  ),
            ],
          ),
        );
      },
    );
  }
}

class _FrameNotifier extends ChangeNotifier {
  void notify() => notifyListeners();
}

class _ActivePour {
  const _ActivePour(
    this.move,
    this.source,
    this.destination,
    this.receiver,
    this.pose,
  );
  final GameMove move;
  final int source;
  final int destination;

  /// The tube that fills up: the other end when pouring into a portal.
  final int receiver;
  final PremiumPour pose;

  bool get usesPortal => receiver != destination;
}

class _BoardLayout {
  const _BoardLayout({
    required this.width,
    required this.height,
    required this.geometry,
    required this.positions,
    required this.rows,
  });

  factory _BoardLayout.fit({
    required double width,
    required double maxHeight,
    required int tubeCount,
    required int bottomCount,
    int shift = 0,
  }) {
    final upper = tubeCount - bottomCount;
    final counts = [
      if (upper <= 7) upper else ...[(upper / 2).ceil(), upper ~/ 2],
      bottomCount,
    ];
    final columns = counts.reduce(math.max);
    const gap = 12.0;
    // Both margins and every row scale with the width, so height is linear.
    const topMargin = .35;
    const rowPitch = TubeGeometry.aspect + .52;
    final tubeWidth = math
        .min(
          (width - gap * (columns - 1)) / columns,
          maxHeight / (topMargin + counts.length * rowPitch),
        )
        .clamp(26.0, 70.0);
    final size = Size(tubeWidth, tubeWidth * TubeGeometry.aspect);
    final rowHeight = tubeWidth * rowPitch;
    final top = tubeWidth * topMargin;
    final spread = math.min(gap * 2.4, gap + tubeWidth * .2);
    final positions = <Offset>[];
    final rows = <Rect>[];
    for (var row = 0; row < counts.length; row++) {
      final count = counts[row];
      final room = count < 2
          ? 0.0
          : math.min(spread, (width - count * tubeWidth) / (count - 1));
      final rowWidth = count * tubeWidth + (count - 1) * room;
      final left = (width - rowWidth) / 2;
      final y = top + row * rowHeight;
      rows.add(Rect.fromLTWH(left, y, rowWidth, size.height));
      for (var column = 0; column < count; column++) {
        positions.add(Offset(left + column * (tubeWidth + room), y));
      }
    }
    if (shift > 0 && upper > 1) {
      final cells = positions.sublist(0, upper);
      for (var index = 0; index < upper; index++) {
        positions[index] = cells[(index + shift) % upper];
      }
    }
    return _BoardLayout(
      width: width,
      height: top + counts.length * rowHeight,
      geometry: TubeGeometry(size),
      positions: positions,
      rows: rows,
    );
  }

  final double width;
  final double height;
  final TubeGeometry geometry;
  final List<Offset> positions;
  final List<Rect> rows;
}

/// Damped springs behind the slosh, ripples and lift of one tube.
class _TubeMotion {
  _TubeMotion(this.shader, this.seed);

  final ui.FragmentShader shader;
  final int seed;
  double slope = 0;
  double ripple = 0;
  double lift = 0;
  double _slopeVelocity = 0;
  double _liftVelocity = 0;
  double? _carriedX;
  double _carriedVelocity = 0;

  /// 1 while frozen or locked, easing to 0 when released. Null until known.
  double? frost;
  double? lock;

  static const slideDuration = Duration(milliseconds: 420);
  static const slideCurve = Curves.easeInOutCubic;

  /// Drawn position of the cell; slides when the layout changes.
  Offset? place;
  Offset? _slideFrom;
  Offset? _slideTo;
  double _slide = 1;

  bool get isSliding => _slide < 1;

  void moveTo(Offset target, double dt) {
    if (place == null) {
      place = _slideTo = target;
      return;
    }
    if (_slideTo != target) {
      _slideFrom = place;
      _slideTo = target;
      _slide = 0;
    }
    if (!isSliding) return;
    _slide = math.min(1, _slide + dt * 1000 / slideDuration.inMilliseconds);
    place = Offset.lerp(_slideFrom, target, slideCurve.transform(_slide));
  }

  static double _release(double? value, bool active, double dt) {
    final target = active ? 1.0 : 0.0;
    if (value == null || active) return target;
    return math.max(target, value - dt * 2);
  }

  void dispose() => shader.dispose();

  void advance(
    double dt, {
    required double width,
    required bool selected,
    required double? carriedX,
    required bool filling,
    required bool shaking,
    required bool frozen,
    required bool locked,
  }) {
    frost = _release(frost, frozen, dt);
    lock = _release(lock, locked, dt);
    var push = 0.0;
    if (carriedX != null) {
      final previous = _carriedX ?? carriedX;
      final velocity = (carriedX - previous) / dt;
      final acceleration = (velocity - _carriedVelocity) / dt;
      push = -(acceleration * .006).clamp(-90.0, 90.0);
      _carriedVelocity = velocity;
      _carriedX = carriedX;
    } else {
      _carriedX = null;
      _carriedVelocity = 0;
    }
    if (shaking) push += math.sin(lift + slope * 40) * 60 + 30;

    // About 2.3 swings per second, settling in roughly a second.
    _slopeVelocity += (push - slope * 210 - _slopeVelocity * 4.2) * dt;
    slope = (slope + _slopeVelocity * dt).clamp(-.42, .42);

    final target = selected ? width * .24 : 0.0;
    final before = _liftVelocity;
    _liftVelocity += ((target - lift) * 420 - _liftVelocity * 26) * dt;
    lift += _liftVelocity * dt;
    ripple += (_liftVelocity - before).abs() * .012;

    if (filling) ripple += (width * .030 - ripple) * math.min(1, dt * 12);
    ripple = math.min(ripple * math.exp(-dt * 3.4), width * .05);
  }
}

class _Band {
  _Band(this.color, this.units);
  final Color color;
  double units;
}

class _BoardPainter extends CustomPainter {
  _BoardPainter({
    required this.state,
    required this.board,
    required this.layout,
    required this.pixelRatio,
  }) : super(repaint: state._frame);

  final _PremiumTubeBoardState state;
  final PremiumTubeBoard board;
  final _BoardLayout layout;
  final double pixelRatio;

  double get _width => layout.geometry.size.width;
  double get _time => board.reducedMotion ? 0 : state._time;

  @override
  void paint(Canvas canvas, Size size) {
    final pour = state._pourFor(layout);
    final tubes = board.gameState.tubes;

    for (final row in layout.rows) {
      _paintShelf(canvas, row);
      if (board.movingTubes && row != layout.rows.last) {
        TubeDecor.rail(canvas, row, _width, _time);
      }
    }
    // Without a pour, never enter a loop that reads one. The iOS release
    // compiler moves such reads ahead of the loop, past any null check inside
    // it, which crashed the app as soon as a level opened.
    if (pour == null) {
      for (var index = 0; index < tubes.length; index++) {
        _paintPool(canvas, index);
      }
      for (var index = 0; index < tubes.length; index++) {
        _paintTube(canvas, index, null);
      }
      return;
    }
    for (var index = 0; index < tubes.length; index++) {
      if (index != pour.source) _paintPool(canvas, index);
    }
    final streaming = pour.pose.isStreaming;
    for (var index = 0; index < tubes.length; index++) {
      if (index == pour.source) continue;
      final enters = streaming && index == pour.destination;
      final lands = streaming && index == pour.receiver;
      if (!enters && !lands) {
        _paintTube(canvas, index, pour);
        continue;
      }
      // The stream passes in front of the far rim and behind the near one. A
      // portal swallows it at the opening and lets it out of its twin's.
      final mouth =
          state._originOf(layout, index) +
          Offset(_width / 2, layout.geometry.mouthY);
      final start = enters ? pour.pose.lip + Offset(0, _width * .01) : mouth;
      final end = lands ? _impact(pour) : mouth;
      final stream = _streamPath(pour, start, end);
      final paint = _streamPaint(pour, end.dx);
      if (lands) {
        canvas.save();
        canvas.clipRect(Rect.fromLTRB(-200, mouth.dy, size.width + 200, 9999));
        canvas.drawPath(stream, paint);
        canvas.restore();
      }
      _paintTube(canvas, index, pour);
      if (enters) {
        canvas.save();
        canvas.clipRect(Rect.fromLTRB(-200, -9999, size.width + 200, mouth.dy));
        canvas.drawPath(stream, paint);
        canvas.restore();
      }
      if (lands) _paintSplash(canvas, pour);
    }
    _paintTube(canvas, pour.source, pour);
  }

  void _paintShelf(Canvas canvas, Rect row) {
    final y = row.bottom - _width * .10;
    final shelf = Rect.fromLTRB(
      row.left - _width * .30,
      y - _width * .09,
      row.right + _width * .30,
      y + _width * .19,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(shelf, Radius.circular(_width * .14)),
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0x3A86A8E8), Color(0x18405C94), Color(0x05203050)],
          stops: [0, .55, 1],
        ).createShader(shelf),
    );
    canvas.drawLine(
      Offset(shelf.left + _width * .14, shelf.bottom),
      Offset(shelf.right - _width * .14, shelf.bottom),
      Paint()
        ..strokeWidth = 1
        ..shader = const LinearGradient(
          colors: [Color(0x00A8C8FF), Color(0x80A8C8FF), Color(0x00A8C8FF)],
        ).createShader(shelf),
    );
  }

  /// Coloured light and contact shadow the tube casts on the shelf.
  void _paintPool(Canvas canvas, int index) {
    final tube = board.gameState.tubes[index];
    final light = tube.id == board.heatedTubeId
        ? TubeDecor.heat
        : _portalColor(tube) ?? tube.topColor?.color;
    final centre =
        state._originOf(layout, index) +
        Offset(
          _width / 2,
          state._geometryOf(layout, tube).size.height - _width * .08,
        );
    canvas.save();
    canvas.translate(centre.dx, centre.dy);
    canvas.scale(1, .26);
    void oval(double radius, Color color) => canvas.drawCircle(
      Offset.zero,
      radius,
      Paint()
        ..shader = ui.Gradient.radial(Offset.zero, radius, [
          color,
          color.withValues(alpha: 0),
        ]),
    );
    if (light != null) oval(_width * .74, light.withValues(alpha: .55));
    oval(_width * .40, const Color(0x99020510));
    canvas.restore();
  }

  Color? _portalColor(TubeModel tube) => tube.id == board.portalTubeA
      ? AppColors.cyan
      : tube.id == board.portalTubeB
      ? AppColors.violet
      : null;

  // Two shades, so secret units of one tube stay countable.
  static Color _secret(int unit) =>
      unit.isEven ? const Color(0xFF2C3A68) : const Color(0xFF3A4A80);

  List<_Band> _bandsFor(int index, TubeModel tube, _ActivePour? pour) {
    // In a hidden tube only the top unit shows its colour.
    final hides = tube.id == board.hiddenTubeId;
    final bands = <_Band>[];
    void add(Color color, double units) {
      if (units <= .0005) return;
      if (bands.isNotEmpty && bands.last.color == color) {
        bands.last.units += units;
      } else {
        bands.add(_Band(color, units));
      }
    }

    if (pour == null || (index != pour.source && index != pour.receiver)) {
      for (var unit = 0; unit < tube.liquids.length; unit++) {
        final secret = hides && unit < tube.liquids.length - 1;
        add(secret ? _secret(unit) : tube.liquids[unit].color, 1);
      }
      return bands;
    }
    // The state commits mid-animation, so always draw from the earlier board.
    final before = pour.move.beforeTubes[index].liquids;
    final amount = pour.move.amount;
    final share = pour.pose.transferred;
    final moved = amount * share;
    if (index == pour.source) {
      final left = before.length - moved;
      for (var unit = 0; unit < before.length; unit++) {
        var color = before[unit].color;
        if (hides && unit < before.length - 1) {
          // Leaving units show at once, the next one as it is uncovered.
          final shown = unit >= before.length - amount
              ? math.min(1.0, share * 6)
              : unit == before.length - amount - 1
              ? share
              : 0.0;
          color = Color.lerp(_secret(unit), color, shown)!;
        }
        add(color, (left - unit).clamp(0.0, 1.0));
      }
      return bands;
    }
    // Covered units of a hidden tube turn secret again.
    Color cover(int unit, Color color, {required bool wasSecret}) {
      if (!hides || unit == before.length + amount - 1) return color;
      return Color.lerp(color, _secret(unit), wasSecret ? 1 : share)!;
    }

    final mixed = pour.move.mixedColor?.color;
    Color blend(Color color) => mixed == null
        ? color
        : Color.lerp(color, mixed, pour.pose.transferred)!;
    for (var unit = 0; unit < before.length; unit++) {
      final mixes = mixed != null && unit >= before.length - amount;
      final color = mixes ? blend(before[unit].color) : before[unit].color;
      add(cover(unit, color, wasSecret: unit < before.length - 1), 1);
    }
    // A heater burns everything it receives.
    if (pour.move.evaporated) return bands;
    for (var unit = 0; unit < amount; unit++) {
      add(
        cover(
          before.length + unit,
          blend(pour.move.color.color),
          wasSecret: false,
        ),
        (moved - unit).clamp(0.0, 1.0),
      );
    }
    return bands;
  }

  void _paintTube(Canvas canvas, int index, _ActivePour? pour) {
    final tube = board.gameState.tubes[index];
    final motion = state._motionFor(tube.id);
    final isSource = index == pour?.source;
    final bands = _bandsFor(index, tube, pour);
    final geometry = state._geometryOf(layout, tube);
    final still = board.reducedMotion;
    final completed = !isSource && index != pour?.receiver && tube.isCompleted;

    canvas.save();
    var tilt = 0.0;
    if (isSource) {
      final pose = pour!.pose;
      final lip = geometry.lip(pose.direction);
      tilt = pose.tilt;
      canvas.translate(pose.lip.dx, pose.lip.dy - motion.lift);
      canvas.rotate(tilt);
      canvas.translate(-lip.dx, -lip.dy);
    } else {
      final origin = state._originOf(layout, index);
      final shake = board.invalidTubeId == tube.id
          ? math.sin(board.shakeAnimation.value * math.pi * 5) *
                (1 - board.shakeAnimation.value) *
                (still ? 3 : 8)
          : 0.0;
      final lift = still
          ? (board.gameState.selectedTubeId == tube.id ? _width * .24 : 0.0)
          : motion.lift;
      canvas.translate(origin.dx + shake, origin.dy - lift);
      if (board.celebratingTubeId == tube.id) {
        final pulse =
            1 + math.sin(board.celebrationAnimation.value * math.pi) * .06;
        canvas.translate(_width / 2, geometry.size.height);
        canvas.scale(pulse);
        canvas.translate(-_width / 2, -geometry.size.height);
      }
    }

    final (halo, strength) = _haloFor(tube, completed);
    final shader = motion.shader;
    var slot = 0;
    void put(double value) => shader.setFloat(slot++, value);
    put(geometry.size.width);
    put(geometry.size.height);
    put(tilt);
    put(still ? 0 : motion.slope);
    put(still ? 0 : motion.ripple);
    put(still ? 0 : state._time);
    put(1 / pixelRatio);
    var units = 0.0;
    var color = const Color(0xFF000000);
    var level = 0.0;
    for (var band = 0; band < 4; band++) {
      if (band < bands.length) {
        units += bands[band].units;
        color = bands[band].color;
        level = geometry.levelY(units, tube.capacity);
      }
      put(color.r);
      put(color.g);
      put(color.b);
      put(level);
    }
    put(halo.r);
    put(halo.g);
    put(halo.b);
    put(strength);
    canvas.drawRect(
      // The box alone holds the glass; only a halo needs the wider area.
      (Offset.zero & geometry.size).inflate(strength > 0 ? _width * .34 : 1),
      Paint()..shader = shader,
    );
    if (!still && units > 0 && !isSource) {
      _paintBubbles(canvas, geometry, motion.seed, level);
    }
    _paintMechanics(canvas, index, tube, pour, tilt, units > 0 ? level : null);

    if (completed) _paintSeal(canvas);
    final hint = board.gameState;
    if (hint.hintSourceId == tube.id || hint.hintDestinationId == tube.id) {
      _paintHint(canvas, up: hint.hintSourceId == tube.id);
    }
    if (board.celebratingTubeId == tube.id &&
        board.celebrationAnimation.value > 0 &&
        board.celebrationAnimation.value < 1) {
      canvas.translate(-_width * .65, -_width * .65);
      TubeCelebrationPainter(
        progress: board.celebrationAnimation.value,
        color: tube.topColor?.color ?? AppColors.mint,
      ).paint(canvas, Size(_width * 2.3, geometry.size.height + _width * 1.25));
    }
    canvas.restore();
  }

  void _paintMechanics(
    Canvas canvas,
    int index,
    TubeModel tube,
    _ActivePour? pour,
    double tilt,
    double? surfaceY,
  ) {
    final decor = TubeDecor(canvas, state._geometryOf(layout, tube), _time);
    final motion = state._motionFor(tube.id);
    // The marks belong to resting liquid, so they go once the tube leans.
    if (tube.id == board.hiddenTubeId && tilt.abs() < .12) {
      final shown = index == pour?.source || index == pour?.receiver
          ? pour!.move.beforeTubes[index]
          : tube;
      for (var unit = 0; unit < shown.liquids.length - 1; unit++) {
        decor.question(unit, tube.capacity);
      }
    }
    if (tube.id == board.heatedTubeId) {
      decor.heater();
      final burning =
          index == pour?.receiver && pour!.move.evaporated && _time > 0;
      if (burning) {
        final progress = board.pourAnimation.value;
        decor.steam(
          math.min(
            ((progress - .36) * 8).clamp(0.0, 1.0),
            ((1 - progress) * 5).clamp(0.0, 1.0),
          ),
        );
      }
    }
    if (_portalColor(tube) case final color?) decor.portal(color, surfaceY);
    if (tube.id == board.valveTubeId) decor.valve();
    if (tube.isNarrow) decor.capacityTag(tube.capacity);

    double release(double? value, bool active) =>
        board.reducedMotion || value == null ? (active ? 1 : 0) : value;
    final frost = release(motion.frost, board.frozenTubeIds.contains(tube.id));
    if (frost > 0) decor.ice(frost);
    final lock = release(motion.lock, board.lockedTubeId == tube.id);
    if (lock > 0) decor.lock(lock);
    if (_showsBomb(tube)) decor.bomb(board.bombRemaining!);
  }

  /// Completing the tube defuses it, so the counter would only mislead.
  bool _showsBomb(TubeModel tube) =>
      tube.id == board.bombTubeId &&
      board.bombRemaining != null &&
      !tube.isCompleted;

  void _paintBubbles(
    Canvas canvas,
    TubeGeometry geometry,
    int seed,
    double level,
  ) {
    final bottom = geometry.floorY - _width * .06;
    final span = bottom - level;
    if (span < _width * .2) return;
    final random = math.Random(seed);
    final paint = Paint()..style = PaintingStyle.stroke;
    for (var bubble = 0; bubble < 3; bubble++) {
      final speed = _width * (.10 + .10 * random.nextDouble());
      final rise = (random.nextDouble() + state._time * speed / span) % 1;
      final sway = math.sin(state._time * 2 + bubble * 2.1 + seed) * .012;
      final x = .5 + (random.nextDouble() - .5) * .44 + sway;
      final radius = _width * (.014 + .018 * random.nextDouble());
      final fade = math.min(1.0, math.min(rise, 1 - rise) * 8);
      canvas.drawCircle(
        Offset(_width * x, bottom - rise * span),
        radius,
        paint
          ..strokeWidth = radius * .5
          ..color = Colors.white.withValues(alpha: .34 * fade),
      );
    }
  }

  (Color, double) _haloFor(TubeModel tube, bool completed) {
    final game = board.gameState;
    if (board.invalidTubeId == tube.id && board.shakeAnimation.value < 1) {
      return (AppColors.coral, 1);
    }
    if (game.selectedTubeId == tube.id) return (AppColors.cyan, 1);
    if (game.hintSourceId == tube.id) return (AppColors.coral, .9);
    if (game.hintDestinationId == tube.id) return (AppColors.mint, .9);
    if (completed) return (tube.topColor!.style.completedGlow, .75);
    if (_showsBomb(tube)) {
      final beat = board.bombRemaining! <= 3 ? .25 * math.sin(_time * 9) : 0.0;
      return (AppColors.coral, .65 + beat);
    }
    if (tube.id == board.heatedTubeId) return (TubeDecor.heat, .75);
    if (_portalColor(tube) case final color?) return (color, .6);
    return (AppColors.cyan, 0);
  }

  void _paintSeal(Canvas canvas) {
    final centre = Offset(_width * .90, layout.geometry.mouthY);
    final radius = _width * .17;
    canvas.drawCircle(centre, radius, Paint()..color = AppColors.mint);
    canvas.drawCircle(
      centre,
      radius,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4
        ..color = Colors.white,
    );
    canvas.drawPath(
      Path()
        ..moveTo(centre.dx - radius * .45, centre.dy + radius * .02)
        ..lineTo(centre.dx - radius * .10, centre.dy + radius * .38)
        ..lineTo(centre.dx + radius * .48, centre.dy - radius * .34),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = radius * .26
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..color = const Color(0xFF07372B),
    );
  }

  void _paintHint(Canvas canvas, {required bool up}) {
    final centre = Offset(_width / 2, -_width * .16);
    final size = _width * .15;
    final sign = up ? -1.0 : 1.0;
    canvas.drawPath(
      Path()
        ..moveTo(centre.dx - size, centre.dy - sign * size * .5)
        ..lineTo(centre.dx, centre.dy + sign * size * .5)
        ..lineTo(centre.dx + size, centre.dy - sign * size * .5),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.4
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..color = up ? AppColors.coral : AppColors.mint,
    );
  }

  /// Where the falling liquid meets the liquid already in the tube.
  Offset _impact(_ActivePour pour) {
    final tube = pour.move.beforeTubes[pour.receiver];
    final units =
        tube.liquids.length +
        (pour.move.evaporated ? 0.0 : pour.move.amount * pour.pose.transferred);
    return state._originOf(layout, pour.receiver) +
        Offset(
          _width / 2,
          state._geometryOf(layout, tube).levelY(units, tube.capacity),
        );
  }

  Path _streamPath(_ActivePour pour, Offset start, Offset end) {
    final pose = pour.pose;
    const steps = 14;
    final left = <Offset>[];
    final right = <Offset>[];
    for (var step = 0; step <= steps; step++) {
      final s =
          pose.streamTail + (pose.streamHead - pose.streamTail) * step / steps;
      // Constant sideways speed with accelerating fall gives the arc, and the
      // stream thins as it speeds up.
      final x =
          ui.lerpDouble(start.dx, end.dx, math.sqrt(s))! +
          (board.reducedMotion
              ? 0
              : math.sin(state._time * 17 - s * 9) * _width * .008 * s);
      final y = ui.lerpDouble(start.dy, end.dy, s)!;
      var half = _width * (.075 - .032 * math.sqrt(s));
      if (step == 0 && pose.streamTail > 0) half *= .35;
      if (step == steps && pose.streamHead < 1) half *= .6;
      left.add(Offset(x - half, y));
      right.add(Offset(x + half, y));
    }
    return Path()..addPolygon([...left, ...right.reversed], true);
  }

  Paint _streamPaint(_ActivePour pour, double centre) {
    final style = pour.move.color.style;
    return Paint()
      ..isAntiAlias = true
      ..shader = ui.Gradient.linear(
        Offset(centre - _width * .10, 0),
        Offset(centre + _width * .10, 0),
        [style.dark, style.highlight, style.base, style.dark],
        const [0, .38, .62, 1],
      );
  }

  void _paintSplash(Canvas canvas, _ActivePour pour) {
    if (board.reducedMotion || pour.pose.streamHead < 1) return;
    final impact = _impact(pour);
    final style = pour.move.color.style;
    final fade = 1 - pour.pose.streamTail;
    for (var drop = 0; drop < 7; drop++) {
      final phase = (state._time * (2.1 + drop % 3 * .35) + drop * .37) % 1;
      final side = drop.isEven ? 1.0 : -1.0;
      final reach = _width * (.08 + .028 * (drop % 4));
      final height = _width * (.16 + .06 * (drop % 3));
      canvas.drawCircle(
        impact +
            Offset(side * reach * phase, -4 * height * phase * (1 - phase)),
        _width * .020 * (1 - phase * .5),
        Paint()..color = style.highlight.withValues(alpha: .85 * fade),
      );
    }
    canvas.drawOval(
      Rect.fromCenter(
        center: impact,
        width: _width * .30,
        height: _width * .07,
      ),
      Paint()..color = Colors.white.withValues(alpha: .30 * fade),
    );
  }

  @override
  bool shouldRepaint(_BoardPainter oldDelegate) => true;
}
