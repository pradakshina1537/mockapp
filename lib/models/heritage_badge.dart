import 'package:flutter/foundation.dart';

/// Rarity tiers for [HeritageBadge] milestones.
enum HeritageBadgeTier {
  bronze,
  silver,
  gold,
  obsidian;

  /// Parses a [HeritageBadgeTier] from a serialized string, defaulting to
  /// [HeritageBadgeTier.bronze].
  static HeritageBadgeTier fromName(String? value) {
    final String normalized = (value ?? '').trim().toLowerCase();
    return HeritageBadgeTier.values.firstWhere(
      (HeritageBadgeTier tier) => tier.name.toLowerCase() == normalized,
      orElse: () => HeritageBadgeTier.bronze,
    );
  }
}

/// Achievement award earned through heritage exploration and quizzes.
@immutable
class HeritageBadge {
  /// Creates a [HeritageBadge].
  const HeritageBadge({
    required this.id,
    required this.title,
    required this.description,
    required this.iconName,
    this.tier = HeritageBadgeTier.bronze,
    this.requiredPoints = 0,
    this.unlockedAt,
  });

  /// Deserializes a [HeritageBadge] from a JSON map.
  factory HeritageBadge.fromJson(Map<String, dynamic> json) {
    final String? unlockedRaw =
        (json['unlockedAt'] ?? json['unlocked_at']) as String?;
    return HeritageBadge(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      description: json['description'] as String? ?? '',
      iconName: (json['iconName'] ?? json['icon_name'] ?? 'badge') as String,
      tier: HeritageBadgeTier.fromName(json['tier'] as String?),
      requiredPoints:
          (json['requiredPoints'] ?? json['required_points'] ?? 0) as int,
      unlockedAt:
          unlockedRaw == null ? null : DateTime.parse(unlockedRaw),
    );
  }

  /// Unique badge identifier.
  final String id;

  /// Short badge name.
  final String title;

  /// Criteria or lore description for earning the badge.
  final String description;

  /// Semantic icon identifier mapped in the presentation layer.
  final String iconName;

  /// Achievement tier ([HeritageBadgeTier]).
  final HeritageBadgeTier tier;

  /// Points threshold associated with this badge.
  final int requiredPoints;

  /// Timestamp when the badge was unlocked, or `null` if still locked.
  final DateTime? unlockedAt;

  /// Whether the badge has been unlocked.
  bool get isUnlocked => unlockedAt != null;

  /// Returns a copy of this [HeritageBadge] with specified fields replaced.
  HeritageBadge copyWith({
    String? id,
    String? title,
    String? description,
    String? iconName,
    HeritageBadgeTier? tier,
    int? requiredPoints,
    DateTime? unlockedAt,
    bool clearUnlockedAt = false,
  }) {
    return HeritageBadge(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      iconName: iconName ?? this.iconName,
      tier: tier ?? this.tier,
      requiredPoints: requiredPoints ?? this.requiredPoints,
      unlockedAt: clearUnlockedAt ? null : (unlockedAt ?? this.unlockedAt),
    );
  }

  /// Serializes this [HeritageBadge] to a JSON-compatible map.
  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'title': title,
      'description': description,
      'iconName': iconName,
      'tier': tier.name,
      'requiredPoints': requiredPoints,
      if (unlockedAt != null) 'unlockedAt': unlockedAt!.toIso8601String(),
    };
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    return other is HeritageBadge &&
        other.id == id &&
        other.title == title &&
        other.description == description &&
        other.iconName == iconName &&
        other.tier == tier &&
        other.requiredPoints == requiredPoints &&
        other.unlockedAt == unlockedAt;
  }

  @override
  int get hashCode => Object.hash(
        id,
        title,
        description,
        iconName,
        tier,
        requiredPoints,
        unlockedAt,
      );

  @override
  String toString() {
    return 'HeritageBadge(id: $id, title: $title, tier: ${tier.name}, unlocked: $isUnlocked)';
  }
}
