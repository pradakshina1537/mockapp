import 'package:material_ui/material_ui.dart';
import 'package:mockapp/models/category_mastery.dart';
import 'package:mockapp/theme/heritage_feedback.dart';

/// Card visualizing a single heritage domain's study and quiz mastery progress.
class CategoryMasteryCard extends StatelessWidget {
  /// Creates a [CategoryMasteryCard].
  const CategoryMasteryCard({
    required this.mastery,
    this.onTap,
    super.key,
  });

  /// Computed mastery metrics for the heritage domain.
  final CategoryMastery mastery;

  /// Optional tap handler (e.g., to open topics or launch a category quiz).
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final HeritageFeedback feedback = HeritageFeedback.of(context);
    final int pct = mastery.masteryPercentage;
    final Color barColor = pct >= 80
        ? feedback.success
        : (pct >= 40 ? scheme.primary : scheme.tertiary);

    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          mastery.domain.region,
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          mastery.domain.name,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Chip(
                    label: Text(
                      '$pct%',
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: barColor,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              LinearProgressIndicator(
                value: mastery.masteryScore,
                minHeight: 7,
                color: barColor,
                backgroundColor: scheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(8),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: <Widget>[
                  Text(
                    'Topics: ${mastery.studiedTopics}/${mastery.totalTopics}',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  Text(
                    '•',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  Text(
                    mastery.quizAnswered == 0
                        ? 'Quiz: Not attempted'
                        : 'Quiz: ${mastery.quizCorrect}/${mastery.quizAnswered} (${(mastery.quizAccuracy * 100).round()}%)',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
