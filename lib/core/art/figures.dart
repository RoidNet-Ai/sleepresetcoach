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
    // the two guide lines, drawn inside the track so they never read as a
    // second cap on the arc
    for (final v in [0.85, 0.90]) {
      final a = math.pi + math.pi * v;
      final from = centre +
          Offset(math.cos(a), math.sin(a)) * (radius - stroke * 0.55);
      final to =
          centre + Offset(math.cos(a), math.sin(a)) * (radius + stroke * 0.45);
      canvas.drawLine(
        from,
        to,
        Paint()
          ..color = p.surface.withValues(alpha: 0.55)
          ..strokeWidth = 2,
      );
    }
  }

  @override
  bool shouldRepaint(_GaugePainter old) => old.value != value || old.p != p;
}

/// The diary as a drawing: one column per night, asleep at the bottom, awake
/// time on top, and the 85% line across it.
class NightChart extends StatelessWidget {
  const NightChart({
    super.key,
    required this.nights,
    this.height = 190,
    this.averageLabel,
    this.averageMinutes,
  });

  final List<SleepNight> nights;
  final double height;

  /// What the reference line is, already formatted ("Average 7h 10m").
  final String? averageLabel;
  final int? averageMinutes;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final theme = Theme.of(context);
    return SizedBox(
      height: height,
      width: double.infinity,
      child: CustomPaint(
        painter: _NightPainter(
          p: p,
          nights: nights,
          textDirection: Directionality.of(context),
          averageMinutes: averageMinutes,
          averageLabel: averageLabel,
          // The painter has no context, so the face comes in from the theme.
          labelStyle: theme.textTheme.labelSmall?.copyWith(
                color: p.ink,
                fontWeight: FontWeight.w700,
                fontSize: 11,
              ),
        ),
      ),
    );
  }
}

class _NightPainter extends CustomPainter {
  _NightPainter({
    required this.p,
    required this.nights,
    this.averageMinutes,
    this.averageLabel,
    this.labelStyle,
    this.textDirection = TextDirection.ltr,
  });
  final Palette p;
  final List<SleepNight> nights;
  final int? averageMinutes;
  final String? averageLabel;
  final TextStyle? labelStyle;
  final TextDirection textDirection;

  @override
  void paint(Canvas canvas, Size s) {
    if (nights.isEmpty) return;
    const padX = 8.0;
    final bottom = s.height * 0.94;
    final top = s.height * 0.06;
    final full = bottom - top;
    final n = nights.length;

    final average = averageMinutes;
    final showLine = average != null && average > 0;
    final rtl = textDirection == TextDirection.rtl;

    // The average is named on the line it describes, in a gutter at the end of
    // the line, so a height means hours without looking anywhere else.
    TextPainter? label;
    if (showLine && averageLabel != null) {
      label = TextPainter(
        text: TextSpan(text: averageLabel, style: labelStyle),
        textDirection: textDirection,
        maxLines: 1,
      )..layout();
    }
    final gutter = label == null ? 0.0 : label.width + 10;
    final left = padX + (rtl ? gutter : 0);
    final right = s.width - padX - (rtl ? 0 : gutter);
    final slot = (right - left) / n;
    final barW = math.max(4.0, slot * 0.52);

    // The tallest night sets the scale, so the bars compare nights to each
    // other: the whole bar is time in bed, the lit part is time asleep.
    var maxTib = 1;
    for (final night in nights) {
      if (night.timeInBed > maxTib) maxTib = night.timeInBed;
    }

    for (var i = 0; i < n; i++) {
      final night = nights[i];
      final cx = left + slot * (i + 0.5);
      final bedHeight = full * (night.timeInBed / maxTib);
      final asleepHeight = full * (night.timeAsleep / maxTib);
      final radius = Radius.circular(barW / 2);

      // the whole night in bed
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTRB(cx - barW / 2, bottom - bedHeight, cx + barW / 2, bottom),
          radius,
        ),
        Paint()..color = p.artShape.withValues(alpha: 0.55),
      );
      // the part that was sleep
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTRB(
              cx - barW / 2, bottom - asleepHeight, cx + barW / 2, bottom),
          radius,
        ),
        Paint()..color = night.efficiency >= 85 ? p.lamp : p.dawn,
      );
    }

    // The average, drawn across the bars and named at its own end.
    if (showLine) {
      final y = bottom - full * (average / maxTib);
      final dash = Paint()
        ..color = p.ink.withValues(alpha: 0.55)
        ..strokeWidth = 1.5;
      var x = left;
      // Whole dashes only, so the line never ends on a clipped stub.
      while (x + 7 <= right) {
        canvas.drawLine(Offset(x, y), Offset(x + 7, y), dash);
        x += 12;
      }
      if (label != null) {
        final lx = rtl ? padX : s.width - padX - label.width;
        label.paint(canvas, Offset(lx, y - label.height / 2));
      }
    }
  }

  @override
  bool shouldRepaint(_NightPainter old) =>
      old.nights != nights ||
      old.p != p ||
      old.averageMinutes != averageMinutes ||
      old.averageLabel != averageLabel ||
      old.textDirection != textDirection;
}
