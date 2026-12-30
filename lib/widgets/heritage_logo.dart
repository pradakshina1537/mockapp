import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';

/// Layout orientation for [HeritageLogo].
enum HeritageLogoLayout {
  /// Compact horizontal lockup suitable for app bars and headers.
  horizontal,

  /// Stacked vertical lockup suitable for login and splash screens.
  vertical,
}

/// Reusable heritage brand emblem and wordmark for headers and login screens.
class HeritageLogo extends StatelessWidget {
  /// Creates a customizable [HeritageLogo].
  const HeritageLogo({
    this.title = 'mockapp',
    this.subtitle,
    this.layout = HeritageLogoLayout.horizontal,
    this.emblemSize = 40,
    this.showWordmark = true,
    super.key,
  });

  /// Compact header variant sized for [AppBar] titles and toolbars.
  const HeritageLogo.header({
    this.title = 'mockapp',
    this.subtitle,
    this.emblemSize = 32,
    this.showWordmark = true,
    super.key,
  }) : layout = HeritageLogoLayout.horizontal;

  /// Prominent stacked variant sized for login and onboarding headers.
  const HeritageLogo.login({
    this.title = 'mockapp',
    this.subtitle = 'Heritage & Cultural Archive',
    this.emblemSize = 72,
    this.showWordmark = true,
    super.key,
  }) : layout = HeritageLogoLayout.vertical;

  /// Primary brand name displayed next to or below the emblem.
  final String title;

  /// Optional tagline displayed beneath [title].
  final String? subtitle;

  /// Arrangement of the emblem relative to the wordmark.
  final HeritageLogoLayout layout;

  /// Square dimension of the heritage emblem in logical pixels.
  final double emblemSize;

  /// Whether to render the [title] and [subtitle] alongside the emblem.
  final bool showWordmark;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;

    final Widget emblem = Semantics(
      label: '$title heritage emblem',
      image: true,
      child: SizedBox(
        width: emblemSize,
        height: emblemSize,
        child: CustomPaint(
          painter: _HeritageEmblemPainter(
            terracotta: scheme.primary,
            deepSlate: scheme.secondary,
            antiqueGold: scheme.tertiary,
            surface: scheme.surfaceContainerLowest,
          ),
        ),
      ),
    );

    if (!showWordmark) {
      return emblem;
    }

    final bool isVertical = layout == HeritageLogoLayout.vertical;
    final TextStyle? titleStyle = isVertical
        ? theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w700,
            letterSpacing: 0.4,
            color: scheme.onSurface,
          )
        : theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w700,
            letterSpacing: 0.2,
            color: scheme.onSurface,
          );

    final TextStyle? subtitleStyle = theme.textTheme.bodySmall?.copyWith(
      color: scheme.onSurfaceVariant,
      letterSpacing: 0.3,
    );

    final Widget wordmark = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment:
          isVertical ? CrossAxisAlignment.center : CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          title,
          style: titleStyle,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        if (subtitle != null && subtitle!.isNotEmpty) ...<Widget>[
          const SizedBox(height: 2),
          Text(
            subtitle!,
            style: subtitleStyle,
            textAlign: isVertical ? TextAlign.center : TextAlign.start,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ],
    );

    if (isVertical) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          emblem,
          SizedBox(height: emblemSize * 0.2),
          wordmark,
        ],
      );
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        emblem,
        const SizedBox(width: 12),
        Flexible(child: wordmark),
      ],
    );
  }
}

class _HeritageEmblemPainter extends CustomPainter {
  const _HeritageEmblemPainter({
    required this.terracotta,
    required this.deepSlate,
    required this.antiqueGold,
    required this.surface,
  });

  final Color terracotta;
  final Color deepSlate;
  final Color antiqueGold;
  final Color surface;

  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;
    final Offset center = Offset(w / 2, h / 2);
    final double radius = math.min(w, h) / 2;

    // Outer heritage crest container in Deep Slate.
    final RRect crest = RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(radius * 0.42),
    );
    canvas.drawRRect(crest, Paint()..color = deepSlate);

    // Inner gilded frame ring in Antique Gold.
    final double inset = radius * 0.14;
    final RRect innerFrame = RRect.fromRectAndRadius(
      Rect.fromLTWH(inset, inset, w - inset * 2, h - inset * 2),
      Radius.circular(radius * 0.3),
    );
    canvas.drawRRect(
      innerFrame,
      Paint()
        ..color = antiqueGold
        ..style = PaintingStyle.stroke
        ..strokeWidth = math.max(1.2, radius * 0.08),
    );

    // Classical heritage arch silhouette in Terracotta.
    final double archWidth = w * 0.46;
    final double archLeft = center.dx - archWidth / 2;
    final double archBottom = h * 0.78;
    final double archSpringY = h * 0.48;
    final Path archPath = Path()
      ..moveTo(archLeft, archBottom)
      ..lineTo(archLeft, archSpringY)
      ..arcToPoint(
        Offset(archLeft + archWidth, archSpringY),
        radius: Radius.circular(archWidth / 2),
      )
      ..lineTo(archLeft + archWidth, archBottom)
      ..close();
    canvas.drawPath(archPath, Paint()..color = terracotta);

    // Central Antique Gold medallion / keystone.
    canvas.drawCircle(
      Offset(center.dx, h * 0.42),
      radius * 0.15,
      Paint()..color = antiqueGold,
    );

    // Base threshold plinth line in contrasting surface ink.
    canvas.drawLine(
      Offset(w * 0.24, archBottom),
      Offset(w * 0.76, archBottom),
      Paint()
        ..color = surface
        ..strokeCap = StrokeCap.round
        ..strokeWidth = math.max(1.4, radius * 0.09),
    );
  }

  @override
  bool shouldRepaint(covariant _HeritageEmblemPainter oldDelegate) {
    return terracotta != oldDelegate.terracotta ||
        deepSlate != oldDelegate.deepSlate ||
        antiqueGold != oldDelegate.antiqueGold ||
        surface != oldDelegate.surface;
  }
}
