import 'package:flutter/foundation.dart';

/// Six heritage-themed avatar choices available to learners and guests.
enum HeritageAvatar {
  terracottaVessel(label: 'Terracotta Vessel', assetKey: 'avatar_terracotta_vessel'),
  antiqueCompass(label: 'Antique Compass', assetKey: 'avatar_antique_compass'),
  stoneArch(label: 'Stone Arch', assetKey: 'avatar_stone_arch'),
  scrollKeeper(label: 'Scroll Keeper', assetKey: 'avatar_scroll_keeper'),
  laurelCrest(label: 'Laurel Crest', assetKey: 'avatar_laurel_crest'),
  gildedLantern(label: 'Gilded Lantern', assetKey: 'avatar_gilded_lantern');

  const HeritageAvatar({
    required this.label,
    required this.assetKey,
  });

  /// Human-readable avatar title.
  final String label;

  /// Stable identifier for rendering or asset lookup.
  final String assetKey;

  /// Parses a [HeritageAvatar] from its enum name or [assetKey], defaulting
  /// to [HeritageAvatar.terracottaVessel].
  static HeritageAvatar fromName(String? value) {
    final String normalized = (value ?? '').trim().toLowerCase();
    return HeritageAvatar.values.firstWhere(
      (HeritageAvatar avatar) =>
          avatar.name.toLowerCase() == normalized ||
          avatar.assetKey.toLowerCase() == normalized,
      orElse: () => HeritageAvatar.terracottaVessel,
    );
  }
}

/// Profile for an authenticated learner or guest session, supporting 6
/// [HeritageAvatar] options, an optional 4-digit PIN, and JSON serialization.
@immutable
class LearnerProfile {
  /// Creates a [LearnerProfile].
  ///
  /// Throws an [ArgumentError] if [pin] is non-null and not exactly 4 digits.
  LearnerProfile({
    required this.id,
    required this.displayName,
    required this.avatar,
    required this.createdAt,
    this.isGuest = false,
    String? pin,
    this.totalPoints = 0,
    List<String> earnedBadgeIds = const <String>[],
    this.lastActiveAt,
  })  : pin = _validatedPinOrThrow(pin),
        earnedBadgeIds = List<String>.unmodifiable(earnedBadgeIds);

  /// Convenience factory for a guest learner profile without a PIN.
  factory LearnerProfile.guest({
    String id = 'guest',
    String displayName = 'Guest Explorer',
    HeritageAvatar avatar = HeritageAvatar.antiqueCompass,
    DateTime? createdAt,
  }) {
    return LearnerProfile(
      id: id,
      displayName: displayName,
      avatar: avatar,
      isGuest: true,
      createdAt: createdAt ?? DateTime.now().toUtc(),
    );
  }

  /// Deserializes a [LearnerProfile] from a JSON map.
  ///
  /// Any malformed serialized PIN is safely discarded as `null`.
  factory LearnerProfile.fromJson(Map<String, dynamic> json) {
    final String? rawPin = json['pin'] as String?;
    final String? validPin = isValidPin(rawPin) ? rawPin : null;
    final List<dynamic> rawBadges =
        (json['earnedBadgeIds'] ?? json['earned_badge_ids'] ?? const <dynamic>[])
            as List<dynamic>;
    final String? lastActiveRaw =
        (json['lastActiveAt'] ?? json['last_active_at']) as String?;

    return LearnerProfile(
      id: json['id'] as String? ?? '',
      displayName:
          (json['displayName'] ?? json['display_name'] ?? 'Learner') as String,
      avatar: HeritageAvatar.fromName(json['avatar'] as String?),
      isGuest: (json['isGuest'] ?? json['is_guest'] ?? false) as bool,
      pin: validPin,
      totalPoints: (json['totalPoints'] ?? json['total_points'] ?? 0) as int,
      earnedBadgeIds: rawBadges.map((dynamic e) => e.toString()).toList(),
      createdAt: DateTime.parse(
        (json['createdAt'] ?? json['created_at']) as String,
      ),
      lastActiveAt:
          lastActiveRaw == null ? null : DateTime.parse(lastActiveRaw),
    );
  }

