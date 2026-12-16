import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// The app's drawings. One style for the whole app: flat cut-paper shapes with
/// no outlines, a single soft glow behind whatever the scene is about, a sky
/// band, a ground band, and five tones taken from the palette. Nothing is an
/// icon or a stock illustration, so the app never looks like a template, and
/// every scene is drawn from the same vocabulary so it never looks assembled
/// from parts either.
///
/// In Arabic the whole drawing is mirrored, because the text beside it reads
/// that way.
enum Scene {
  moonrise,
  windowNight,
  clockThree,
  bed,
  dawn,
  hypnogram,
  gauge,
  windDown,
  worryLoop,
  coffee,
  wine,
  nap,
  morningLight,
  breath,
  anchor,
  stairs,
  cycles,
  thermometer,
  phone,
  laundry,
  storm,
  map,
  letter,
  lamp,
  curtain,
  rest,
  calendar,
  shield,
  key,
  nightstand,
  notebook,
  alarm,
  dusk,
  twoClocks,
  walk,
  book,
  moonPhases,
  sunrise,
}

class SceneArt extends StatelessWidget {
  const SceneArt({
    super.key,
    required this.scene,
    this.height = 168,
    this.radius = 18,
    this.mirror = true,
  });

  final Scene scene;
  final double height;
  final double radius;

  /// Drawings face the text. In Arabic that means the mirror image.
  final bool mirror;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final art = SizedBox(
      height: height,
      width: double.infinity,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: CustomPaint(
          painter: _ScenePainter(scene: scene, p: p),
          size: Size.infinite,
        ),
      ),
    );
    return (rtl && mirror) ? Transform.flip(flipX: true, child: art) : art;
  }
}

/// A scene at icon size, for list rows and fact cards. Same drawing, less
/// detail, drawn as a circle.
class SceneMark extends StatelessWidget {
  const SceneMark({super.key, required this.scene, this.size = 44});

  final Scene scene;
  final double size;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final rtl = Directionality.of(context) == TextDirection.rtl;
    // At icon size the scene is zoomed in a little, so the focal shape still
    // reads instead of shrinking into a smudge.
    final art = SizedBox(
      width: size,
      height: size,
      child: ClipOval(
        child: Transform.scale(
          scale: size < 60 ? 1.25 : 1.0,
          child: CustomPaint(painter: _ScenePainter(scene: scene, p: p)),
        ),
      ),
    );
    return rtl ? Transform.flip(flipX: true, child: art) : art;
  }
}

class _ScenePainter extends CustomPainter {
  _ScenePainter({required this.scene, required this.p});

  final Scene scene;
  final Palette p;

  @override
  void paint(Canvas canvas, Size s) {
    final detailed = s.height >= 110;
    _sky(canvas, s, detailed);
    switch (scene) {
      case Scene.moonrise:
        _moonrise(canvas, s, detailed);
      case Scene.windowNight:
        _windowNight(canvas, s, detailed);
      case Scene.clockThree:
        _clockThree(canvas, s, detailed);
      case Scene.bed:
        _bed(canvas, s, detailed);
      case Scene.dawn:
        _dawn(canvas, s, detailed);
      case Scene.hypnogram:
        _hypnogram(canvas, s, detailed);
      case Scene.gauge:
        _gauge(canvas, s, detailed);
      case Scene.windDown:
        _windDown(canvas, s, detailed);
      case Scene.worryLoop:
        _worryLoop(canvas, s, detailed);
      case Scene.coffee:
        _coffee(canvas, s, detailed);
      case Scene.wine:
        _wine(canvas, s, detailed);
      case Scene.nap:
        _nap(canvas, s, detailed);
      case Scene.morningLight:
        _morningLight(canvas, s, detailed);
      case Scene.breath:
        _breath(canvas, s, detailed);
      case Scene.anchor:
        _anchor(canvas, s, detailed);
      case Scene.stairs:
        _stairs(canvas, s, detailed);
      case Scene.cycles:
        _cycles(canvas, s, detailed);
      case Scene.thermometer:
        _thermometer(canvas, s, detailed);
      case Scene.phone:
        _phone(canvas, s, detailed);
      case Scene.laundry:
        _laundry(canvas, s, detailed);
      case Scene.storm:
        _storm(canvas, s, detailed);
      case Scene.map:
        _map(canvas, s, detailed);
      case Scene.letter:
        _letter(canvas, s, detailed);
      case Scene.lamp:
        _lamp(canvas, s, detailed);
      case Scene.curtain:
        _curtain(canvas, s, detailed);
      case Scene.rest:
        _rest(canvas, s, detailed);
      case Scene.calendar:
        _calendar(canvas, s, detailed);
      case Scene.shield:
        _shield(canvas, s, detailed);
      case Scene.key:
        _key(canvas, s, detailed);
      case Scene.nightstand:
        _nightstand(canvas, s, detailed);
      case Scene.notebook:
        _notebook(canvas, s, detailed);
      case Scene.alarm:
        _alarm(canvas, s, detailed);
      case Scene.dusk:
        _dusk(canvas, s, detailed);
      case Scene.twoClocks:
        _twoClocks(canvas, s, detailed);
      case Scene.walk:
        _walk(canvas, s, detailed);
      case Scene.book:
        _book(canvas, s, detailed);
      case Scene.moonPhases:
        _moonPhases(canvas, s, detailed);
      case Scene.sunrise:
        _sunrise(canvas, s, detailed);
    }
  }

  // ---------------------------------------------------------------- helpers

  Offset _o(Size s, double x, double y) => Offset(s.width * x, s.height * y);

  double _r(Size s, double v) => s.shortestSide * v;

  Paint _fill(Color c) => Paint()..color = c;

  void _rect(Canvas c, Size s, Rect r, double radius, Color color) {
    c.drawRRect(
      RRect.fromRectAndRadius(r, Radius.circular(_r(s, radius))),
      _fill(color),
    );
  }

  void _circle(Canvas c, Size s, Offset at, double radius, Color color) {
    c.drawCircle(at, _r(s, radius), _fill(color));
  }

  void _line(Canvas c, Offset a, Offset b, Color color, double width) {
    c.drawLine(
      a,
      b,
      Paint()
        ..color = color
        ..strokeWidth = width
        ..strokeCap = StrokeCap.round,
    );
  }

