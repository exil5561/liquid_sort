import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';
import 'tube_geometry.dart';

/// Draws the special-tube parts of the 2.5D board in the tube's own
/// coordinates. Everything is plain gradients and paths: blurs and layers are
/// too slow to repaint every frame on mid-range phones.
class TubeDecor {
  const TubeDecor(this.canvas, this.geometry, this.time);

  final Canvas canvas;
  final TubeGeometry geometry;

  /// Seconds; constant when motion is reduced.
  final double time;

  static const heat = Color(0xFFFF7A1A);
  static const _brass = Color(0xFFFFD166);
  static const _brassDark = Color(0xFF5A3600);
  static const _copper = Color(0xFFFF8A5B);

  double get _w => geometry.size.width;
  double get _h => geometry.size.height;
  Offset get _mouth => Offset(_w / 2, geometry.mouthY);

  RRect get _body => RRect.fromRectAndCorners(
    Rect.fromLTRB(_w * .10, geometry.mouthY, _w * .90, _h - _w * .08),
    bottomLeft: Radius.circular(_w * .40),
    bottomRight: Radius.circular(_w * .40),
  );

  static Color _fade(Color color, double alpha) =>
      color.withValues(alpha: color.a * alpha);

  static Paint _stroke(Color color, double width) => Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = width
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round
    ..color = color;

  /// An ellipse seen from the board's viewpoint.
  Rect _ring(Offset centre, double radius) => Rect.fromCenter(
    center: centre,
    width: radius * 2,
    height: radius * 2 * .17,
  );

  // ---------------------------------------------------------------- heater