  static final RegExp _pinPattern = RegExp(r'^\d{4}$');

  /// Validates that [candidate] is a 4-digit numeric PIN.
  static bool isValidPin(String? candidate) =>
      candidate != null && _pinPattern.hasMatch(candidate);

  static String? _validatedPinOrThrow(String? pin) {
    if (pin == null) {
      return null;
    }
    if (!isValidPin(pin)) {
      throw ArgumentError.value(
        pin,
        'pin',
        'PIN must be exactly 4 numeric digits when provided.',
      );
    }
    return pin;
  }

  /// Unique learner identifier.
  final String id;

  /// Display name shown in headers and on the scoreboard.
  final String displayName;

  /// Selected avatar among the 6 [HeritageAvatar] options.
  final HeritageAvatar avatar;

  /// Whether this profile represents an unauthenticated guest session.
  final bool isGuest;

  /// Optional 4-digit numeric PIN protecting local profile access.
  final String? pin;

  /// Accumulated heritage learning points.
  final int totalPoints;

  /// Identifiers of [HeritageBadge] awards earned by this learner.
  final List<String> earnedBadgeIds;

  /// Timestamp when the profile was created.
  final DateTime createdAt;

  /// Timestamp of the learner's latest recorded activity.
  final DateTime? lastActiveAt;

  /// Whether a 4-digit PIN is configured on this profile.
  bool get hasPin => pin != null;

  /// Verifies [candidate] against the configured [pin], returning `true`
  /// automatically when no PIN is set.
  bool verifyPin(String candidate) => pin == null || pin == candidate;

  /// Returns a copy of this [LearnerProfile] with specified fields replaced.
  ///
  /// Pass `clearPin: true` to remove an existing 4-digit PIN.
  LearnerProfile copyWith({
    String? id,
    String? displayName,
    HeritageAvatar? avatar,
    bool? isGuest,
    String? pin,
    bool clearPin = false,
    int? totalPoints,
    List<String>? earnedBadgeIds,
    DateTime? createdAt,
    DateTime? lastActiveAt,
  }) {
    return LearnerProfile(
      id: id ?? this.id,
      displayName: displayName ?? this.displayName,
      avatar: avatar ?? this.avatar,
      isGuest: isGuest ?? this.isGuest,
      pin: clearPin ? null : (pin ?? this.pin),
      totalPoints: totalPoints ?? this.totalPoints,
      earnedBadgeIds: earnedBadgeIds ?? this.earnedBadgeIds,
      createdAt: createdAt ?? this.createdAt,
      lastActiveAt: lastActiveAt ?? this.lastActiveAt,
    );
  }

  /// Serializes this [LearnerProfile] to a JSON-compatible map.
  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'displayName': displayName,
      'avatar': avatar.name,
      'isGuest': isGuest,
      if (pin != null) 'pin': pin,
      'totalPoints': totalPoints,
      'earnedBadgeIds': earnedBadgeIds,
      'createdAt': createdAt.toIso8601String(),
      if (lastActiveAt != null) 'lastActiveAt': lastActiveAt!.toIso8601String(),
    };
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    return other is LearnerProfile &&
        other.id == id &&
        other.displayName == displayName &&
        other.avatar == avatar &&
        other.isGuest == isGuest &&
        other.pin == pin &&
        other.totalPoints == totalPoints &&
        listEquals(other.earnedBadgeIds, earnedBadgeIds) &&
        other.createdAt == createdAt &&
        other.lastActiveAt == lastActiveAt;
  }

  @override
  int get hashCode => Object.hash(
        id,
        displayName,
        avatar,
        isGuest,
        pin,
        totalPoints,
        Object.hashAll(earnedBadgeIds),
        createdAt,
        lastActiveAt,
      );

  @override
  String toString() {
    return 'LearnerProfile(id: $id, displayName: $displayName, isGuest: $isGuest, avatar: ${avatar.name})';
  }
}
