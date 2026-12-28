import 'dart:math' as math;
import 'dart:ui';

/// Proportions shared by the pour animation and `shaders/liquid_tube.frag`.
class TubeGeometry {
  const TubeGeometry(this.size);

  /// Height of the tube box relative to its width.
  static const aspect = 3.3;

  /// A tube holding less than the usual four units is shorter, not thinner, so
  /// one unit is the same amount of liquid everywhere on the board.
  factory TubeGeometry.forCapacity(double width, int capacity) {
    const span = aspect - .16 - .135;
    return TubeGeometry(
      Size(width, width * (aspect - span * (1 - math.min(capacity, 4) / 4))),
    );
  }

  final Size size;

  double get innerRadius => size.width * .345;
  double get mouthY => size.width * .16;
  double get floorY => size.height - size.width * .135;

  /// A full tube stops below the rim so its surface stays visible.
  double levelY(double units, int capacity) =>
      floorY - units / capacity * (floorY - mouthY) * .86;

  /// Angle at which liquid with its surface at [levelY] reaches the lip.
  double spillAngle(double levelY) =>
      math.atan((levelY - mouthY) / innerRadius);

  /// The rim point liquid runs over when tilting [direction] (1 = right).
  Offset lip(double direction) =>
      Offset(size.width / 2 + direction * innerRadius, mouthY);
}
