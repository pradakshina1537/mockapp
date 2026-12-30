import 'package:flutter/foundation.dart';
import 'package:mockapp/models/scoreboard_entry.dart';

/// Ranked leaderboard container holding [ScoreboardEntry] records.
@immutable
class Scoreboard {
  /// Creates a [Scoreboard].
  Scoreboard({
    required this.id,
    required this.title,
    required List<ScoreboardEntry> entries,
    required this.updatedAt,
  }) : entries = List<ScoreboardEntry>.unmodifiable(_sortEntries(entries));

  /// Deserializes a [Scoreboard] from a JSON map.
  factory Scoreboard.fromJson(Map<String, dynamic> json) {
    final List<dynamic> rawEntries =
        json['entries'] as List<dynamic>? ?? const <dynamic>[];
    return Scoreboard(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? 'Heritage Scoreboard',
      entries: rawEntries
          .whereType<Map<String, dynamic>>()
          .map(ScoreboardEntry.fromJson)
          .toList(),
      updatedAt: DateTime.parse(
        (json['updatedAt'] ?? json['updated_at']) as String,
      ),
    );
  }

  /// Unique identifier for this scoreboard.
  final String id;

  /// Display title of the scoreboard.
  final String title;

  /// Entries sorted by highest score, then accuracy, then earliest achieved.
  final List<ScoreboardEntry> entries;

  /// Timestamp of the last scoreboard update.
  final DateTime updatedAt;

  static List<ScoreboardEntry> _sortEntries(List<ScoreboardEntry> input) {
    final List<ScoreboardEntry> sorted = List<ScoreboardEntry>.of(input);
    sorted.sort((ScoreboardEntry a, ScoreboardEntry b) {
      final int scoreCompare = b.score.compareTo(a.score);
      if (scoreCompare != 0) {
        return scoreCompare;
      }
      final int accuracyCompare = b.accuracy.compareTo(a.accuracy);
      if (accuracyCompare != 0) {
        return accuracyCompare;
      }
      return a.achievedAt.compareTo(b.achievedAt);
    });
    return sorted;
  }

  /// Returns up to [limit] top-ranked entries.
  List<ScoreboardEntry> topEntries([int limit = 10]) =>
      entries.take(limit).toList(growable: false);

  /// Returns the 1-based rank of [learnerId], or `null` if not present.
  int? rankOf(String learnerId) {
    final int index =
        entries.indexWhere((ScoreboardEntry e) => e.learnerId == learnerId);
    return index == -1 ? null : index + 1;
  }

  /// Returns a new [Scoreboard] with [entry] inserted and re-ranked.
  Scoreboard addEntry(ScoreboardEntry entry) {
    return Scoreboard(
      id: id,
      title: title,
      entries: <ScoreboardEntry>[...entries, entry],
      updatedAt: entry.achievedAt.isAfter(updatedAt) ? entry.achievedAt : updatedAt,
    );
  }

  /// Returns a copy of this [Scoreboard] with specified fields replaced.
  Scoreboard copyWith({
    String? id,
    String? title,
    List<ScoreboardEntry>? entries,
    DateTime? updatedAt,
  }) {
    return Scoreboard(
      id: id ?? this.id,
      title: title ?? this.title,
      entries: entries ?? this.entries,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  /// Serializes this [Scoreboard] to a JSON-compatible map.
  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'title': title,
      'entries': entries.map((ScoreboardEntry e) => e.toJson()).toList(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    return other is Scoreboard &&
        other.id == id &&
        other.title == title &&
        listEquals(other.entries, entries) &&
        other.updatedAt == updatedAt;
  }

  @override
  int get hashCode =>
      Object.hash(id, title, Object.hashAll(entries), updatedAt);

  @override
  String toString() {
    return 'Scoreboard(id: $id, title: $title, entries: ${entries.length})';
  }
}
