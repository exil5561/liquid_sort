import 'dart:math' as math;
import 'package:flutter/animation.dart';

import 'tube_geometry.dart';

/// Pose of the pouring tube at one instant of the pour.
class PremiumPour {
  const PremiumPour({
    required this.direction,
    required this.lip,
    required this.tilt,
    required this.transferred,
    required this.streamHead,
    required this.streamTail,
  });

  /// Share of the pour at which the game state should commit.
  static const commitAt = .72;

  /// 1 when the tube tips to the right, -1 to the left.
  final double direction;

  /// Board position of the pouring lip, the point the tube turns around.
  final Offset lip;
  final double tilt;

  /// 0 to 1 share of the liquid that has changed tubes.
  final double transferred;

  /// Falling stream extent, 0 at the lip and 1 at the liquid below.
  final double streamHead;
  final double streamTail;

  bool get isStreaming => streamHead > streamTail;

  static PremiumPour at(
    double progress, {
    required TubeGeometry geometry,
    required Offset source,
    required Offset destination,
    required double boardWidth,
    required double unitsBefore,
    required int amount,
    required int capacity,
  }) {
    // Lean the body to the side it came from, unless it would leave the board.
    final centre = destination.dx + geometry.size.width / 2;
    final reach = geometry.size.height * .98;
    var direction = source.dx <= destination.dx ? 1.0 : -1.0;
    if (direction > 0 && centre < reach) direction = -1;
    if (direction < 0 && boardWidth - centre < reach) {
      direction = centre >= boardWidth / 2 ? 1 : -1;
    }

    final transferred = _ease(progress, .36, .72, Curves.easeInOutSine);
    final travel = math.min(
      _ease(progress, 0, .32, Curves.easeInOutCubic),
      1 - _ease(progress, .76, 1, Curves.easeInOutCubic),
    );
    final tip = math.min(
      _ease(progress, .10, .36, Curves.easeInOutCubic),
      1 - _ease(progress, .72, .94, Curves.easeInOutCubic),
    );
    final level = geometry.levelY(unitsBefore - amount * transferred, capacity);
    final rest = source + geometry.lip(direction);
    final target =
        destination +
        Offset(
          geometry.size.width * (.5 - direction * .10),
          geometry.mouthY - geometry.size.width * .30,
        );
    return PremiumPour(
      direction: direction,
      lip:
          Offset.lerp(rest, target, travel)! -
          Offset(0, math.sin(travel * math.pi) * geometry.size.width * .30),
      tilt: direction * (geometry.spillAngle(level) + .02) * tip,
      transferred: transferred,
      streamHead: _ease(progress, .34, .42, Curves.easeIn),
      streamTail: _ease(progress, .70, .78, Curves.easeIn),
    );
  }

  static double _ease(double value, double begin, double end, Curve curve) {
    if (value <= begin) return 0;
    if (value >= end) return 1;
    return curve.transform((value - begin) / (end - begin));
  }
}
