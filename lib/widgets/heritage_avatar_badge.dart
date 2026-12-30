import 'package:material_ui/material_ui.dart';
import 'package:mockapp/models/learner_profile.dart';

/// Maps each of the 6 [HeritageAvatar] options to an icon and renders a
/// themed circular badge.
class HeritageAvatarBadge extends StatelessWidget {
  /// Creates a [HeritageAvatarBadge].
  const HeritageAvatarBadge({
    required this.avatar,
    this.radius = 20,
    this.selected = false,
    super.key,
  });

  /// Selected [HeritageAvatar].
  final HeritageAvatar avatar;

  /// Circle radius in logical pixels.
  final double radius;

  /// Highlights the avatar border when selected in pickers.
  final bool selected;

  /// Returns the Material icon matching [avatar].
  static IconData iconFor(HeritageAvatar avatar) {
    return switch (avatar) {
      HeritageAvatar.terracottaVessel => Icons.museum_outlined,
      HeritageAvatar.antiqueCompass => Icons.explore_outlined,
      HeritageAvatar.stoneArch => Icons.account_balance_outlined,
      HeritageAvatar.scrollKeeper => Icons.menu_book_outlined,
      HeritageAvatar.laurelCrest => Icons.military_tech_outlined,
      HeritageAvatar.gildedLantern => Icons.light_mode_outlined,
    };
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final Color background =
        selected ? scheme.primaryContainer : scheme.secondaryContainer;
    final Color foreground =
        selected ? scheme.onPrimaryContainer : scheme.onSecondaryContainer;

    return Container(
      width: radius * 2,
      height: radius * 2,
      decoration: BoxDecoration(
        color: background,
        shape: BoxShape.circle,
        border: Border.all(
          color: selected ? scheme.primary : scheme.outlineVariant,
          width: selected ? 2.2 : 1,
        ),
      ),
      child: Icon(
        iconFor(avatar),
        size: radius * 1.05,
        color: foreground,
      ),
    );
  }
}