  void heater() {
    final body = _body;
    canvas.drawRRect(
      body,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.bottomCenter,
          end: Alignment.topCenter,
          colors: [Color(0xB3FF3D00), Color(0x55FF9A1F), Color(0x00FF9A1F)],
          stops: [0, .40, .80],
        ).createShader(body.outerRect),
    );
    final floor = geometry.floorY - _w * .04;
    for (final (x, size, phase) in const [
      (.35, .62, .0),
      (.65, .56, 2.1),
      (.50, .92, 4.0),
    ]) {
      final flicker = 1 + math.sin(time * 9 + phase) * .10;
      _flame(Offset(_w * x, floor), _w * size * flicker, time * 5 + phase);
    }
    for (var ember = 0; ember < 4; ember++) {
      final rise = (time * (.35 + ember * .07) + ember * .27) % 1;
      canvas.drawCircle(
        Offset(
          _w * (.5 + math.sin(time * 2 + ember * 2.4) * .16),
          floor - _w * .5 - rise * _h * .45,
        ),
        _w * .018,
        Paint()..color = _brass.withValues(alpha: .9 * (1 - rise)),
      );
    }
  }

  void _flame(Offset base, double height, double phase) {
    final half = height * .27;
    final lean = math.sin(phase) * half * .45;
    Path tongue(double scale) => Path()
      ..moveTo(base.dx, base.dy)
      ..cubicTo(
        base.dx - half * 1.7 * scale,
        base.dy - height * .10 * scale,
        base.dx - half * .7 * scale,
        base.dy - height * .55 * scale,
        base.dx + lean * scale,
        base.dy - height * scale,
      )
      ..cubicTo(
        base.dx + half * .8 * scale,
        base.dy - height * .55 * scale,
        base.dx + half * 1.7 * scale,
        base.dy - height * .10 * scale,
        base.dx,
        base.dy,
      );
    canvas.drawPath(tongue(1), Paint()..color = const Color(0xCCFF5A14));
    canvas.drawPath(tongue(.68), Paint()..color = const Color(0xE6FFA62B));
    canvas.drawPath(tongue(.38), Paint()..color = const Color(0xF2FFF0B0));
  }

  /// Vapour leaving the heater while it burns liquid off.
  void steam(double strength) {
    for (var puff = 0; puff < 7; puff++) {
      final rise = (time * .9 + puff / 7) % 1;
      canvas.drawCircle(
        _mouth +
            Offset(
              math.sin(puff * 2.3 + rise * 4) * _w * .20,
              _w * .10 - rise * _w * .95,
            ),
        _w * (.07 + .12 * rise),
        Paint()
          ..color = const Color(
            0xFFE8F0FF,
          ).withValues(alpha: .30 * strength * (1 - rise)),
      );
    }
  }

  // ---------------------------------------------------------------- portal

  /// [surfaceY] is the liquid's surface, or null in an empty tube.
  void portal(Color color, double? surfaceY) {
    // The light must never tint the liquid: players match by colour.
    final body = _body.outerRect;
    final light = Rect.fromLTRB(
      body.left,
      body.top,
      body.right,
      surfaceY == null ? body.bottom : surfaceY - _w * .06,
    );
    if (light.height > 0) {
      canvas.drawRRect(
        surfaceY == null ? _body : RRect.fromRectAndRadius(light, Radius.zero),
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              color.withValues(alpha: .50),
              color.withValues(alpha: .05),
              color.withValues(alpha: surfaceY == null ? .28 : 0),
            ],
            stops: const [0, .45, 1],
          ).createShader(light),
      );
    }
    if (surfaceY == null) {
      canvas.drawOval(
        _ring(Offset(_w / 2, geometry.floorY - _w * .12), _w * .28),
        _stroke(color.withValues(alpha: .85), _w * .035),
      );
    }

    final disc = _ring(_mouth, _w * .37);
    canvas.drawOval(
      disc,
      Paint()
        ..shader = ui.Gradient.linear(
          disc.centerLeft,
          disc.centerRight,
          [color, const Color(0xFF070B1E), color],
          const [0, .5, 1],
        ),
    );
    final bright = Color.lerp(color, Colors.white, .65)!;
    for (var arm = 0; arm < 3; arm++) {
      canvas.drawArc(
        _ring(_mouth, _w * (.33 - arm * .09)),
        time * (2.6 + arm) + arm * 2.1,
        2.2,
        false,
        _stroke(bright.withValues(alpha: .95 - arm * .2), _w * .028),
      );
    }
    canvas.drawOval(_ring(_mouth, _w * .44), _stroke(color, _w * .05));
  }

  // ----------------------------------------------------------------- valve

  /// Brass one-way collar. It sits in the gap above a full tube's liquid.
  void valve() {
    final left = _w * .07;
    final right = _w * .93;
    final top = _w * .24;
    final bottom = _w * .47;
    final sag = _w * .15;
    final collar = Path()
      ..moveTo(left, top)
      ..quadraticBezierTo(_w / 2, top + sag, right, top)
      ..lineTo(right, bottom)
      ..quadraticBezierTo(_w / 2, bottom + sag, left, bottom)
      ..close();
    canvas.drawPath(
      collar,
      Paint()
        ..shader = ui.Gradient.linear(
          Offset(left, 0),
          Offset(right, 0),
          const [
            Color(0xFF7A4B00),
            Color(0xFFFFE7A3),
            Color(0xFFD9962A),
            Color(0xFF6B4100),
          ],
          const [0, .28, .60, 1],
        ),
    );
    canvas.drawPath(collar, _stroke(const Color(0xCCFFE9B0), _w * .018));

    final centre = Offset(_w / 2, _w * .43);
    canvas.drawCircle(centre, _w * .205, Paint()..color = _brassDark);
    canvas.drawCircle(centre, _w * .205, _stroke(_brass, _w * .03));
    final arrow = Path()
      ..moveTo(centre.dx, centre.dy - _w * .11)
      ..lineTo(centre.dx, centre.dy + _w * .10)
      ..moveTo(centre.dx - _w * .085, centre.dy + _w * .02)
      ..lineTo(centre.dx, centre.dy + _w * .11)
      ..lineTo(centre.dx + _w * .085, centre.dy + _w * .02);
    canvas.drawPath(arrow, _stroke(_brass, _w * .05));
  }

  // ------------------------------------------------------------------- ice

  /// [amount] goes from 1 (frozen) to 0 (thawed).
  void ice(double amount) {
    final body = _body.outerRect;
    canvas.drawRRect(
      _body,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            _fade(const Color(0xB8C9F5FF), amount),
            _fade(const Color(0x7A5FB4F0), amount),
            _fade(const Color(0xC4E6FBFF), amount),
          ],
        ).createShader(body),
    );
    final facet = _stroke(_fade(const Color(0xB3FFFFFF), amount), _w * .016);
    for (final points in const [
      [(.14, .30), (.34, .38), (.28, .52), (.46, .60)],
      [(.88, .26), (.66, .33), (.74, .45)],
      [(.12, .72), (.32, .69), (.42, .80), (.66, .77), (.84, .84)],
    ]) {
      final crack = Path()..moveTo(_w * points.first.$1, _h * points.first.$2);
      for (final (x, y) in points.skip(1)) {
        crack.lineTo(_w * x, _h * y);
      }
      canvas.drawPath(crack, facet);
    }

    // Snow on the lip with icicles hanging from it.
    final snow = Paint()..color = _fade(const Color(0xFFF2FCFF), amount);
    final icicles = Path();
    for (final (x, length) in const [
      (.13, .30),
      (.29, .17),
      (.46, .26),
      (.63, .15),
      (.80, .34),
    ]) {
      final across = (x + .035 - .5) / .5;
      final y = geometry.mouthY + _w * .07 * math.sqrt(1 - across * across);
      icicles
        ..moveTo(_w * x, y)
        ..lineTo(_w * (x + .035), y + _w * length * amount)
        ..lineTo(_w * (x + .07), y)
        ..close();
    }
    canvas.drawPath(icicles, snow);
    canvas.drawArc(
      _ring(_mouth, _w * .43),
      -.15,
      math.pi + .3,
      false,
      _stroke(snow.color, _w * .085),
    );
    _snowflake(Offset(_w / 2, _h * .52), _w * .23, amount);
  }

  void _snowflake(Offset centre, double radius, double alpha) {
    final flake = Path();
    void line(Offset from, Offset to) => flake
      ..moveTo(from.dx, from.dy)
      ..lineTo(to.dx, to.dy);
    for (var arm = 0; arm < 6; arm++) {
      final angle = arm * math.pi / 3 + math.pi / 6;
      line(centre, centre + Offset.fromDirection(angle, radius));
      final knee = centre + Offset.fromDirection(angle, radius * .58);
      for (final side in const [-.8, .8]) {
        line(knee, knee + Offset.fromDirection(angle + side, radius * .34));
      }
    }
    // A dark edge keeps it readable over pale ice and bright liquid.
    canvas.drawPath(
      flake,
      _stroke(_fade(const Color(0x99204A78), alpha), _w * .085),
    );
    canvas.drawPath(flake, _stroke(_fade(Colors.white, alpha), _w * .04));
  }

  // ------------------------------------------------------------------ lock

  /// [amount] goes from 1 (locked) to 0 (open).
  void lock(double amount) {
    canvas.drawRRect(
      _body,
      Paint()..color = _fade(const Color(0x9903091C), amount),
    );
    final centre = Offset(_w / 2, _h * .52);
    final strap = Path()
      ..moveTo(_w * .09, centre.dy - _w * .10)
      ..quadraticBezierTo(
        _w / 2,
        centre.dy + _w * .05,
        _w * .91,
        centre.dy - _w * .10,
      )
      ..lineTo(_w * .91, centre.dy + _w * .06)
      ..quadraticBezierTo(
        _w / 2,
        centre.dy + _w * .21,
        _w * .09,
        centre.dy + _w * .06,
      )
      ..close();
    canvas.drawPath(
      strap,
      Paint()
        ..shader = ui.Gradient.linear(
          Offset(_w * .09, 0),
          Offset(_w * .91, 0),
          [
            _fade(const Color(0xFF39445E), amount),
            _fade(const Color(0xFFB9C6E2), amount),
            _fade(const Color(0xFF2A3349), amount),
          ],
          const [0, .3, 1],
        ),
    );

    // The shackle swings up as the lock opens.
    final lift = (1 - amount) * _w * .10;
    final plate = Rect.fromCenter(
      center: centre + Offset(0, _w * .08),
      width: _w * .46,
      height: _w * .37,
    );
    final shackle = Path()
      ..moveTo(centre.dx - _w * .135, plate.top + _w * .03)
      ..lineTo(centre.dx - _w * .135, plate.top - _w * .08 - lift)
      ..arcToPoint(
        Offset(centre.dx + _w * .135, plate.top - _w * .08 - lift),
        radius: Radius.circular(_w * .135),
      )
      ..lineTo(centre.dx + _w * .135, plate.top + _w * .03 - lift * 1.6);
    canvas.drawPath(
      shackle,
      _stroke(_fade(const Color(0xFF55627F), amount), _w * .095),
    );
    canvas.drawPath(
      shackle,
      _stroke(_fade(const Color(0xFFE4ECFF), amount), _w * .045),
    );
    final shape = RRect.fromRectAndRadius(plate, Radius.circular(_w * .08));
    canvas.drawRRect(
      shape,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            _fade(const Color(0xFFFFE08A), amount),
            _fade(const Color(0xFFC9861C), amount),
          ],
        ).createShader(plate),
    );
    canvas.drawRRect(
      shape,
      _stroke(_fade(const Color(0xCCFFF3CF), amount), _w * .018),
    );
    final hole = Paint()..color = _fade(const Color(0xFF3B2300), amount);
    canvas.drawCircle(plate.center - Offset(0, _w * .03), _w * .052, hole);
    canvas.drawRect(
      Rect.fromCenter(
        center: plate.center + Offset(0, _w * .055),
        width: _w * .042,
        height: _w * .12,
      ),
      hole,
    );
  }

  // ------------------------------------------------------------------ bomb

  void bomb(int remaining) {
    final urgent = remaining <= 3;
    final beat = urgent ? 1 + .10 * math.sin(time * 9) : 1.0;
    final radius = _w * .235 * beat;
    final centre = Offset(_w * .84, _h * .33);
    final fuse = centre + Offset(radius * .50, -radius * .86);
    final spark = fuse + Offset(_w * .07, -_w * .11);
    canvas.drawPath(
      Path()
        ..moveTo(fuse.dx, fuse.dy)
        ..quadraticBezierTo(fuse.dx, spark.dy, spark.dx, spark.dy),
      _stroke(const Color(0xFFE8D5B0), _w * .035),
    );
    final flare = _w * (.055 + .018 * math.sin(time * 17));
    canvas.drawCircle(
      spark,
      flare * 1.7,
      Paint()..color = const Color(0x88FF8A1F),
    );
    canvas.drawCircle(spark, flare, Paint()..color = const Color(0xFFFFF0B0));
    canvas.drawCircle(
      centre,
      radius,
      Paint()
        ..shader = ui.Gradient.radial(
          centre - Offset(radius * .35, radius * .40),
          radius * 1.5,
          urgent
              ? const [Color(0xFFFF8A7A), Color(0xFFE52735), Color(0xFF7A0716)]
              : const [Color(0xFFE2505C), Color(0xFFA81626), Color(0xFF3D0410)],
          const [0, .45, 1],
        ),
    );
    canvas.drawCircle(centre, radius, _stroke(Colors.white, _w * .025));
    label('$remaining', centre, _w * .27, Colors.white);
  }

  // ---------------------------------------------------------- small labels

  /// Capacity tag at the foot of a short tube.
  void capacityTag(int capacity) {
    final centre = Offset(_w / 2, _h - _w * .02);
    final tag = RRect.fromRectAndRadius(
      Rect.fromCenter(center: centre, width: _w * .44, height: _w * .27),
      Radius.circular(_w * .10),
    );
    canvas.drawRRect(tag, Paint()..color = const Color(0xFF5A2410));
    canvas.drawRRect(tag, _stroke(_copper, _w * .025));
    label('$capacity', centre, _w * .21, _copper);
  }

  /// Marks one unit whose colour is still secret.
  void question(int unit, int capacity) => label(
    '?',
    Offset(
      _w / 2,
      (geometry.levelY(unit.toDouble(), capacity) +
              geometry.levelY(unit + 1.0, capacity)) /
          2,
    ),
    _w * .32,
    const Color(0xFFC9D6FF),
  );

  static final Map<(String, int, Color), TextPainter> _labels = {};

  void label(String text, Offset centre, double size, Color color) {
    // Laying text out is costly, and only a few strings ever appear.
    if (_labels.length > 200) _labels.clear();
    final painter = _labels[(text, size.round(), color)] ??= TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: color,
          fontSize: size.roundToDouble(),
          fontWeight: FontWeight.w900,
          height: 1,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    painter.paint(canvas, centre - Offset(painter.width, painter.height) / 2);
  }

  /// Arrows at both ends of a shelf whose tubes change places.
  static void rail(Canvas canvas, Rect row, double width, double time) {
    final y = row.bottom + width * .035;
    final slide = math.sin(time * 2.4) * width * .025;
    final paint = _stroke(AppColors.cyan, width * .045);
    for (final side in const [-1.0, 1.0]) {
      final x =
          (side < 0 ? row.left : row.right) + side * (width * .13 + slide);
      canvas.drawPath(
        Path()
          ..moveTo(x - side * width * .07, y - width * .075)
          ..lineTo(x, y)
          ..lineTo(x - side * width * .07, y + width * .075),
        paint,
      );
    }
  }
}
