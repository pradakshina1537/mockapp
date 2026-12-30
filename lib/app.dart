import 'package:material_ui/material_ui.dart';
import 'package:mockapp/theme/app_theme.dart';
import 'package:mockapp/theme/heritage_feedback.dart';
import 'package:mockapp/theme/theme_controller.dart';
import 'package:mockapp/widgets/heritage_logo.dart';

/// Root widget for MockApp, wired to Material 3 light/dark themes and
/// [SharedPreferences]-backed theme persistence.
class MockApp extends StatelessWidget {
  /// Creates the root [MockApp].
  const MockApp({required this.themeController, super.key});

  /// Controller managing persisted [ThemeMode].
  final ThemeController themeController;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: themeController,
      builder: (BuildContext context, Widget? child) {
        return MaterialApp(
          title: 'mockapp',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: themeController.themeMode,
          home: ThemeShowcasePage(themeController: themeController),
        );
      },
    );
  }
}

/// Interactive Material 3 theme showcase displaying the Terracotta, Deep Slate,
/// Antique Gold, Parchment/Charcoal surface, and [HeritageFeedback] palettes.
class ThemeShowcasePage extends StatelessWidget {
  /// Creates [ThemeShowcasePage].
  const ThemeShowcasePage({required this.themeController, super.key});

  /// Controller used to switch and persist the active [ThemeMode].
  final ThemeController themeController;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final HeritageFeedback feedback = HeritageFeedback.of(context);
    final bool isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const HeritageLogo.header(title: 'mockapp'),
        actions: <Widget>[
          IconButton(
            tooltip: isDark ? 'Switch to Light Theme' : 'Switch to Dark Theme',
            onPressed: () => themeController.toggleDarkLight(
              MediaQuery.platformBrightnessOf(context),
            ),
            icon: Icon(isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: <Widget>[
          const Center(
            child: Padding(
              padding: EdgeInsets.only(bottom: 20),
              child: HeritageLogo.login(
                title: 'mockapp',
                subtitle: 'Heritage & Cultural Archive',
              ),
            ),
          ),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text('Appearance', style: theme.textTheme.titleMedium),
                  const SizedBox(height: 4),
                  Text(
                    isDark
                        ? 'Charcoal surface with Terracotta, Deep Slate & Antique Gold'
                        : 'Parchment surface with Terracotta, Deep Slate & Antique Gold',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 16),
                  SegmentedButton<ThemeMode>(
                    segments: const <ButtonSegment<ThemeMode>>[
                      ButtonSegment<ThemeMode>(
                        value: ThemeMode.system,
                        label: Text('System'),
                        icon: Icon(Icons.brightness_auto_outlined),
                      ),
                      ButtonSegment<ThemeMode>(
                        value: ThemeMode.light,
                        label: Text('Light'),
                        icon: Icon(Icons.light_mode_outlined),
                      ),
                      ButtonSegment<ThemeMode>(
                        value: ThemeMode.dark,
                        label: Text('Dark'),
                        icon: Icon(Icons.dark_mode_outlined),
                      ),
                    ],
                    selected: <ThemeMode>{themeController.themeMode},
                    onSelectionChanged: (Set<ThemeMode> selection) {
                      themeController.setThemeMode(selection.first);
                    },
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text('Core Palette', style: theme.textTheme.titleMedium),
          const SizedBox(height: 12),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: <Widget>[
              _PaletteTile(
                label: 'Terracotta',
                role: 'Primary',
                color: scheme.primary,
                onColor: scheme.onPrimary,
              ),
              _PaletteTile(
                label: 'Deep Slate',
                role: 'Secondary',
                color: scheme.secondary,
                onColor: scheme.onSecondary,
              ),
              _PaletteTile(
                label: 'Antique Gold',
                role: 'Tertiary',
                color: scheme.tertiary,
                onColor: scheme.onTertiary,
              ),
              _PaletteTile(
                label: isDark ? 'Charcoal' : 'Parchment',
                role: 'Surface',
                color: scheme.surfaceContainerHighest,
                onColor: scheme.onSurface,
              ),
            ],
          ),
          const SizedBox(height: 20),
          Text('Heritage Feedback', style: theme.textTheme.titleMedium),
          const SizedBox(height: 12),
          _FeedbackBanner(
            icon: Icons.check_circle_outline,
            title: 'Success',
            description: 'Theme preference saved cleanly.',
            accent: feedback.success,
            container: feedback.successContainer,
            onContainer: feedback.onSuccessContainer,
          ),
          const SizedBox(height: 8),
          _FeedbackBanner(
            icon: Icons.warning_amber_rounded,
            title: 'Warning',
            description: 'Review contrast before adjusting tokens.',
            accent: feedback.warning,
            container: feedback.warningContainer,
            onContainer: feedback.onWarningContainer,
          ),
          const SizedBox(height: 8),
          _FeedbackBanner(
            icon: Icons.info_outline,
            title: 'Info',
            description: 'Material 3 active across Android and Web.',
            accent: feedback.info,
            container: feedback.infoContainer,
            onContainer: feedback.onInfoContainer,
          ),
          const SizedBox(height: 8),
          _FeedbackBanner(
            icon: Icons.error_outline,
            title: 'Error',
            description: 'Heritage crimson highlights destructive states.',
            accent: feedback.error,
            container: feedback.errorContainer,
            onContainer: feedback.onErrorContainer,
          ),
          const SizedBox(height: 20),
          Row(
            children: <Widget>[
              FilledButton(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Terracotta primary action triggered.'),
                    ),
                  );
                },
                child: const Text('Primary Action'),
              ),
              const SizedBox(width: 12),
              OutlinedButton(
                onPressed: () {},
                child: const Text('Secondary Action'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PaletteTile extends StatelessWidget {
  const _PaletteTile({
    required this.label,
    required this.role,
    required this.color,
    required this.onColor,
  });

  final String label;
  final String role;
  final Color color;
  final Color onColor;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Container(
      width: 160,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: theme.colorScheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            role,
            style: theme.textTheme.labelSmall?.copyWith(color: onColor),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: theme.textTheme.titleSmall?.copyWith(color: onColor),
          ),
        ],
      ),
    );
  }
}

class _FeedbackBanner extends StatelessWidget {
  const _FeedbackBanner({
    required this.icon,
    required this.title,
    required this.description,
    required this.accent,
    required this.container,
    required this.onContainer,
  });

  final IconData icon;
  final String title;
  final String description;
  final Color accent;
  final Color container;
  final Color onContainer;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: container,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: accent.withValues(alpha: 0.45)),
      ),
      child: Row(
        children: <Widget>[
          Icon(icon, color: accent),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  title,
                  style: theme.textTheme.labelLarge?.copyWith(color: onContainer),
                ),
                Text(
                  description,
                  style: theme.textTheme.bodySmall?.copyWith(color: onContainer),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
