import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../l10n/strings.dart';
import '../models/sleep.dart';
import '../theme/app_theme.dart';

/// Live drawings. The scene art shows ideas; these show the user's own numbers,
/// drawn in the same hand so the app has one visual language.

/// The 24-hour dial: the shaded arc is the sleep window the app set, with the
/// two hands it actually uses, lights-out and the fixed wake time.
class WindowDial extends StatelessWidget {
  const WindowDial({
    super.key,
    required this.bedMinutes,
    required this.windowMinutes,
    this.height = 210,
    this.showWake = true,
  });

  final int bedMinutes;
  final int windowMinutes;
  final double height;
  final bool showWake;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final dial = SizedBox(
      height: height,
      width: double.infinity,
      child: CustomPaint(
        painter: _DialPainter(
          p: p,
          bedMinutes: bedMinutes,
          windowMinutes: windowMinutes,
          showWake: showWake,
        ),
      ),
    );
    return rtl ? Transform.flip(flipX: true, child: dial) : dial;
  }
}

class _DialPainter extends CustomPainter {
  _DialPainter({
    required this.p,
    required this.bedMinutes,
    required this.windowMinutes,
    required this.showWake,
  });

  final Palette p;
  final int bedMinutes;
  final int windowMinutes;
  final bool showWake;

  @override
  void paint(Canvas canvas, Size s) {
    final centre = Offset(s.width / 2, s.height * 0.56);
    final radius = math.min(s.width, s.height) * 0.36;

    // the glow behind the window, the one warm thing on the screen
    canvas.drawCircle(
      centre,
      radius * 1.5,
      Paint()
        ..shader = RadialGradient(colors: [
          p.lamp.withValues(alpha: 0.16),
          p.lamp.withValues(alpha: 0),
        ]).createShader(
            Rect.fromCircle(center: centre, radius: radius * 1.5)),
    );

    // the full day, as a quiet track
    canvas.drawCircle(
      centre,
      radius,
      Paint()
        ..color = p.line
        ..style = PaintingStyle.stroke
        ..strokeWidth = s.height * 0.035,
    );

    // midnight at the top, so the night sits at the top of the dial
    double angleFor(int minutes) =>
        -math.pi / 2 + (minutes % (24 * 60)) / (24 * 60) * 2 * math.pi;

    final start = angleFor(bedMinutes);
    final sweep = windowMinutes / (24 * 60) * 2 * math.pi;

    canvas.drawArc(
      Rect.fromCircle(center: centre, radius: radius),
      start,
      sweep,
      false,
      Paint()
        ..color = p.lamp
        ..style = PaintingStyle.stroke
        ..strokeWidth = s.height * 0.045
        ..strokeCap = StrokeCap.round,
    );

    // the hands at each end of the window
    for (final a in [start, start + sweep]) {
      final outer = centre + Offset(math.cos(a), math.sin(a)) * radius;
      final inner = centre + Offset(math.cos(a), math.sin(a)) * (radius * 0.80);
      canvas.drawLine(
        inner,
        outer,
        Paint()
          ..color = p.ink
          ..strokeWidth = s.height * 0.012
          ..strokeCap = StrokeCap.round,
      );
    }

    // a crescent inside the window: the hour the dial is about
    final moonAngle = start + sweep / 2;
    final moonAt = centre + Offset(math.cos(moonAngle), math.sin(moonAngle)) *
        (radius * 0.58);
    final r = s.height * 0.042;
    final crescent = Path.combine(
      PathOperation.difference,
      Path()..addOval(Rect.fromCircle(center: moonAt, radius: r)),
      Path()
        ..addOval(Rect.fromCircle(
          center: moonAt.translate(r * 0.42, -r * 0.30),
          radius: r * 0.92,
        )),
    );
    canvas.drawPath(crescent, Paint()..color = p.ink);

    // the tick at midnight
    canvas.drawLine(
      Offset(centre.dx, centre.dy - radius * 1.10),
      Offset(centre.dx, centre.dy - radius * 1.24),
      Paint()
        ..color = p.muted.withValues(alpha: 0.6)
        ..strokeWidth = s.height * 0.008
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(_DialPainter old) =>
      old.bedMinutes != bedMinutes ||
      old.windowMinutes != windowMinutes ||
      old.p != p;
}

/// Sleep efficiency as a half dial, with the two lines the programme steers
/// by: 85% (hold the line) and 90% (earn fifteen minutes).
class EfficiencyGauge extends StatelessWidget {
  const EfficiencyGauge({
    super.key,
    required this.value,
    this.height = 150,
    this.label,
  });

  final int value;
  final double height;
  final String? label;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final theme = Theme.of(context);
    return SizedBox(
      height: height,
      child: LayoutBuilder(builder: (context, box) {
        return Stack(
          alignment: Alignment.bottomCenter,
          children: [
            CustomPaint(
              size: Size(box.maxWidth, height),
              painter: _GaugePainter(p: p, value: value),
            ),
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    context.d('$value%'),
                    style: AppTheme.display(
                      34,
                      color: p.ink,
                      arabic: Localizations.localeOf(context).languageCode == 'ar',
                    ),
                  ),
                  if (label != null)
                    Text(label!, style: theme.textTheme.bodySmall),
                ],
              ),
            ),
          ],
        );
      }),
    );
  }
}

