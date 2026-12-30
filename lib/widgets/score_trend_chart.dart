import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:mockapp/models/quiz_attempt.dart';
import 'package:mockapp/theme/heritage_feedback.dart';

/// Visualizes recent quiz accuracy trends as a Material 3 custom-painted
/// line and area chart.
class ScoreTrendChart extends StatelessWidget {
  /// Creates a [ScoreTrendChart].
  const ScoreTrendChart({
    required this.attempts,
    this.maxPoints = 10,
    super.key,
  });

  /// Chronological list of quiz attempts to chart.
  final List<QuizAttempt> attempts;

  /// Maximum number of recent scored attempts to display.
  final int maxPoints;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final HeritageFeedback feedback = HeritageFeedback.of(context);

    final List<QuizAttempt> scored = attempts
        .where((QuizAttempt a) => a.totalQuestions > 0)
        .toList(growable: false);
    final List<QuizAttempt> recent = scored.length > maxPoints
        ? scored.sublist(scored.length - maxPoints)
        : scored;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: <Widget>[
                Text('Score Accuracy Trend', style: theme.textTheme.titleMedium),
                if (recent.isNotEmpty)
                  Chip(
                    label: Text(
                      'Latest: ${(recent.last.accuracy * 100).round()}%',
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            if (recent.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 24),
                child: Center(
                  child: Text(
                    'Complete a quiz to visualize your accuracy trend.',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ),
              )
            else ...<Widget>[
              SizedBox(
                height: 150,
                width: double.infinity,
                child: CustomPaint(
                  painter: _ScoreTrendPainter(
                    accuracies: recent
                        .map((QuizAttempt a) => a.accuracy)
                        .toList(growable: false),
                    lineColor: scheme.primary,
                    fillColor: scheme.primary.withValues(alpha: 0.16),
                    pointColor: feedback.success,
                    gridColor: scheme.outlineVariant,
                    labelColor: scheme.onSurfaceVariant,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  Text(
                    'Last ${recent.length} quiz${recent.length == 1 ? '' : 'zes'}',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  Text(
                    'Avg: ${_averagePercent(recent)}%',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: scheme.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  int _averagePercent(List<QuizAttempt> items) {
    final double sum =
        items.fold<double>(0.0, (double prev, QuizAttempt a) => prev + a.accuracy);
    return ((sum / items.length) * 100).round();
  }
}

class _ScoreTrendPainter extends CustomPainter {
  const _ScoreTrendPainter({
    required this.accuracies,
    required this.lineColor,
    required this.fillColor,
    required this.pointColor,
    required this.gridColor,
    required this.labelColor,
  });

  final List<double> accuracies;
  final Color lineColor;
  final Color fillColor;
  final Color pointColor;
  final Color gridColor;
  final Color labelColor;

  @override
  void paint(Canvas canvas, Size size) {
    const double leftPad = 36;
    const double rightPad = 12;
    const double topPad = 10;
    const double bottomPad = 14;

    final double chartWidth = math.max(1.0, size.width - leftPad - rightPad);
    final double chartHeight = math.max(1.0, size.height - topPad - bottomPad);

    final Paint gridPaint = Paint()
      ..color = gridColor
      ..strokeWidth = 1;

    for (final double frac in <double>[0.0, 0.5, 1.0]) {
      final double y = topPad + chartHeight * (1.0 - frac);
      canvas.drawLine(
        Offset(leftPad, y),
        Offset(leftPad + chartWidth, y),
        gridPaint,
      );

      final TextPainter tp = TextPainter(
        text: TextSpan(
          text: '${(frac * 100).round()}%',
          style: TextStyle(color: labelColor, fontSize: 10),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(0, y - tp.height / 2));
    }

    final List<Offset> points = <Offset>[];
    for (int i = 0; i < accuracies.length; i++) {
      final double x = accuracies.length == 1
          ? leftPad + chartWidth / 2
          : leftPad + (chartWidth * i / (accuracies.length - 1));
      final double y =
          topPad + chartHeight * (1.0 - accuracies[i].clamp(0.0, 1.0));
      points.add(Offset(x, y));
    }

    if (points.length >= 2) {
      final Path area = Path()
        ..moveTo(points.first.dx, topPad + chartHeight);
      for (final Offset p in points) {
        area.lineTo(p.dx, p.dy);
      }
      area
        ..lineTo(points.last.dx, topPad + chartHeight)
        ..close();
      canvas.drawPath(area, Paint()..color = fillColor);

      final Path line = Path()..moveTo(points.first.dx, points.first.dy);
      for (int i = 1; i < points.length; i++) {
        line.lineTo(points[i].dx, points[i].dy);
      }
      canvas.drawPath(
        line,
        Paint()
          ..color = lineColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.6
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
      );
    }

    for (final Offset p in points) {
      canvas.drawCircle(p, 5, Paint()..color = pointColor);
      canvas.drawCircle(
        p,
        2.2,
        Paint()..color = Colors.white,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _ScoreTrendPainter oldDelegate) {
    return accuracies != oldDelegate.accuracies ||
        lineColor != oldDelegate.lineColor ||
        gridColor != oldDelegate.gridColor;
  }
}
