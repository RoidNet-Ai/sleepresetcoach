import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// Drawn diagrams for sleep. One style across the app: a single accent stroke
/// on the card colour, labels left out (the text next to it says the words), and
/// every drawing mirrored in Arabic so it reads with the text.
enum SleepFigure { window, efficiency, cycles, windDown, worry }

/// The figure each stage of the programme is about.
SleepFigure figureForStage(int stage) => switch (stage) {
      1 => SleepFigure.cycles,
      2 => SleepFigure.window,
      3 => SleepFigure.efficiency,
      4 => SleepFigure.worry,
      _ => SleepFigure.windDown,
    };

class SleepArt extends StatelessWidget {
  const SleepArt({super.key, required this.figure, this.height = 150});
  final SleepFigure figure;
  final double height;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final art = SizedBox(
      height: height,
      width: double.infinity,
      child: CustomPaint(
          painter: _SleepPainter(
          figure: figure,
          ink: theme.colorScheme.primary,
          faint: theme.colorScheme.primary.withValues(alpha: 0.18),
          card: theme.colorScheme.surface,
        ),
      ),
    );
    return rtl ? Transform.flip(flipX: true, child: art) : art;
  }
}

class _SleepPainter extends CustomPainter {
  _SleepPainter({
    required this.figure,
    required this.ink,
    required this.faint,
    required this.card,
  });

  final SleepFigure figure;
  final Color ink;
  final Color faint;
  final Color card;

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = Paint()
      ..color = ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.height * 0.022
      ..strokeCap = StrokeCap.round;
    final fill = Paint()..color = faint;

