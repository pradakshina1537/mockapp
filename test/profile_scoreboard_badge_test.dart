import 'package:flutter_test/flutter_test.dart';
import 'package:mockapp/models/heritage_badge.dart';
import 'package:mockapp/models/learner_profile.dart';
import 'package:mockapp/models/quiz_attempt.dart';
import 'package:mockapp/models/quiz_question.dart';
import 'package:mockapp/models/scoreboard.dart';
import 'package:mockapp/models/scoreboard_entry.dart';

void main() {
  group('LearnerProfile and HeritageAvatar', () {
    final DateTime created = DateTime.utc(2026, 12, 30, 9, 0);

    test('exposes 6 avatar options and parses names/assetKeys', () {
      expect(HeritageAvatar.values.length, 6);
      expect(
        HeritageAvatar.fromName('antique_compass') ==
                HeritageAvatar.terracottaVessel ||
            HeritageAvatar.fromName('avatar_antique_compass') ==
                HeritageAvatar.antiqueCompass,
        isTrue,
      );
      expect(HeritageAvatar.fromName('scrollKeeper'), HeritageAvatar.scrollKeeper);
    });

    test('validates optional 4-digit PIN and supports guest mode', () {
      expect(LearnerProfile.isValidPin('0429'), isTrue);
      expect(LearnerProfile.isValidPin('123'), isFalse);
      expect(LearnerProfile.isValidPin('12a4'), isFalse);
      expect(LearnerProfile.isValidPin(null), isFalse);

      expect(
        () => LearnerProfile(
          id: 'u-bad',
          displayName: 'Invalid Pin',
          avatar: HeritageAvatar.stoneArch,
          createdAt: created,
          pin: '12',
        ),
        throwsArgumentError,
      );

      final LearnerProfile profile = LearnerProfile(
        id: 'u-1',
        displayName: 'Aarav',
        avatar: HeritageAvatar.laurelCrest,
        pin: '2580',
        totalPoints: 340,
        earnedBadgeIds: const <String>['badge-01'],
        createdAt: created,
      );
      expect(profile.hasPin, isTrue);
      expect(profile.verifyPin('2580'), isTrue);
      expect(profile.verifyPin('0000'), isFalse);

      final LearnerProfile cleared = profile.copyWith(clearPin: true);
      expect(cleared.hasPin, isFalse);
      expect(cleared.verifyPin('anything'), isTrue);

      final LearnerProfile guest = LearnerProfile.guest(createdAt: created);
      expect(guest.isGuest, isTrue);
      expect(guest.hasPin, isFalse);
      expect(guest.verifyPin(''), isTrue);
    });

    test('round-trips JSON and discards malformed serialized PIN safely', () {
      final LearnerProfile profile = LearnerProfile(
        id: 'u-2',
        displayName: 'Meera',
        avatar: HeritageAvatar.gildedLantern,
        pin: '1947',
        totalPoints: 500,
        earnedBadgeIds: const <String>['badge-01', 'badge-02'],
        createdAt: created,
        lastActiveAt: created.add(const Duration(hours: 2)),
      );

      final LearnerProfile restored = LearnerProfile.fromJson(profile.toJson());
      expect(restored, equals(profile));
      expect(restored.hashCode, equals(profile.hashCode));

      final LearnerProfile badPinJson = LearnerProfile.fromJson(<String, dynamic>{
        'id': 'u-3',
        'display_name': 'Guest User',
        'avatar': 'stoneArch',
        'is_guest': true,
        'pin': 'abcd',
        'created_at': created.toIso8601String(),
      });
      expect(badPinJson.isGuest, isTrue);
      expect(badPinJson.pin, isNull);
    });
  });

  group('ScoreboardEntry and Scoreboard', () {
    final DateTime t1 = DateTime.utc(2026, 12, 30, 8, 0);
    final DateTime t2 = DateTime.utc(2026, 12, 30, 8, 30);

    final ScoreboardEntry entryA = ScoreboardEntry(
      id: 'e-1',
      learnerId: 'u-1',
      displayName: 'Aarav',
      avatar: HeritageAvatar.laurelCrest,
      score: 180,
      correctAnswers: 9,
      totalQuestions: 10,
      mode: QuizMode.timed,
      difficulty: QuizDifficulty.hard,
      achievedAt: t2,
    );

    final ScoreboardEntry entryB = ScoreboardEntry(
      id: 'e-2',
      learnerId: 'u-2',
      displayName: 'Guest Explorer',
      avatar: HeritageAvatar.antiqueCompass,
      isGuest: true,
      score: 220,
      correctAnswers: 10,
      totalQuestions: 10,
      mode: QuizMode.practice,
      achievedAt: t1,
    );

    test('ranks entries by score/accuracy/time and round-trips JSON', () {
      final Scoreboard board = Scoreboard(
        id: 'sb-main',
        title: 'Global Heritage Board',
        entries: <ScoreboardEntry>[entryA],
        updatedAt: t1,
      ).addEntry(entryB);

      expect(board.entries.first, equals(entryB));
      expect(board.rankOf('u-2'), 1);
      expect(board.rankOf('u-1'), 2);
      expect(board.rankOf('missing'), isNull);
      expect(board.topEntries(1), <ScoreboardEntry>[entryB]);
      expect(entryA.accuracy, closeTo(0.9, 1e-9));

      final Scoreboard restored = Scoreboard.fromJson(board.toJson());
      expect(restored, equals(board));
      expect(restored.hashCode, equals(board.hashCode));
    });
  });

  group('HeritageBadge', () {
    final DateTime unlocked = DateTime.utc(2026, 12, 30, 10, 0);

    test('supports locked/unlocked state and JSON round-trip', () {
      final HeritageBadge badge = HeritageBadge(
        id: 'badge-arch',
        title: 'Archivist of Stone',
        description: 'Complete 5 architecture topics with 80%+ accuracy.',
        iconName: 'arch_crest',
        tier: HeritageBadgeTier.gold,
        requiredPoints: 250,
        unlockedAt: unlocked,
      );

      expect(badge.isUnlocked, isTrue);
      final HeritageBadge restored = HeritageBadge.fromJson(badge.toJson());
      expect(restored, equals(badge));
      expect(restored.hashCode, equals(badge.hashCode));

      final HeritageBadge locked = badge.copyWith(clearUnlockedAt: true);
      expect(locked.isUnlocked, isFalse);
      expect(locked.unlockedAt, isNull);
    });
  });
}
