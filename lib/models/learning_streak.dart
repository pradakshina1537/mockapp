import 'package:flutter/foundation.dart';

/// Tracks consecutive days of heritage study or quiz activity.
@immutable
class LearningStreak {
  /// Creates a [LearningStreak].
  const LearningStreak({
    this.currentStreak = 0,
    this.longestStreak = 0,
    this.lastActivityDate,
  });

  /// Deserializes a [LearningStreak] from a JSON map.
  factory LearningStreak.fromJson(Map<String, dynamic> json) {
    final String? rawDate =
        (json['lastActivityDate'] ?? json['last_activity_date']) as String?;
    return LearningStreak(
      currentStreak:
          (json['currentStreak'] ?? json['current_streak'] ?? 0) as int,
      longestStreak:
          (json['longestStreak'] ?? json['longest_streak'] ?? 0) as int,
      lastActivityDate: rawDate == null ? null : DateTime.tryParse(rawDate),
    );
  }

  /// Empty initial streak state.
  static const LearningStreak empty = LearningStreak();

  /// Active consecutive-day count.
  final int currentStreak;

  /// Highest consecutive-day count achieved.
  final int longestStreak;

  /// Calendar date (UTC date-only or timestamp) of the most recent activity.
  final DateTime? lastActivityDate;

  /// Returns an updated [LearningStreak] after recording activity on [date].
  ///
  /// - Same calendar day leaves [currentStreak] unchanged.
  /// - Next calendar day increments [currentStreak] by 1.
  /// - Gap of 2+ days (or first activity) resets [currentStreak] to 1.
  LearningStreak recordActivity([DateTime? date]) {
    final DateTime now = (date ?? DateTime.now()).toUtc();
    final DateTime today = DateTime.utc(now.year, now.month, now.day);

    if (lastActivityDate == null) {
      return LearningStreak(
        currentStreak: 1,
        longestStreak: longestStreak < 1 ? 1 : longestStreak,
        lastActivityDate: today,
      );
    }

    final DateTime lastUtc = lastActivityDate!.toUtc();
    final DateTime lastDay =
        DateTime.utc(lastUtc.year, lastUtc.month, lastUtc.day);
    final int dayDiff = today.difference(lastDay).inDays;

    if (dayDiff <= 0) {
      return this;
    }

    final int nextCurrent = dayDiff == 1 ? currentStreak + 1 : 1;
    final int nextLongest =
        nextCurrent > longestStreak ? nextCurrent : longestStreak;

    return LearningStreak(
      currentStreak: nextCurrent,
      longestStreak: nextLongest,
      lastActivityDate: today,
    );
  }

  /// Serializes this [LearningStreak] to a JSON-compatible map.
  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'currentStreak': currentStreak,
      'longestStreak': longestStreak,
      if (lastActivityDate != null)
        'lastActivityDate': lastActivityDate!.toIso8601String(),
    };
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    return other is LearningStreak &&
        other.currentStreak == currentStreak &&
        other.longestStreak == longestStreak &&
        other.lastActivityDate == lastActivityDate;
  }

  @override
  int get hashCode =>
      Object.hash(currentStreak, longestStreak, lastActivityDate);

  @override
  String toString() {
    return 'LearningStreak(current: $currentStreak, longest: $longestStreak)';
  }
}