    switch (figure) {
      case SleepFigure.window:
        _window(canvas, size, stroke, fill);
      case SleepFigure.efficiency:
        _efficiency(canvas, size, stroke, fill);
      case SleepFigure.cycles:
        _cycles(canvas, size, stroke, fill);
      case SleepFigure.windDown:
        _windDown(canvas, size, stroke, fill);
      case SleepFigure.worry:
        _worry(canvas, size, stroke, fill);
    }
  }

  /// A 24-hour dial with the sleep window drawn as the shaded arc, and the two
  /// hands the app actually sets: lights out and the fixed wake time.
  void _window(Canvas c, Size s, Paint stroke, Paint fill) {
    final centre = Offset(s.width * 0.5, s.height * 0.56);
    final r = math.min(s.width, s.height) * 0.34;
    c.drawCircle(centre, r, stroke);
    // the window: 23:00 to 07:00, a third of the dial
    final start = -math.pi / 2 - math.pi * (1 / 24) * 2;
    final sweep = math.pi * 2 * (8 / 24);
    final path = Path()
      ..addArc(Rect.fromCircle(center: centre, radius: r), start, sweep)
      ..arcTo(Rect.fromCircle(center: centre, radius: r * 0.72), start + sweep,
          -sweep, false)
      ..close();
    c.drawPath(path, fill);
    // the hands
    for (final angle in [start, start + sweep]) {
      c.drawLine(
        centre,
        centre + Offset(math.cos(angle) * r, math.sin(angle) * r),
        stroke,
      );
      c.drawCircle(
          centre + Offset(math.cos(angle) * r, math.sin(angle) * r), 3.5, stroke);
    }
    // the small tick at the top, midnight
    c.drawLine(Offset(centre.dx, centre.dy - r - 6),
        Offset(centre.dx, centre.dy - r + 4), stroke);
  }

  /// A gauge with the two lines the programme steers by: 85% and 90%.
  void _efficiency(Canvas c, Size s, Paint stroke, Paint fill) {
    final left = s.width * 0.12;
    final right = s.width * 0.88;
    final top = s.height * 0.30;
    final bottom = s.height * 0.78;
    // the track
    c.drawRRect(
      RRect.fromRectAndRadius(
          Rect.fromLTRB(left, bottom - 18, right, bottom), const Radius.circular(9)),
      fill,
    );
    // 85 and 90 markers
    for (final v in [0.85, 0.90]) {
      final x = left + (right - left) * v;
      c.drawLine(Offset(x, bottom - 40), Offset(x, bottom + 8), stroke);
    }
    // a filled bar at 90%
    c.drawRRect(
      RRect.fromRectAndRadius(
          Rect.fromLTRB(left, bottom - 18, left + (right - left) * 0.90, bottom),
          const Radius.circular(9)),
      Paint()..color = ink,
    );
    // the arrow up: the window grows
    c.drawLine(Offset(right - 26, top + 26), Offset(right - 26, top), stroke);
    c.drawLine(Offset(right - 26, top), Offset(right - 36, top + 12), stroke);
    c.drawLine(Offset(right - 26, top), Offset(right - 16, top + 12), stroke);
  }

  /// A hypnogram: the night as the shape it really has, awake on top, deep
  /// sleep at the bottom.
  void _cycles(Canvas c, Size s, Paint stroke, Paint fill) {
    final left = s.width * 0.12;
    final right = s.width * 0.88;
    final top = s.height * 0.26;
    final bottom = s.height * 0.78;
    for (var i = 0; i <= 3; i++) {
      final y = top + (bottom - top) * (i / 3);
      c.drawLine(Offset(left, y), Offset(right, y), Paint()
        ..color = faint
        ..strokeWidth = 1);
    }
    final path = Path()..moveTo(left, top);
    final steps = [0.30, 0.66, 0.34, 0.90, 0.52, 0.98, 0.70, 0.28];
    for (var i = 0; i < steps.length; i++) {
      final x = left + (right - left) * ((i + 0.5) / steps.length);
      final y = top + (bottom - top) * steps[i];
      path.lineTo(x, y);
      if (i < steps.length - 1) {
        final nx = left + (right - left) * ((i + 1.5) / steps.length);
        path.lineTo(nx, y);
      }
    }
    c.drawPath(path, stroke);
  }

  /// Three steps before the window opens, each a bar that shortens.
  void _windDown(Canvas c, Size s, Paint stroke, Paint fill) {
    final left = s.width * 0.18;
    final top = s.height * 0.28;
    final widths = [0.62, 0.46, 0.30];
    for (var i = 0; i < widths.length; i++) {
      final y = top + i * s.height * 0.16;
      c.drawCircle(Offset(left, y), 6, stroke);
      c.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTRB(left + 18, y - 5, left + 18 + (s.width * 0.5) * widths[i], y + 5),
          const Radius.circular(5),
        ),
        fill,
      );
    }
    // the door to the window
    c.drawLine(Offset(s.width * 0.82, top - 6),
        Offset(s.width * 0.82, top + s.height * 0.36), stroke);
    c.drawLine(Offset(s.width * 0.76, top + s.height * 0.36),
        Offset(s.width * 0.88, top + s.height * 0.36), stroke);
  }

  /// The 3 a.m. mind: a thought that arrives as a loop, and the paper it goes
  /// on instead.
  void _worry(Canvas c, Size s, Paint stroke, Paint fill) {
    final centre = Offset(s.width * 0.34, s.height * 0.52);
    final r = s.height * 0.22;
    // the loop
    c.drawArc(Rect.fromCircle(center: centre, radius: r), 0.4, 5.2, false, stroke);
    c.drawCircle(centre, 3.5, stroke);
    // the page
    final page = Rect.fromLTRB(
        s.width * 0.60, s.height * 0.30, s.width * 0.88, s.height * 0.74);
    c.drawRRect(
        RRect.fromRectAndRadius(page, const Radius.circular(6)), stroke);
    for (var i = 0; i < 3; i++) {
      final y = page.top + 16 + i * 16;
      c.drawLine(Offset(page.left + 10, y), Offset(page.right - 10, y), Paint()
        ..color = faint
        ..strokeWidth = 2);
    }
  }

  @override
  bool shouldRepaint(_SleepPainter old) =>
      old.figure != figure || old.ink != ink || old.card != card;
}
