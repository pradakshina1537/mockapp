import 'package:mockapp/models/learner_profile.dart';
import 'package:mockapp/models/quiz_attempt.dart';
import 'package:mockapp/models/quiz_question.dart';
import 'package:mockapp/models/scoreboard_entry.dart';

/// Curated offline benchmark scholars used to populate and contextualize the
/// heritage leaderboard even without network connectivity.
final List<ScoreboardEntry> benchmarkScholars =
    List<ScoreboardEntry>.unmodifiable(<ScoreboardEntry>[
  ScoreboardEntry(
    id: 'bench-01',
    learnerId: 'scholar-aria',
    displayName: 'Aria Sen',
    avatar: HeritageAvatar.gildedLantern,
    score: 1450,
    correctAnswers: 47,
    totalQuestions: 50,
    mode: QuizMode.timed,
    difficulty: QuizDifficulty.hard,
    achievedAt: DateTime.utc(2026, 12, 10, 9, 0),
  ),
  ScoreboardEntry(
    id: 'bench-02',
    learnerId: 'scholar-tariq',
    displayName: 'Tariq Al-Mansoor',
    avatar: HeritageAvatar.antiqueCompass,
    score: 1120,
    correctAnswers: 36,
    totalQuestions: 40,
    mode: QuizMode.timed,
    difficulty: QuizDifficulty.hard,
    achievedAt: DateTime.utc(2026, 12, 12, 14, 30),
  ),
  ScoreboardEntry(
    id: 'bench-03',
    learnerId: 'scholar-lin',
    displayName: 'Lin Wei',
    avatar: HeritageAvatar.scrollKeeper,
    score: 860,
    correctAnswers: 27,
    totalQuestions: 32,
    mode: QuizMode.practice,
    difficulty: QuizDifficulty.medium,
    achievedAt: DateTime.utc(2026, 12, 15, 11, 15),
  ),
  ScoreboardEntry(
    id: 'bench-04',
    learnerId: 'scholar-amara',
    displayName: 'Amara Okafor',
    avatar: HeritageAvatar.laurelCrest,
    score: 540,
    correctAnswers: 19,
    totalQuestions: 24,
    mode: QuizMode.timed,
    difficulty: QuizDifficulty.medium,
    achievedAt: DateTime.utc(2026, 12, 18, 16, 45),
  ),
  ScoreboardEntry(
    id: 'bench-05',
    learnerId: 'scholar-mateo',
    displayName: 'Mateo Quispe',
    avatar: HeritageAvatar.stoneArch,
    score: 310,
    correctAnswers: 14,
    totalQuestions: 20,
    mode: QuizMode.mistakeReview,
    difficulty: QuizDifficulty.easy,
    achievedAt: DateTime.utc(2026, 12, 20, 18, 0),
  ),
  ScoreboardEntry(
    id: 'bench-06',
    learnerId: 'scholar-elena',
    displayName: 'Elena Conti',
    avatar: HeritageAvatar.terracottaVessel,
    score: 140,
    correctAnswers: 8,
    totalQuestions: 12,
    mode: QuizMode.practice,
    difficulty: QuizDifficulty.easy,
    achievedAt: DateTime.utc(2026, 12, 22, 10, 20),
  ),
]);
