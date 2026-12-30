import 'package:flutter/foundation.dart';
import 'package:mockapp/models/heritage_badge.dart';
import 'package:mockapp/models/learning_streak.dart';
import 'package:mockapp/models/quiz_attempt.dart';

/// Describes an XP-based rank tier for heritage learners.
@immutable
class HeritageRankTier {
  /// Creates a [HeritageRankTier].
  const HeritageRankTier({
    required this.title,
    required this.minXp,
  });

  /// Display title for this rank.
  final String title;

  /// Minimum cumulative XP required to reach this rank.
  final int minXp;
}

/// Ordered progression of learner rank titles from novice to grand historian.
const List<HeritageRankTier> heritageRankTiers = <HeritageRankTier>[
  HeritageRankTier(title: 'Novice Chronicler', minXp: 0),
  HeritageRankTier(title: 'Field Apprentice', minXp: 100),
  HeritageRankTier(title: 'Archive Curator', minXp: 250),
  HeritageRankTier(title: 'Heritage Steward', minXp: 500),
  HeritageRankTier(title: 'Master Antiquarian', minXp: 1000),
  HeritageRankTier(title: 'Grand Historian', minXp: 2000),
];

/// Returns the [HeritageRankTier] earned for [xp].
HeritageRankTier rankTierForXp(int xp) {
  final int normalized = xp < 0 ? 0 : xp;
  HeritageRankTier current = heritageRankTiers.first;
  for (final HeritageRankTier tier in heritageRankTiers) {
    if (normalized >= tier.minXp) {
      current = tier;
    } else {
      break;
    }
  }
  return current;
}

/// Returns the next [HeritageRankTier] above [xp], or `null` if at max rank.
HeritageRankTier? nextRankTierForXp(int xp) {
  final int normalized = xp < 0 ? 0 : xp;
  for (final HeritageRankTier tier in heritageRankTiers) {
    if (normalized < tier.minXp) {
      return tier;
    }
  }
  return null;
}

/// Progress fraction in `[0.0, 1.0]` toward the next rank tier.
double rankProgressForXp(int xp) {
  final int normalized = xp < 0 ? 0 : xp;
  final HeritageRankTier current = rankTierForXp(normalized);
  final HeritageRankTier? next = nextRankTierForXp(normalized);
  if (next == null) {
    return 1.0;
  }
  final int span = next.minXp - current.minXp;
  if (span <= 0) {
    return 1.0;
  }
  return ((normalized - current.minXp) / span).clamp(0.0, 1.0);
}

/// Base catalog of achievement badges unlocked by exploration, streaks, and
/// quiz mastery.
const List<HeritageBadge> heritageBadgeCatalog = <HeritageBadge>[
  HeritageBadge(
    id: 'badge-first-study',
    title: 'First Footstep',
    description: 'Study your first curated heritage topic.',
    iconName: 'menu_book',
    tier: HeritageBadgeTier.bronze,
    requiredPoints: 0,
  ),
  HeritageBadge(
    id: 'badge-scholar-5',
    title: 'Wandering Scholar',
    description: 'Study 5 curated heritage topics.',
    iconName: 'explore',
    tier: HeritageBadgeTier.silver,
    requiredPoints: 0,
  ),
  HeritageBadge(
    id: 'badge-scholar-20',
    title: 'Keeper of Annals',
    description: 'Study 20 curated heritage topics.',
    iconName: 'account_balance',
    tier: HeritageBadgeTier.gold,
    requiredPoints: 0,
  ),
  HeritageBadge(
    id: 'badge-curator-5',
    title: 'Bookmark Curator',
    description: 'Bookmark 5 heritage topics for quick review.',
    iconName: 'bookmark',
    tier: HeritageBadgeTier.bronze,
    requiredPoints: 0,
  ),
  HeritageBadge(
    id: 'badge-first-quiz',
    title: 'Trial Initiated',
    description: 'Complete your first heritage quiz session.',
    iconName: 'quiz',
    tier: HeritageBadgeTier.bronze,
    requiredPoints: 0,
  ),
  HeritageBadge(
    id: 'badge-perfect-quiz',
    title: 'Flawless Recall',
    description: 'Achieve 100% accuracy in a completed quiz.',
    iconName: 'verified',
    tier: HeritageBadgeTier.gold,
    requiredPoints: 0,
  ),
  HeritageBadge(
    id: 'badge-streak-3',
    title: 'Three-Day Ember',
    description: 'Maintain a 3-day heritage learning streak.',
    iconName: 'local_fire_department',
    tier: HeritageBadgeTier.silver,
    requiredPoints: 0,
  ),
  HeritageBadge(
    id: 'badge-streak-7',
    title: 'Eternal Flame',
    description: 'Maintain a 7-day heritage learning streak.',
    iconName: 'whatshot',
    tier: HeritageBadgeTier.obsidian,
    requiredPoints: 0,
  ),
  HeritageBadge(
    id: 'badge-xp-250',
    title: 'Archive Curator',
    description: 'Reach 250 cumulative heritage XP.',
    iconName: 'military_tech',
    tier: HeritageBadgeTier.silver,
    requiredPoints: 250,
  ),
  HeritageBadge(
    id: 'badge-xp-1000',
    title: 'Master Antiquarian',
    description: 'Reach 1,000 cumulative heritage XP.',
    iconName: 'workspace_premium',
    tier: HeritageBadgeTier.obsidian,
    requiredPoints: 1000,
  ),
];

/// Evaluates all [heritageBadgeCatalog] awards against learner progress metrics
/// and already-persisted [previouslyEarnedIds].
List<HeritageBadge> evaluateHeritageBadges({
  required int xp,
  required int studiedTopicsCount,
  required int bookmarksCount,
  required List<QuizAttempt> attempts,
  required LearningStreak streak,
  Set<String> previouslyEarnedIds = const <String>{},
  DateTime? evaluationTime,
}) {
  final DateTime now = (evaluationTime ?? DateTime.now()).toUtc();
  final bool hasPerfectAttempt = attempts.any(
    (QuizAttempt a) => a.totalQuestions > 0 && a.accuracy >= 1.0,
  );
  final int bestStreak = streak.longestStreak > streak.currentStreak
      ? streak.longestStreak
      : streak.currentStreak;

  bool isEarned(String badgeId) {
    if (previouslyEarnedIds.contains(badgeId)) {
      return true;
    }
    return switch (badgeId) {
      'badge-first-study' => studiedTopicsCount >= 1,
      'badge-scholar-5' => studiedTopicsCount >= 5,
      'badge-scholar-20' => studiedTopicsCount >= 20,
      'badge-curator-5' => bookmarksCount >= 5,
      'badge-first-quiz' => attempts.isNotEmpty,
      'badge-perfect-quiz' => hasPerfectAttempt,
      'badge-streak-3' => bestStreak >= 3,
      'badge-streak-7' => bestStreak >= 7,
      'badge-xp-250' => xp >= 250,
      'badge-xp-1000' => xp >= 1000,
      _ => false,
    };
  }

  return heritageBadgeCatalog.map((HeritageBadge badge) {
    if (isEarned(badge.id)) {
      return badge.copyWith(unlockedAt: badge.unlockedAt ?? now);
    }
    return badge;
  }).toList(growable: false);
}