  /// One soft glow. Every scene has exactly one, behind the thing it is about.
  void _glow(Canvas c, Offset at, double radius, Color color, double alpha) {
    c.drawCircle(
      at,
      radius,
      Paint()
        ..shader = RadialGradient(
          colors: [color.withValues(alpha: alpha), color.withValues(alpha: 0)],
        ).createShader(Rect.fromCircle(center: at, radius: radius)),
    );
  }

  /// The sky: a vertical gradient from the palette, the whole canvas.
  void _sky(Canvas c, Size s, bool detailed) {
    final top = p.artSky;
    final bottom = Color.lerp(p.artSky, p.artGround, detailed ? 0.55 : 0.4)!;
    c.drawRect(
      Rect.fromLTWH(0, 0, s.width, s.height),
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [top, bottom],
        ).createShader(Rect.fromLTWH(0, 0, s.width, s.height)),
    );
  }

  /// A quiet ground band along the bottom.
  void _ground(Canvas c, Size s, {double top = 0.78}) {
    c.drawRect(
      Rect.fromLTRB(0, s.height * top, s.width, s.height),
      _fill(p.artGround),
    );
  }

  void _stars(Canvas c, Size s, int count) {
    final rnd = math.Random(7);
    final paint = _fill(p.artInk.withValues(alpha: 0.5));
    for (var i = 0; i < count; i++) {
      final x = rnd.nextDouble();
      final y = rnd.nextDouble() * 0.55;
      c.drawCircle(
        _o(s, x, y),
        _r(s, 0.006 + rnd.nextDouble() * 0.008),
        paint,
      );
    }
  }

  /// A crescent moon: a disc with a second disc bitten out of it.
  void _crescent(Canvas c, Size s, Offset at, double radius, Color color) {
    final outer = Rect.fromCircle(center: at, radius: _r(s, radius));
    final path = Path.combine(
      PathOperation.difference,
      Path()..addOval(outer),
      Path()
        ..addOval(Rect.fromCircle(
          center: at.translate(_r(s, radius * 0.42), -_r(s, radius * 0.30)),
          radius: _r(s, radius * 0.92),
        )),
    );
    c.drawPath(path, _fill(color));
  }

  void _wave(Canvas c, Size s, Rect box, Color color, double width) {
    final path = Path();
    final mid = box.center.dy;
    for (var i = 0; i <= 60; i++) {
      final t = i / 60;
      final x = box.left + box.width * t;
      final y = mid + math.sin(t * math.pi * 3) * box.height * 0.34;
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    c.drawPath(
      path,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = width
        ..strokeCap = StrokeCap.round,
    );
  }

  void _arc(
    Canvas c,
    Size s,
    Offset at,
    double radius,
    double start,
    double sweep,
    Color color,
    double width,
  ) {
    c.drawArc(
      Rect.fromCircle(center: at, radius: _r(s, radius)),
      start,
      sweep,
      false,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = width
        ..strokeCap = StrokeCap.round,
    );
  }

  // ----------------------------------------------------------------- scenes

  /// The night sky as the programme's front door: a big moon over a low hill.
  void _moonrise(Canvas c, Size s, bool detailed) {
    if (detailed) _stars(c, s, 18);
    _glow(c, _o(s, 0.66, 0.42), _r(s, 0.62), p.artAccent, 0.20);
    _crescent(c, s, _o(s, 0.66, 0.40), 0.24, p.artInk);
    final hill = Path()
      ..moveTo(0, s.height * 0.86)
      ..quadraticBezierTo(
          s.width * 0.34, s.height * 0.62, s.width * 0.72, s.height * 0.80)
      ..quadraticBezierTo(
          s.width * 0.88, s.height * 0.88, s.width, s.height * 0.84)
      ..lineTo(s.width, s.height)
      ..lineTo(0, s.height)
      ..close();
    c.drawPath(hill, _fill(p.artGround));
    if (detailed) {
      _circle(c, s, _o(s, 0.30, 0.62), 0.012, p.artInk.withValues(alpha: 0.7));
      _circle(c, s, _o(s, 0.40, 0.50), 0.008, p.artInk.withValues(alpha: 0.5));
    }
  }

  /// A window at night: the thing a person looks at while lying awake.
  void _windowNight(Canvas c, Size s, bool detailed) {
    final frame = Rect.fromLTRB(
        s.width * 0.24, s.height * 0.14, s.width * 0.76, s.height * 0.76);
    _rect(c, s, frame, 0.06, p.artShape);
    final pane = frame.deflate(s.shortestSide * 0.045);
    _rect(c, s, pane, 0.03, p.artSky);
    _glow(c, _o(s, 0.60, 0.40), _r(s, 0.5), p.artAccent, 0.22);
    _crescent(c, s, _o(s, 0.60, 0.38), 0.13, p.artInk);
    if (detailed) {
      _circle(c, s, _o(s, 0.40, 0.30), 0.009, p.artInk.withValues(alpha: 0.6));
      _circle(c, s, _o(s, 0.46, 0.56), 0.007, p.artInk.withValues(alpha: 0.4));
    }
    // the mullion and sill
    _line(c, _o(s, 0.50, 0.18), _o(s, 0.50, 0.72), p.artSky, _r(s, 0.022));
    _rect(c, s,
        Rect.fromLTRB(s.width * 0.20, s.height * 0.76, s.width * 0.80, s.height * 0.80),
        0.02, p.artShape);
    // a curtain edge on one side
    final curtain = Path()
      ..moveTo(s.width * 0.14, s.height * 0.10)
      ..quadraticBezierTo(s.width * 0.26, s.height * 0.44, s.width * 0.16,
          s.height * 0.82)
      ..lineTo(s.width * 0.06, s.height * 0.82)
      ..lineTo(s.width * 0.06, s.height * 0.10)
      ..close();
    c.drawPath(curtain, _fill(p.artGround));
  }

  /// 3 a.m.: a clock face, hands down-left, the hour everyone knows.
  void _clockThree(Canvas c, Size s, bool detailed) {
    final centre = _o(s, 0.5, 0.52);
    _glow(c, centre, _r(s, 0.62), p.artAccent, 0.18);
    _circle(c, s, centre, 0.30, p.artShape);
    _circle(c, s, centre, 0.255, p.artSky);
    if (detailed) {
      for (var i = 0; i < 12; i++) {
        final a = i * math.pi / 6;
        final from = centre + Offset(math.cos(a), math.sin(a)) * _r(s, 0.235);
        final to = centre + Offset(math.cos(a), math.sin(a)) * _r(s, 0.21);
        _line(c, from, to, p.artInk.withValues(alpha: 0.35), _r(s, 0.008));
      }
    }
    // hour hand at three, minute hand at twelve
    _line(c, centre, centre + Offset(_r(s, 0.15), 0), p.artInk, _r(s, 0.024));
    _line(c, centre, centre + Offset(0, -_r(s, 0.20)), p.artAccent, _r(s, 0.016));
    _circle(c, s, centre, 0.022, p.artAccent);
  }

  /// A made bed, one blanket fold, the lamp still on.
  void _bed(Canvas c, Size s, bool detailed) {
    _ground(c, s, top: 0.80);
    _glow(c, _o(s, 0.18, 0.44), _r(s, 0.5), p.artAccent, 0.20);
    // lamp
    _rect(c, s,
        Rect.fromLTRB(s.width * 0.10, s.height * 0.22, s.width * 0.26, s.height * 0.34),
        0.06, p.artAccent);
    _line(c, _o(s, 0.18, 0.34), _o(s, 0.18, 0.60), p.artShape, _r(s, 0.02));
    // headboard
    _rect(c, s,
        Rect.fromLTRB(s.width * 0.30, s.height * 0.40, s.width * 0.90, s.height * 0.56),
        0.05, p.artShape);
    // mattress and pillow
    _rect(c, s,
        Rect.fromLTRB(s.width * 0.28, s.height * 0.56, s.width * 0.94, s.height * 0.68),
        0.04, p.artGround);
    _rect(c, s,
        Rect.fromLTRB(s.width * 0.34, s.height * 0.50, s.width * 0.56, s.height * 0.60),
        0.08, p.artInk.withValues(alpha: 0.92));
    // blanket
    final blanket = Path()
      ..moveTo(s.width * 0.58, s.height * 0.56)
      ..lineTo(s.width * 0.96, s.height * 0.56)
      ..lineTo(s.width * 0.96, s.height * 0.74)
      ..lineTo(s.width * 0.56, s.height * 0.70)
      ..close();
    c.drawPath(blanket, _fill(p.artAccent.withValues(alpha: 0.85)));
  }

  /// First light: the horizon the whole programme is aimed at.
  void _dawn(Canvas c, Size s, bool detailed) {
    _glow(c, _o(s, 0.5, 0.72), _r(s, 0.9), p.artAccent, 0.30);
    _circle(c, s, _o(s, 0.5, 0.72), 0.17, p.artAccent);
    _ground(c, s, top: 0.72);
    if (detailed) {
      for (var i = 0; i < 3; i++) {
        _rect(c, s,
            Rect.fromLTRB(s.width * (0.10 + i * 0.02), s.height * (0.58 + i * 0.05),
                s.width * (0.34 + i * 0.03), s.height * (0.60 + i * 0.05)),
            0.02, p.artShape.withValues(alpha: 0.7));
        _rect(c, s,
            Rect.fromLTRB(s.width * (0.66 - i * 0.03), s.height * (0.60 + i * 0.05),
                s.width * (0.90 - i * 0.02), s.height * (0.62 + i * 0.05)),
            0.02, p.artShape.withValues(alpha: 0.7));
      }
    }
  }

  /// The night as it really is: a hypnogram, drawn as a landscape.
  void _hypnogram(Canvas c, Size s, bool detailed) {
    final box = Rect.fromLTRB(
        s.width * 0.10, s.height * 0.24, s.width * 0.90, s.height * 0.74);
    if (detailed) {
      for (var i = 0; i <= 3; i++) {
        final y = box.top + box.height * i / 3;
        _line(c, Offset(box.left, y), Offset(box.right, y),
            p.artInk.withValues(alpha: 0.10), 1);
      }
    }
    const steps = [0.05, 0.55, 0.22, 0.80, 0.42, 0.95, 0.55, 0.18, 0.70, 0.10];
    final path = Path();
    for (var i = 0; i < steps.length; i++) {
      final x = box.left + box.width * ((i + 0.5) / steps.length);
      final y = box.top + box.height * steps[i];
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
      if (i < steps.length - 1) {
        final nx = box.left + box.width * ((i + 1.5) / steps.length);
        path.lineTo(nx, y);
      }
    }
    c.drawPath(
      path,
      Paint()
        ..color = p.artAccent
        ..style = PaintingStyle.stroke
        ..strokeWidth = _r(s, 0.018)
        ..strokeJoin = StrokeJoin.round,
    );
    _ground(c, s, top: 0.80);
  }

  /// Sleep efficiency as a dial, the number the review turns on.
  void _gauge(Canvas c, Size s, bool detailed) {
    final centre = _o(s, 0.5, 0.62);
    final radius = 0.30;
    _glow(c, centre, _r(s, 0.7), p.artAccent, 0.16);
    _arc(c, s, centre, radius, math.pi, math.pi, p.artShape, _r(s, 0.05));
    _arc(c, s, centre, radius, math.pi, math.pi * 0.78, p.artAccent, _r(s, 0.05));
    final angle = math.pi + math.pi * 0.78;
    final tip = centre + Offset(math.cos(angle), math.sin(angle)) * _r(s, radius);
    _circle(c, s, tip, 0.03, p.artInk);
    if (detailed) {
      for (final v in [0.0, 0.5, 1.0]) {
        final a = math.pi + math.pi * v;
        final inner = centre + Offset(math.cos(a), math.sin(a)) * _r(s, 0.24);
        final outer = centre + Offset(math.cos(a), math.sin(a)) * _r(s, 0.20);
        _line(c, inner, outer, p.artInk.withValues(alpha: 0.3), _r(s, 0.008));
      }
    }
  }

  /// The hour before bed: three steps down into the window.
  void _windDown(Canvas c, Size s, bool detailed) {
    _glow(c, _o(s, 0.78, 0.24), _r(s, 0.4), p.artAccent, 0.18);
    _crescent(c, s, _o(s, 0.78, 0.24), 0.09, p.artInk);
    const widths = [0.50, 0.40, 0.30];
    const heights = [0.16, 0.13, 0.10];
    var y = 0.40;
    for (var i = 0; i < 3; i++) {
      _rect(c, s,
          Rect.fromLTRB(s.width * 0.16, s.height * y, s.width * (0.16 + widths[i]),
              s.height * (y + heights[i])),
          0.03,
          i == 2 ? p.artAccent : p.artShape);
      y += heights[i] + 0.045;
    }
    _ground(c, s, top: 0.84);
  }

  /// The 3 a.m. loop, and the page it goes on instead.
  void _worryLoop(Canvas c, Size s, bool detailed) {
    final centre = _o(s, 0.36, 0.50);
    _glow(c, centre, _r(s, 0.55), p.artAccent, 0.16);
    for (var i = 0; i < 3; i++) {
      _arc(c, s, centre, 0.10 + i * 0.06, math.pi * (0.2 + i * 0.4),
          math.pi * 1.5, p.artInk.withValues(alpha: 0.55 - i * 0.12), _r(s, 0.014));
    }
    final page = Rect.fromLTRB(
        s.width * 0.62, s.height * 0.24, s.width * 0.90, s.height * 0.74);
    _rect(c, s, page, 0.04, p.artInk.withValues(alpha: 0.92));
    if (detailed) {
      for (var i = 0; i < 3; i++) {
        _line(c, Offset(page.left + s.width * 0.03, page.top + s.height * (0.12 + i * 0.13)),
            Offset(page.right - s.width * 0.03, page.top + s.height * (0.12 + i * 0.13)),
            p.artShape.withValues(alpha: 0.55), _r(s, 0.008));
      }
    }
  }

  void _coffee(Canvas c, Size s, bool detailed) {
    _glow(c, _o(s, 0.5, 0.60), _r(s, 0.6), p.artAccent, 0.18);
    final cup = Rect.fromLTRB(
        s.width * 0.32, s.height * 0.44, s.width * 0.62, s.height * 0.78);
    _rect(c, s, cup, 0.06, p.artInk.withValues(alpha: 0.94));
    _rect(c, s,
        Rect.fromLTRB(cup.left, s.height * 0.44, cup.right, s.height * 0.54), 0.03,
        p.artAccent);
    // handle
    _arc(c, s, _o(s, 0.63, 0.60), 0.075, -math.pi / 2, math.pi, p.artInk, _r(s, 0.016));
    if (detailed) {
      for (var i = 0; i < 2; i++) {
        final x = s.width * (0.42 + i * 0.08);
        final steam = Path()
          ..moveTo(x, s.height * 0.40)
          ..quadraticBezierTo(x + s.width * 0.05, s.height * 0.32, x,
              s.height * 0.24)
          ..quadraticBezierTo(x - s.width * 0.04, s.height * 0.17, x,
              s.height * 0.10);
        c.drawPath(
          steam,
          Paint()
            ..color = p.artInk.withValues(alpha: 0.45)
            ..style = PaintingStyle.stroke
            ..strokeWidth = _r(s, 0.012)
            ..strokeCap = StrokeCap.round,
        );
      }
    }
    _ground(c, s, top: 0.82);
  }

  void _wine(Canvas c, Size s, bool detailed) {
    _glow(c, _o(s, 0.5, 0.55), _r(s, 0.5), p.dawn, 0.20);
    final bowl = Path()
      ..moveTo(s.width * 0.36, s.height * 0.30)
      ..lineTo(s.width * 0.64, s.height * 0.30)
      ..quadraticBezierTo(s.width * 0.60, s.height * 0.62, s.width * 0.50,
          s.height * 0.62)
      ..quadraticBezierTo(s.width * 0.40, s.height * 0.62, s.width * 0.36,
          s.height * 0.30)
      ..close();
    c.drawPath(bowl, _fill(p.artInk.withValues(alpha: 0.30)));
    final liquid = Path()
      ..moveTo(s.width * 0.375, s.height * 0.42)
      ..lineTo(s.width * 0.625, s.height * 0.42)
      ..quadraticBezierTo(s.width * 0.60, s.height * 0.62, s.width * 0.50,
          s.height * 0.62)
      ..quadraticBezierTo(s.width * 0.40, s.height * 0.62, s.width * 0.375,
          s.height * 0.42)
      ..close();
    c.drawPath(liquid, _fill(p.dawn));
    _line(c, _o(s, 0.50, 0.62), _o(s, 0.50, 0.80), p.artInk.withValues(alpha: 0.7),
        _r(s, 0.018));
    _rect(c, s,
        Rect.fromLTRB(s.width * 0.40, s.height * 0.80, s.width * 0.60, s.height * 0.84),
        0.02, p.artInk.withValues(alpha: 0.7));
  }

  void _nap(Canvas c, Size s, bool detailed) {
    _glow(c, _o(s, 0.72, 0.30), _r(s, 0.4), p.artAccent, 0.24);
    _circle(c, s, _o(s, 0.72, 0.30), 0.09, p.artAccent);
    _ground(c, s, top: 0.74);
    final pillow = Path()
      ..moveTo(s.width * 0.20, s.height * 0.62)
      ..quadraticBezierTo(s.width * 0.34, s.height * 0.46, s.width * 0.52,
          s.height * 0.58)
      ..quadraticBezierTo(s.width * 0.40, s.height * 0.76, s.width * 0.20,
          s.height * 0.70)
      ..close();
    c.drawPath(pillow, _fill(p.artInk.withValues(alpha: 0.9)));
  }

  void _morningLight(Canvas c, Size s, bool detailed) {
    _glow(c, _o(s, 0.26, 0.30), _r(s, 0.5), p.artAccent, 0.34);
    _circle(c, s, _o(s, 0.26, 0.30), 0.12, p.artAccent);
    final beams = Paint()..color = p.artAccent.withValues(alpha: 0.22);
    for (var i = 0; i < 3; i++) {
      final path = Path()
        ..moveTo(s.width * 0.30, s.height * (0.22 + i * 0.06))
        ..lineTo(s.width * 0.98, s.height * (0.34 + i * 0.12))
        ..lineTo(s.width * 0.98, s.height * (0.44 + i * 0.12))
        ..lineTo(s.width * 0.30, s.height * (0.30 + i * 0.06))
        ..close();
      c.drawPath(path, beams);
    }
    _ground(c, s, top: 0.84);
  }

  void _breath(Canvas c, Size s, bool detailed) {
    final centre = _o(s, 0.5, 0.5);
    _glow(c, centre, _r(s, 0.7), p.artAccent, 0.18);
    for (var i = 3; i >= 0; i--) {
      _circle(c, s, centre, 0.06 + i * 0.055,
          p.artShape.withValues(alpha: 0.30 + (3 - i) * 0.18));
    }
    _circle(c, s, centre, 0.045, p.artAccent);
  }

  void _anchor(Canvas c, Size s, bool detailed) {
    _ground(c, s, top: 0.72);
    _glow(c, _o(s, 0.5, 0.44), _r(s, 0.5), p.artAccent, 0.18);
    _line(c, _o(s, 0.5, 0.20), _o(s, 0.5, 0.72), p.artInk, _r(s, 0.022));
    _circle(c, s, _o(s, 0.5, 0.18), 0.035, p.artAccent);
    _arc(c, s, _o(s, 0.5, 0.56), 0.20, 0.25, math.pi - 0.5, p.artInk, _r(s, 0.022));
    if (detailed) {
      _line(c, _o(s, 0.30, 0.52), _o(s, 0.22, 0.46), p.artAccent, _r(s, 0.018));
      _line(c, _o(s, 0.70, 0.52), _o(s, 0.78, 0.46), p.artAccent, _r(s, 0.018));
    }
  }

  void _stairs(Canvas c, Size s, bool detailed) {
    _glow(c, _o(s, 0.80, 0.24), _r(s, 0.45), p.artAccent, 0.26);
    _rect(c, s,
        Rect.fromLTRB(s.width * 0.70, s.height * 0.12, s.width * 0.90, s.height * 0.46),
        0.03, p.artAccent.withValues(alpha: 0.85));
    var x = 0.10;
    var y = 0.80;
    for (var i = 0; i < 4; i++) {
      _rect(c, s,
          Rect.fromLTRB(s.width * x, s.height * y, s.width * (x + 0.16),
              s.height * (y + 0.06)),
          0.02, p.artShape);
      x += 0.15;
      y -= 0.09;
    }
    _ground(c, s, top: 0.86);
  }

  void _cycles(Canvas c, Size s, bool detailed) {
    final box = Rect.fromLTRB(
        s.width * 0.08, s.height * 0.30, s.width * 0.92, s.height * 0.72);
    _glow(c, _o(s, 0.5, 0.5), _r(s, 0.6), p.artAccent, 0.12);
    for (var i = 0; i < 4; i++) {
      final left = box.left + box.width * i / 4;
      final right = left + box.width / 4;
      final r = Rect.fromLTRB(left + s.width * 0.01, box.top, right - s.width * 0.01,
          box.bottom);
      c.drawRRect(
        RRect.fromRectAndRadius(r, Radius.circular(_r(s, 0.05))),
        Paint()
          ..color = p.artShape.withValues(alpha: 0.55)
          ..style = PaintingStyle.stroke
          ..strokeWidth = _r(s, 0.012),
      );
      _wave(c, s, r.deflate(_r(s, 0.03)), p.artAccent, _r(s, 0.012));
    }
    _ground(c, s, top: 0.84);
  }

  void _thermometer(Canvas c, Size s, bool detailed) {
    final path = Path();
    final box = Rect.fromLTRB(
        s.width * 0.08, s.height * 0.22, s.width * 0.92, s.height * 0.74);
    for (var i = 0; i <= 40; i++) {
      final t = i / 40;
      final x = box.left + box.width * t;
      final y = box.top + box.height * (0.30 + 0.42 * math.sin(t * math.pi * 1.1));
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    c.drawPath(
      path,
      Paint()
        ..color = p.artAccent
        ..style = PaintingStyle.stroke
        ..strokeWidth = _r(s, 0.02)
        ..strokeCap = StrokeCap.round,
    );
    _ground(c, s, top: 0.82);
  }

  void _phone(Canvas c, Size s, bool detailed) {
    _glow(c, _o(s, 0.5, 0.52), _r(s, 0.6), p.artInk, 0.14);
    final body = Rect.fromLTRB(
        s.width * 0.38, s.height * 0.14, s.width * 0.62, s.height * 0.84);
    _rect(c, s, body, 0.06, p.artShape);
    _rect(c, s, body.deflate(s.shortestSide * 0.022), 0.045,
        p.artInk.withValues(alpha: 0.92));
    if (detailed) {
      _rect(c, s,
          Rect.fromLTRB(body.left + s.width * 0.04, body.top + s.height * 0.16,
              body.right - s.width * 0.04, body.top + s.height * 0.26),
          0.02, p.artAccent.withValues(alpha: 0.8));
      _rect(c, s,
          Rect.fromLTRB(body.left + s.width * 0.04, body.top + s.height * 0.34,
              body.right - s.width * 0.04, body.top + s.height * 0.40),
          0.02, p.artShape.withValues(alpha: 0.45));
    }
  }

  void _laundry(Canvas c, Size s, bool detailed) {
    _ground(c, s, top: 0.78);
    _glow(c, _o(s, 0.5, 0.5), _r(s, 0.5), p.artAccent, 0.14);
    final basket = Path()
      ..moveTo(s.width * 0.26, s.height * 0.48)
      ..lineTo(s.width * 0.74, s.height * 0.48)
      ..lineTo(s.width * 0.68, s.height * 0.82)
      ..lineTo(s.width * 0.32, s.height * 0.82)
      ..close();
    c.drawPath(basket, _fill(p.artShape));
    _rect(c, s,
        Rect.fromLTRB(s.width * 0.30, s.height * 0.34, s.width * 0.52, s.height * 0.50),
        0.03, p.artInk.withValues(alpha: 0.9));
    _rect(c, s,
        Rect.fromLTRB(s.width * 0.48, s.height * 0.40, s.width * 0.70, s.height * 0.52),
        0.03, p.artAccent.withValues(alpha: 0.9));
  }

  void _storm(Canvas c, Size s, bool detailed) {
    _glow(c, _o(s, 0.5, 0.44), _r(s, 0.6), p.dawn, 0.20);
    final cloud = Path()
      ..addOval(Rect.fromCircle(center: _o(s, 0.40, 0.44), radius: _r(s, 0.14)))
      ..addOval(Rect.fromCircle(center: _o(s, 0.56, 0.38), radius: _r(s, 0.17)))
      ..addOval(Rect.fromCircle(center: _o(s, 0.70, 0.46), radius: _r(s, 0.12)))
      ..addRect(Rect.fromLTRB(
          s.width * 0.34, s.height * 0.44, s.width * 0.76, s.height * 0.54));
    c.drawPath(cloud, _fill(p.artShape));
    if (detailed) {
      for (var i = 0; i < 4; i++) {
        final x = s.width * (0.38 + i * 0.09);
        _line(c, Offset(x, s.height * 0.58), Offset(x - s.width * 0.03, s.height * 0.72),
            p.dawn.withValues(alpha: 0.7), _r(s, 0.012));
      }
    }
  }

  void _map(Canvas c, Size s, bool detailed) {
    _ground(c, s, top: 0.80);
    final path = Path()
      ..moveTo(s.width * 0.10, s.height * 0.74)
      ..quadraticBezierTo(
          s.width * 0.34, s.height * 0.42, s.width * 0.56, s.height * 0.56)
      ..quadraticBezierTo(
          s.width * 0.78, s.height * 0.70, s.width * 0.90, s.height * 0.30);
    c.drawPath(
      path,
      Paint()
        ..color = p.artAccent
        ..style = PaintingStyle.stroke
        ..strokeWidth = _r(s, 0.02)
        ..strokeCap = StrokeCap.round,
    );
    _glow(c, _o(s, 0.90, 0.28), _r(s, 0.3), p.artAccent, 0.24);
    _circle(c, s, _o(s, 0.90, 0.28), 0.045, p.artInk);
    if (detailed) {
      for (var i = 0; i < 3; i++) {
        _circle(c, s, _o(s, 0.22 + i * 0.13, 0.66 - i * 0.05), 0.012,
            p.artInk.withValues(alpha: 0.55));
      }
    }
  }

  void _letter(Canvas c, Size s, bool detailed) {
    _glow(c, _o(s, 0.5, 0.52), _r(s, 0.5), p.artAccent, 0.16);
    final page = Rect.fromLTRB(
        s.width * 0.22, s.height * 0.18, s.width * 0.78, s.height * 0.76);
    _rect(c, s, page, 0.04, p.artInk.withValues(alpha: 0.94));
    if (detailed) {
      for (var i = 0; i < 4; i++) {
        _line(c,
            Offset(page.left + s.width * 0.06, page.top + s.height * (0.16 + i * 0.13)),
            Offset(page.right - s.width * (i == 3 ? 0.28 : 0.06),
                page.top + s.height * (0.16 + i * 0.13)),
            p.artShape.withValues(alpha: 0.5), _r(s, 0.009));
      }
    }
    _line(c, _o(s, 0.62, 0.72), _o(s, 0.80, 0.56), p.artAccent, _r(s, 0.018));
  }

  void _lamp(Canvas c, Size s, bool detailed) {
    _glow(c, _o(s, 0.5, 0.46), _r(s, 0.8), p.artAccent, 0.30);
    final shade = Path()
      ..moveTo(s.width * 0.34, s.height * 0.44)
      ..lineTo(s.width * 0.66, s.height * 0.44)
      ..lineTo(s.width * 0.58, s.height * 0.20)
      ..lineTo(s.width * 0.42, s.height * 0.20)
      ..close();
    c.drawPath(shade, _fill(p.artAccent));
    _line(c, _o(s, 0.5, 0.44), _o(s, 0.5, 0.82), p.artShape, _r(s, 0.018));
    _rect(c, s,
        Rect.fromLTRB(s.width * 0.34, s.height * 0.82, s.width * 0.66, s.height * 0.87),
        0.02, p.artShape);
    if (detailed) {
      _circle(c, s, _o(s, 0.5, 0.40), 0.05, p.artInk.withValues(alpha: 0.85));
    }
  }

  void _curtain(Canvas c, Size s, bool detailed) {
    _glow(c, _o(s, 0.62, 0.44), _r(s, 0.7), p.artAccent, 0.24);
    _rect(c, s,
        Rect.fromLTRB(s.width * 0.44, s.height * 0.16, s.width * 0.88, s.height * 0.80),
        0.03, p.artSky);
    _crescent(c, s, _o(s, 0.70, 0.36), 0.10, p.artInk);
    final fold = Path()
      ..moveTo(s.width * 0.06, s.height * 0.12)
      ..quadraticBezierTo(s.width * 0.34, s.height * 0.44, s.width * 0.10,
          s.height * 0.86)
      ..lineTo(s.width * 0.40, s.height * 0.86)
      ..quadraticBezierTo(s.width * 0.52, s.height * 0.46, s.width * 0.34,
          s.height * 0.12)
      ..close();
    c.drawPath(fold, _fill(p.artShape));
    _ground(c, s, top: 0.86);
  }

  void _rest(Canvas c, Size s, bool detailed) {
    _glow(c, _o(s, 0.42, 0.52), _r(s, 0.6), p.artAccent, 0.16);
    _ground(c, s, top: 0.72);
    // a reclining figure: head, shoulder, blanket
    _circle(c, s, _o(s, 0.30, 0.44), 0.075, p.artInk);
    final body = Path()
      ..moveTo(s.width * 0.34, s.height * 0.44)
      ..quadraticBezierTo(s.width * 0.52, s.height * 0.40, s.width * 0.74,
          s.height * 0.52)
      ..lineTo(s.width * 0.74, s.height * 0.72)
      ..lineTo(s.width * 0.34, s.height * 0.72)
      ..close();
    c.drawPath(body, _fill(p.artAccent.withValues(alpha: 0.9)));
    if (detailed) {
      _line(c, _o(s, 0.46, 0.50), _o(s, 0.70, 0.56), p.artInk.withValues(alpha: 0.35),
          _r(s, 0.012));
    }
  }

  void _calendar(Canvas c, Size s, bool detailed) {
    _glow(c, _o(s, 0.5, 0.5), _r(s, 0.6), p.artAccent, 0.12);
    const cols = 5;
    const rows = 4;
    final w = s.width * 0.62 / cols;
    final h = s.height * 0.50 / rows;
    final left = s.width * 0.19;
    final top = s.height * 0.28;
    for (var r = 0; r < rows; r++) {
      for (var col = 0; col < cols; col++) {
        final filled = r * cols + col < 14;
        _rect(
            c,
            s,
            Rect.fromLTWH(left + col * w + 2, top + r * h + 2, w - 4, h - 4),
            0.02,
            filled ? p.artAccent.withValues(alpha: 0.85) : p.artShape);
      }
    }
  }

  void _shield(Canvas c, Size s, bool detailed) {
    _glow(c, _o(s, 0.5, 0.48), _r(s, 0.6), p.mint, 0.18);
    final shield = Path()
      ..moveTo(s.width * 0.50, s.height * 0.16)
      ..lineTo(s.width * 0.76, s.height * 0.26)
      ..lineTo(s.width * 0.74, s.height * 0.56)
      ..quadraticBezierTo(s.width * 0.70, s.height * 0.74, s.width * 0.50,
          s.height * 0.84)
      ..quadraticBezierTo(s.width * 0.30, s.height * 0.74, s.width * 0.26,
          s.height * 0.56)
      ..lineTo(s.width * 0.24, s.height * 0.26)
      ..close();
    c.drawPath(shield, _fill(p.artShape));
    final check = Path()
      ..moveTo(s.width * 0.38, s.height * 0.50)
      ..lineTo(s.width * 0.47, s.height * 0.60)
      ..lineTo(s.width * 0.63, s.height * 0.40);
    c.drawPath(
      check,
      Paint()
        ..color = p.mint
        ..style = PaintingStyle.stroke
        ..strokeWidth = _r(s, 0.026)
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  void _key(Canvas c, Size s, bool detailed) {
    _glow(c, _o(s, 0.42, 0.46), _r(s, 0.5), p.artAccent, 0.20);
    _circle(c, s, _o(s, 0.34, 0.44), 0.13, p.artShape);
    _circle(c, s, _o(s, 0.34, 0.44), 0.06, p.artSky);
    _line(c, _o(s, 0.46, 0.52), _o(s, 0.80, 0.70), p.artAccent, _r(s, 0.024));
    _line(c, _o(s, 0.68, 0.64), _o(s, 0.62, 0.74), p.artAccent, _r(s, 0.02));
    _line(c, _o(s, 0.76, 0.68), _o(s, 0.70, 0.78), p.artAccent, _r(s, 0.02));
  }

  void _nightstand(Canvas c, Size s, bool detailed) {
    // A lamp and a glass of water on the table beside the bed. Every object is
    // sized from the shortest side, so a wide header does not stretch a glass
    // into a bar. Two objects only: each one has to read at a glance.
    final u = s.shortestSide;
    final tableTop = s.height * 0.72;
    final lampX = s.width * 0.30;
    final glassX = s.width * 0.56;

    _glow(c, Offset(lampX, tableTop - u * 0.20), u * 0.62, p.artAccent, 0.30);

    // The lamp: a cut-paper shade on a stem, standing on the table.
    final shadeTop = tableTop - u * 0.56;
    final shadeBottom = tableTop - u * 0.30;
    final shade = Path()
      ..moveTo(lampX - u * 0.17, shadeTop)
      ..lineTo(lampX + u * 0.17, shadeTop)
      ..lineTo(lampX + u * 0.26, shadeBottom)
      ..lineTo(lampX - u * 0.26, shadeBottom)
      ..close();
    c.drawPath(shade, _fill(p.artAccent));
    _line(c, Offset(lampX, shadeBottom), Offset(lampX, tableTop - u * 0.04),
        p.artShape, u * 0.035);
    _rect(
        c,
        s,
        Rect.fromLTRB(lampX - u * 0.15, tableTop - u * 0.05, lampX + u * 0.15,
            tableTop),
        0.02, p.artShape);

    // The glass: taller than it is wide, with the water line showing.
    final gw = u * 0.20;
    final gh = u * 0.34;
    final glass = Rect.fromLTRB(glassX - gw / 2, tableTop - gh, glassX + gw / 2, tableTop);
    _rect(c, s, glass, 0.03, p.artInk.withValues(alpha: 0.26));
    _rect(
        c,
        s,
        Rect.fromLTRB(glass.left, glass.top + gh * 0.38, glass.right, glass.bottom),
        0.03,
        p.artInk.withValues(alpha: 0.62));
    _line(c, Offset(glass.left + gw * 0.08, glass.top + gh * 0.38),
        Offset(glass.right - gw * 0.08, glass.top + gh * 0.38),
        p.artInk.withValues(alpha: 0.95), u * 0.014);

    // The table, with its drawer.
    _rect(c, s,
        Rect.fromLTRB(s.width * 0.05, tableTop, s.width * 0.95, tableTop + u * 0.06),
        0.02, p.artGround);
    _rect(c, s,
        Rect.fromLTRB(s.width * 0.09, tableTop + u * 0.06, s.width * 0.91, s.height),
        0.02, p.artShape);
    if (detailed) {
      _rect(c, s,
          Rect.fromLTRB(s.width * 0.44, tableTop + u * 0.20, s.width * 0.56,
              tableTop + u * 0.25),
          0.012, p.artInk.withValues(alpha: 0.35));
    }
  }

  void _notebook(Canvas c, Size s, bool detailed) {
    _glow(c, _o(s, 0.5, 0.52), _r(s, 0.5), p.artAccent, 0.16);
    final book = Rect.fromLTRB(
        s.width * 0.20, s.height * 0.18, s.width * 0.80, s.height * 0.80);
    _rect(c, s, book, 0.04, p.artShape);
    _rect(c, s, book.deflate(s.shortestSide * 0.03), 0.03,
        p.artInk.withValues(alpha: 0.94));
    if (detailed) {
      for (var i = 0; i < 5; i++) {
        _line(c,
            Offset(book.left + s.width * 0.06, book.top + s.height * (0.14 + i * 0.12)),
            Offset(book.right - s.width * 0.06, book.top + s.height * (0.14 + i * 0.12)),
            p.artShape.withValues(alpha: 0.35), _r(s, 0.008));
      }
    }
    _line(c, _o(s, 0.50, 0.18), _o(s, 0.50, 0.80), p.artAccent.withValues(alpha: 0.5),
        _r(s, 0.008));
  }

  void _alarm(Canvas c, Size s, bool detailed) {
    _glow(c, _o(s, 0.5, 0.52), _r(s, 0.6), p.artAccent, 0.18);
    final centre = _o(s, 0.5, 0.54);
    _arc(c, s, _o(s, 0.34, 0.24), 0.09, math.pi, math.pi, p.artShape, _r(s, 0.03));
    _arc(c, s, _o(s, 0.66, 0.24), 0.09, math.pi, math.pi, p.artShape, _r(s, 0.03));
    _circle(c, s, centre, 0.26, p.artShape);
    _circle(c, s, centre, 0.215, p.artSky);
    _line(c, centre, centre + Offset(0, -_r(s, 0.15)), p.artAccent, _r(s, 0.02));
    _line(c, centre, centre + Offset(_r(s, 0.11), 0), p.artInk, _r(s, 0.016));
    if (detailed) {
      _rect(c, s,
          Rect.fromLTRB(s.width * 0.30, s.height * 0.84, s.width * 0.44, s.height * 0.88),
          0.02, p.artShape);
      _rect(c, s,
          Rect.fromLTRB(s.width * 0.56, s.height * 0.84, s.width * 0.70, s.height * 0.88),
          0.02, p.artShape);
    }
  }

  void _dusk(Canvas c, Size s, bool detailed) {
    _glow(c, _o(s, 0.36, 0.70), _r(s, 0.8), p.dawn, 0.30);
    _circle(c, s, _o(s, 0.36, 0.70), 0.15, p.dawn);
    _ground(c, s, top: 0.72);
    if (detailed) {
      _crescent(c, s, _o(s, 0.74, 0.26), 0.07, p.artInk.withValues(alpha: 0.85));
      _circle(c, s, _o(s, 0.62, 0.16), 0.008, p.artInk.withValues(alpha: 0.5));
    }
  }

  void _twoClocks(Canvas c, Size s, bool detailed) {
    for (final x in [0.30, 0.70]) {
      final centre = _o(s, x, 0.50);
      _glow(c, centre, _r(s, 0.35), p.artAccent, 0.12);
      _circle(c, s, centre, 0.15, p.artShape);
      _circle(c, s, centre, 0.115, p.artSky);
      _line(c, centre, centre + Offset(0, -_r(s, 0.08)), p.artAccent, _r(s, 0.014));
      _line(c, centre, centre + Offset(_r(s, 0.06), 0), p.artInk, _r(s, 0.012));
    }
    _ground(c, s, top: 0.86);
  }

  void _walk(Canvas c, Size s, bool detailed) {
    _glow(c, _o(s, 0.80, 0.24), _r(s, 0.4), p.artAccent, 0.28);
    _circle(c, s, _o(s, 0.80, 0.24), 0.10, p.artAccent);
    _ground(c, s, top: 0.74);
    final path = Path()
      ..moveTo(s.width * 0.10, s.height * 0.86)
      ..quadraticBezierTo(s.width * 0.44, s.height * 0.66, s.width * 0.86,
          s.height * 0.78);
    c.drawPath(
      path,
      Paint()
        ..color = p.artInk.withValues(alpha: 0.5)
        ..style = PaintingStyle.stroke
        ..strokeWidth = _r(s, 0.014)
        ..strokeCap = StrokeCap.round,
    );
    if (detailed) {
      for (var i = 0; i < 3; i++) {
        _circle(c, s, _o(s, 0.30 + i * 0.18, 0.74 - i * 0.03), 0.014,
            p.artInk.withValues(alpha: 0.6));
      }
    }
  }

  void _book(Canvas c, Size s, bool detailed) {
    _glow(c, _o(s, 0.5, 0.50), _r(s, 0.55), p.artAccent, 0.16);
    final left = Path()
      ..moveTo(s.width * 0.14, s.height * 0.32)
      ..quadraticBezierTo(s.width * 0.34, s.height * 0.26, s.width * 0.50,
          s.height * 0.36)
      ..lineTo(s.width * 0.50, s.height * 0.76)
      ..quadraticBezierTo(s.width * 0.34, s.height * 0.66, s.width * 0.14,
          s.height * 0.72)
      ..close();
    final right = Path()
      ..moveTo(s.width * 0.86, s.height * 0.32)
      ..quadraticBezierTo(s.width * 0.66, s.height * 0.26, s.width * 0.50,
          s.height * 0.36)
      ..lineTo(s.width * 0.50, s.height * 0.76)
      ..quadraticBezierTo(s.width * 0.66, s.height * 0.66, s.width * 0.86,
          s.height * 0.72)
      ..close();
    c.drawPath(left, _fill(p.artInk.withValues(alpha: 0.92)));
    c.drawPath(right, _fill(p.artInk.withValues(alpha: 0.78)));
    _line(c, _o(s, 0.50, 0.36), _o(s, 0.50, 0.76), p.artShape, _r(s, 0.012));
  }

  void _moonPhases(Canvas c, Size s, bool detailed) {
    for (var i = 0; i < 3; i++) {
      final x = 0.26 + i * 0.24;
      _glow(c, _o(s, x, 0.48), _r(s, 0.3), p.artAccent, 0.10);
      if (i == 1) {
        _circle(c, s, _o(s, x, 0.48), 0.11, p.artInk);
      } else {
        _crescent(c, s, _o(s, x, 0.48), 0.11, p.artInk);
      }
    }
    _ground(c, s, top: 0.86);
  }

  void _sunrise(Canvas c, Size s, bool detailed) {
    _glow(c, _o(s, 0.5, 0.62), _r(s, 0.9), p.artAccent, 0.28);
    _arc(c, s, _o(s, 0.5, 0.72), 0.22, math.pi, math.pi, p.artAccent, _r(s, 0.06));
    _ground(c, s, top: 0.72);
    if (detailed) {
      for (var i = 0; i < 5; i++) {
        final a = math.pi + math.pi * (i + 0.5) / 5;
        final from = _o(s, 0.5, 0.72) + Offset(math.cos(a), math.sin(a)) * _r(s, 0.28);
        final to = _o(s, 0.5, 0.72) + Offset(math.cos(a), math.sin(a)) * _r(s, 0.36);
        _line(c, from, to, p.artAccent.withValues(alpha: 0.6), _r(s, 0.012));
      }
    }
  }

  @override
  bool shouldRepaint(_ScenePainter old) => old.scene != scene || old.p != p;
}