class _GaugePainter extends CustomPainter {
  _GaugePainter({required this.p, required this.value});
  final Palette p;
  final int value;

  @override
  void paint(Canvas canvas, Size s) {
    final centre = Offset(s.width / 2, s.height * 0.86);
    final radius = math.min(s.width * 0.42, s.height * 0.72);
    final stroke = s.height * 0.10;
    final rect = Rect.fromCircle(center: centre, radius: radius);
    canvas.drawArc(
      rect,
      math.pi,
      math.pi,
      false,
      Paint()
        ..color = p.line
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..strokeCap = StrokeCap.round,
    );
    final fraction = (value.clamp(0, 100)) / 100;
    if (fraction > 0) {
      canvas.drawArc(
        rect,
        math.pi,
        math.pi * fraction,
        false,
        Paint()
          ..color = value >= 90
              ? p.mint
              : value >= 85
                  ? p.lamp
                  : p.dawn
          ..style = PaintingStyle.stroke
          ..strokeWidth = stroke
          ..strokeCap = StrokeCap.round,
      );
    }
    // the two guide lines
    for (final v in [0.85, 0.90]) {
      final a = math.pi + math.pi * v;
      final from = centre + Offset(math.cos(a), math.sin(a)) * (radius - stroke);
      final to = centre + Offset(math.cos(a), math.sin(a)) * (radius + stroke * 0.6);
      canvas.drawLine(
        from,
        to,
        Paint()
          ..color = p.muted.withValues(alpha: 0.45)
          ..strokeWidth = 1.5,
      );
    }
  }

  @override
  bool shouldRepaint(_GaugePainter old) => old.value != value || old.p != p;
}

/// The diary as a drawing: one column per night, asleep at the bottom, awake
/// time on top, and the 85% line across it.
class NightChart extends StatelessWidget {
  const NightChart({super.key, required this.nights, this.height = 170});
  final List<SleepNight> nights;
  final double height;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return SizedBox(
      height: height,
      width: double.infinity,
      child: CustomPaint(painter: _NightPainter(p: p, nights: nights)),
    );
  }
}

class _NightPainter extends CustomPainter {
  _NightPainter({required this.p, required this.nights});
  final Palette p;
  final List<SleepNight> nights;

  @override
  void paint(Canvas canvas, Size s) {
    if (nights.isEmpty) return;
    const padX = 6.0;
    final bottom = s.height * 0.92;
    final top = s.height * 0.10;
    final n = nights.length;
    final slot = (s.width - padX * 2) / n;
    final barW = math.max(3.0, slot * 0.56);

    // the 85% line
    final lineY = bottom - (bottom - top) * 0.85;
    final dash = Paint()
      ..color = p.muted.withValues(alpha: 0.35)
      ..strokeWidth = 1;
    var x = padX;
    while (x < s.width - padX) {
      canvas.drawLine(Offset(x, lineY), Offset(x + 6, lineY), dash);
      x += 11;
    }

    for (var i = 0; i < n; i++) {
      final night = nights[i];
      final cx = padX + slot * (i + 0.5);
      final asleepFraction = night.timeInBed == 0
          ? 0.0
          : (night.timeAsleep / night.timeInBed).clamp(0.0, 1.0);
      final full = bottom - top;
      final asleepTop = bottom - full * asleepFraction;
      // time awake, above the sleep
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTRB(cx - barW / 2, top + full * 0.04, cx + barW / 2, asleepTop),
          Radius.circular(barW / 2),
        ),
        Paint()..color = p.dawn.withValues(alpha: 0.35),
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTRB(cx - barW / 2, asleepTop, cx + barW / 2, bottom),
          Radius.circular(barW / 2),
        ),
        Paint()..color = night.efficiency >= 85 ? p.lamp : p.artShape,
      );
    }
  }

  @override
  bool shouldRepaint(_NightPainter old) =>
      old.nights != nights || old.p != p;
}
