import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:mockapp/data/benchmark_scholars_data.dart';
import 'package:mockapp/data/heritage_badges_data.dart';
import 'package:mockapp/data/heritage_topics_data.dart';
import 'package:mockapp/data/quiz_questions_data.dart';
import 'package:mockapp/models/category_mastery.dart';
import 'package:mockapp/models/heritage_badge.dart';
import 'package:mockapp/models/heritage_topic.dart';
import 'package:mockapp/models/learner_profile.dart';
import 'package:mockapp/models/learning_fact.dart';
import 'package:mockapp/models/learning_streak.dart';
import 'package:mockapp/models/quiz_attempt.dart';
import 'package:mockapp/models/quiz_evaluation.dart';
import 'package:mockapp/models/quiz_question.dart';
import 'package:mockapp/models/scoreboard.dart';
import 'package:mockapp/models/scoreboard_entry.dart';
import 'package:mockapp/services/progress_storage_service.dart';
import 'package:mockapp/services/quiz_engine.dart';
import 'package:mockapp/theme/theme_controller.dart';

/// Sorting criteria for the combined offline benchmark scholar leaderboard.
enum ScoreboardSortMode {
  score,
  accuracy,
  quizzes,
  recent,
}

/// Result returned by profile login and registration operations on [AppState].
@immutable
class AuthActionResult {
  /// Creates an [AuthActionResult].
  const AuthActionResult({
    required this.success,
    this.profile,
    this.errorMessage,
  });

  /// Creates a successful [AuthActionResult].
  const AuthActionResult.ok(LearnerProfile this.profile)
      : success = true,
        errorMessage = null;

  /// Creates a failed [AuthActionResult] with a user-facing [errorMessage].
  const AuthActionResult.error(String this.errorMessage)
      : success = false,
        profile = null;

  /// Whether authentication or registration succeeded.
  final bool success;

  /// Authenticated or newly created profile when [success] is `true`.
  final LearnerProfile? profile;

  /// Validation or credential error when [success] is `false`.
  final String? errorMessage;
}

/// Central application state extending [ChangeNotifier] to hydrate stored data,
/// manage login/registration, filter curated topics, select daily spotlights,
/// and compute rank titles and heritage badges.
class AppState extends ChangeNotifier {
  /// Creates an [AppState] backed by [storage], an optional [quizEngine], and
  /// an optional [themeController].
  AppState({
    required this._storage,
    this._quizEngine = const QuizEngine(),
    this._themeController,
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  final ProgressStorageService _storage;
  final QuizEngine _quizEngine;
  final ThemeController? _themeController;
  final DateTime Function() _clock;

  bool _isHydrated = false;
  List<LearnerProfile> _profiles = const <LearnerProfile>[];
  String? _activeUserId;

  Set<String> _bookmarks = <String>{};
  Set<String> _studiedTopics = <String>{};
  List<QuizAttempt> _quizAttempts = const <QuizAttempt>[];
  Set<String> _mistakeIds = <String>{};
  int _xp = 0;
  LearningStreak _streak = LearningStreak.empty;

  ThemeMode _themeMode = ThemeMode.system;
  int _timerDurationSeconds = ProgressStorageService.defaultTimerDurationSeconds;
  int _perQuestionSeconds = ProgressStorageService.defaultPerQuestionSeconds;
  Map<QuizDifficulty, int> _timerDurations =
      ProgressStorageService.defaultDifficultyTimerDurations;

  String? _selectedRegion;
  String? _selectedTag;
  String _searchQuery = '';
  bool _bookmarkedOnly = false;

  List<HeritageTopic> _dailySpotlights = const <HeritageTopic>[];
  List<HeritageBadge> _badges = const <HeritageBadge>[];

  /// Whether [hydrate] has completed at least once.
  bool get isHydrated => _isHydrated;

  /// Shared quiz engine instance.
  QuizEngine get quizEngine => _quizEngine;

  /// Saved learner profiles (including any guest profile).
  List<LearnerProfile> get profiles => _profiles;

  /// Currently signed-in learner ID, or `null` when logged out.
  String? get activeUserId => _activeUserId;

  /// Currently active [LearnerProfile], or `null` when logged out.
  LearnerProfile? get activeProfile {
    if (_activeUserId == null) {
      return null;
    }
    for (final LearnerProfile profile in _profiles) {
      if (profile.id == _activeUserId) {
        return profile;
      }
    }
    return null;
  }

  /// Whether a learner or guest session is currently active.
  bool get isSignedIn => activeProfile != null;

  /// Bookmarked topic IDs for the active learner.
  Set<String> get bookmarks => Set<String>.unmodifiable(_bookmarks);

  /// Studied topic IDs for the active learner.
  Set<String> get studiedTopics => Set<String>.unmodifiable(_studiedTopics);

  /// Recorded quiz attempts for the active learner.
  List<QuizAttempt> get quizAttempts => _quizAttempts;

  /// Question IDs currently in the active learner's mistake bank.
  Set<String> get mistakeIds => Set<String>.unmodifiable(_mistakeIds);

  /// Cumulative XP for the active learner.
  int get xp => _xp;

  /// Daily study/quiz streak for the active learner.
  LearningStreak get streak => _streak;

  /// Active application [ThemeMode].
  ThemeMode get themeMode => _themeMode;

  /// Default timed-quiz duration in seconds.
  int get timerDurationSeconds => _timerDurationSeconds;

  /// Timed seconds allowed per question in timed quizzes.
  int get perQuestionSeconds => _perQuestionSeconds;

  /// Configured per-difficulty timer durations in seconds.
  Map<QuizDifficulty, int> get timerDurations => _timerDurations;

  /// Currently active heritage region filter, or `null` for all regions.
  String? get selectedRegion => _selectedRegion;

  /// Currently active tag filter, or `null` for all tags.
  String? get selectedTag => _selectedTag;

  /// Current topic search query.
  String get searchQuery => _searchQuery;

  /// Whether topic filtering is restricted to bookmarked items.
  bool get bookmarkedOnly => _bookmarkedOnly;

  /// Distinct heritage domain regions available across the catalog.
  List<String> get availableRegions => heritageDomains
      .map((HeritageDomain domain) => domain.region)
      .toList(growable: false);

  /// Sorted distinct thematic tags across all 40 curated topics.
  List<String> get availableTags {
    final List<String> tags = heritageTopics
        .expand((HeritageTopic topic) => topic.tags)
        .toSet()
        .toList();
    tags.sort();
    return List<String>.unmodifiable(tags);
  }

  /// Filtered view of [heritageTopics] matching region, tag, bookmark, and
  /// search query criteria.
  List<HeritageTopic> get filteredTopics {
    final String query = _searchQuery.trim().toLowerCase();
    final String? regionFilter = _selectedRegion?.trim().toLowerCase();
    final String? tagFilter = _selectedTag?.trim().toLowerCase();

    return heritageTopics.where((HeritageTopic topic) {
      if (regionFilter != null &&
          regionFilter.isNotEmpty &&
          topic.region.toLowerCase() != regionFilter) {
        return false;
      }
      if (tagFilter != null &&
          tagFilter.isNotEmpty &&
          !topic.tags.any((String t) => t.toLowerCase() == tagFilter)) {
        return false;
      }
      if (_bookmarkedOnly && !_bookmarks.contains(topic.id)) {
        return false;
      }
      if (query.isEmpty) {
        return true;
      }
      return _topicMatchesQuery(topic, query);
    }).toList(growable: false);
  }

  bool _topicMatchesQuery(HeritageTopic topic, String query) {
    if (topic.title.toLowerCase().contains(query) ||
        topic.region.toLowerCase().contains(query) ||
        topic.era.toLowerCase().contains(query) ||
        topic.summary.toLowerCase().contains(query)) {
      return true;
    }
    if (topic.tags.any((String tag) => tag.toLowerCase().contains(query))) {
      return true;
    }
    return topic.facts.any(
      (LearningFact fact) =>
          fact.factText.toLowerCase().contains(query) ||
          fact.example.toLowerCase().contains(query) ||
          fact.historicalContext.toLowerCase().contains(query),
    );
  }

  /// Daily spotlight topics selected for the current calendar day.
  List<HeritageTopic> get dailySpotlights => _dailySpotlights;

  /// Primary daily spotlight topic, or the first topic if none selected.
  HeritageTopic get primaryDailySpotlight => _dailySpotlights.isNotEmpty
      ? _dailySpotlights.first
      : heritageTopics.first;

  /// Current XP-based rank title (e.g. `'Novice Chronicler'`).
  String get rankTitle => rankTierForXp(_xp).title;

  /// Next achievable rank title above [_xp], or `null` at top rank.
  String? get nextRankTitle => nextRankTierForXp(_xp)?.title;

  /// XP remaining to reach [nextRankTitle], or `0` if already at top rank.
  int get xpToNextRank {
    final HeritageRankTier? next = nextRankTierForXp(_xp);
    if (next == null) {
      return 0;
    }
    return math.max(0, next.minXp - _xp);
  }

  /// Fractional progress `[0.0, 1.0]` toward the next rank tier.
  double get rankProgress => rankProgressForXp(_xp);

  /// Full badge catalog with current unlock status for the active learner.
  List<HeritageBadge> get allBadges => _badges;

  /// Subset of [allBadges] unlocked by the active learner.
  List<HeritageBadge> get unlockedBadges => _badges
      .where((HeritageBadge badge) => badge.isUnlocked)
      .toList(growable: false);

  /// Scoreboard constructed from persisted profiles and recorded quiz attempts.
  Scoreboard get scoreboard {
    final List<ScoreboardEntry> entries = <ScoreboardEntry>[];
    for (final LearnerProfile profile in _profiles) {
      final List<QuizAttempt> attempts =
          _storage.loadQuizAttempts(userId: profile.id);
      final int userXp = _storage.loadXp(userId: profile.id);
      if (attempts.isEmpty && userXp == 0) {
        continue;
      }
      int totalCorrect = 0;
      int totalQuestions = 0;
      DateTime latest = profile.createdAt;
      QuizMode lastMode = QuizMode.practice;
      QuizDifficulty? lastDifficulty;

      for (final QuizAttempt attempt in attempts) {
        totalCorrect += attempt.correctCount;
        totalQuestions += attempt.totalQuestions;
        final DateTime attemptTime = attempt.completedAt ?? attempt.startedAt;
        if (attemptTime.isAfter(latest)) {
          latest = attemptTime;
          lastMode = attempt.mode;
          lastDifficulty = attempt.difficulty;
        }
      }

      entries.add(
        ScoreboardEntry(
          id: 'sb-${profile.id}',
          learnerId: profile.id,
          displayName: profile.displayName,
          avatar: profile.avatar,
          isGuest: profile.isGuest,
          score: userXp > 0 ? userXp : profile.totalPoints,
          correctAnswers: totalCorrect,
          totalQuestions: totalQuestions,
          mode: lastMode,
          difficulty: lastDifficulty,
          achievedAt: latest,
        ),
      );
    }

    return Scoreboard(
      id: 'heritage-scoreboard',
      title: 'Heritage Leaderboard',
      entries: entries,
      updatedAt: _clock().toUtc(),
    );
  }

  /// Bonus XP awarded when completing a flashcard deck session.
  static const int flashcardDeckBonusXp = 15;

  /// Computes per-domain [CategoryMastery] across all 10 heritage domains.
  List<CategoryMastery> get categoryMasteries {
    final Map<String, String> regionByQuestionId = <String, String>{};
    for (final QuizQuestion question in quizQuestions) {
      final HeritageTopic? topic = topicById(question.topicId);
      if (topic != null) {
        regionByQuestionId[question.id] = topic.region;
      }
    }

    final Map<String, int> answeredByRegion = <String, int>{};
    final Map<String, int> correctByRegion = <String, int>{};

    for (final QuizAttempt attempt in _quizAttempts) {
      for (final QuizAnswer answer in attempt.answers) {
        final String? region = regionByQuestionId[answer.questionId];
        if (region == null) {
          continue;
        }
        answeredByRegion[region] = (answeredByRegion[region] ?? 0) + 1;
        if (answer.isCorrect) {
          correctByRegion[region] = (correctByRegion[region] ?? 0) + 1;
        }
      }
    }

    return heritageDomains.map((HeritageDomain domain) {
      final List<HeritageTopic> domainTopics = topicsForRegion(domain.region);
      final int studiedCount = domainTopics
          .where((HeritageTopic t) => _studiedTopics.contains(t.id))
          .length;
      return CategoryMastery(
        domain: domain,
        totalTopics: domainTopics.length,
        studiedTopics: studiedCount,
        quizAnswered: answeredByRegion[domain.region] ?? 0,
        quizCorrect: correctByRegion[domain.region] ?? 0,
      );
    }).toList(growable: false);
  }

  /// Accuracy change (`latest - previous`) across the learner's two most recent
  /// non-empty quiz attempts, or `null` if fewer than 2 attempts exist.
  double? get improvementDelta {
    final List<QuizAttempt> scored = _quizAttempts
        .where((QuizAttempt a) => a.totalQuestions > 0)
        .toList(growable: false);
    if (scored.length < 2) {
      return null;
    }
    final QuizAttempt previous = scored[scored.length - 2];
    final QuizAttempt latest = scored.last;
    return latest.accuracy - previous.accuracy;
  }

  /// Rounded percentage-point improvement delta (e.g. `+15` or `-10`), or
  /// `null` when fewer than 2 scored attempts exist.
  int? get improvementDeltaPercent {
    final double? delta = improvementDelta;
    return delta == null ? null : (delta * 100).round();
  }

  /// Returns whether [entry] originates from the offline [benchmarkScholars]
  /// seed list rather than a local learner profile.
  bool isBenchmarkScholar(ScoreboardEntry entry) =>
      entry.id.startsWith('bench-');

  /// Returns the number of quizzes completed by [entry] for leaderboard display
  /// and sorting.
  int quizCountForEntry(ScoreboardEntry entry) {
    if (!isBenchmarkScholar(entry)) {
      final int localCount =
          _storage.loadQuizAttempts(userId: entry.learnerId).length;
      if (localCount > 0) {
        return localCount;
      }
    }
    return entry.totalQuestions <= 0
        ? 0
        : (entry.totalQuestions / 5).ceil();
  }

  /// Combined offline leaderboard merging [benchmarkScholars] with local
  /// learner scores, sorted according to [sortMode].
  List<ScoreboardEntry> benchmarkLeaderboard({
    ScoreboardSortMode sortMode = ScoreboardSortMode.score,
  }) {
    final List<ScoreboardEntry> combined = <ScoreboardEntry>[
      ...benchmarkScholars,
      ...scoreboard.entries,
    ];
    combined.sort((ScoreboardEntry a, ScoreboardEntry b) {
      switch (sortMode) {
        case ScoreboardSortMode.accuracy:
          final int accCmp = b.accuracy.compareTo(a.accuracy);
          if (accCmp != 0) {
            return accCmp;
          }
          final int scoreCmp = b.score.compareTo(a.score);
          if (scoreCmp != 0) {
            return scoreCmp;
          }
          return a.achievedAt.compareTo(b.achievedAt);
        case ScoreboardSortMode.quizzes:
          final int quizCmp =
              quizCountForEntry(b).compareTo(quizCountForEntry(a));
          if (quizCmp != 0) {
            return quizCmp;
          }
          final int scoreCmp = b.score.compareTo(a.score);
          if (scoreCmp != 0) {
            return scoreCmp;
          }
          return a.achievedAt.compareTo(b.achievedAt);
        case ScoreboardSortMode.recent:
          final int dateCmp = b.achievedAt.compareTo(a.achievedAt);
          if (dateCmp != 0) {
            return dateCmp;
          }
          return b.score.compareTo(a.score);
        case ScoreboardSortMode.score:
          final int scoreCmp = b.score.compareTo(a.score);
          if (scoreCmp != 0) {
            return scoreCmp;
          }
          final int accCmp = b.accuracy.compareTo(a.accuracy);
          if (accCmp != 0) {
            return accCmp;
          }
          return a.achievedAt.compareTo(b.achievedAt);
      }
    });
    return List<ScoreboardEntry>.unmodifiable(combined);
  }

  /// Returns the active learner's 1-based rank on [benchmarkLeaderboard], or
  /// `null` if not yet ranked.
  int? activeUserBenchmarkRank({
    ScoreboardSortMode sortMode = ScoreboardSortMode.score,
  }) {
    final String? uid = _activeUserId;
    if (uid == null) {
      return null;
    }
    final List<ScoreboardEntry> ranked =
        benchmarkLeaderboard(sortMode: sortMode);
    final int idx =
        ranked.indexWhere((ScoreboardEntry entry) => entry.learnerId == uid);
    return idx == -1 ? null : idx + 1;
  }

  // ---------------------------------------------------------------------------
  // Hydration
  // ---------------------------------------------------------------------------

  /// Hydrates profiles, settings, active learner progress, daily spotlights,
  /// and badges from [ProgressStorageService].
  Future<void> hydrate() async {
    _profiles = _storage.loadProfiles();
    _activeUserId = _storage.loadActiveUserId();
    if (_activeUserId != null && activeProfile == null) {
      _activeUserId = null;
      await _storage.saveActiveUserId(null);
    }

    _themeMode = _storage.loadThemeMode();
    if (_themeController != null && _themeController.themeMode != _themeMode) {
      await _themeController.setThemeMode(_themeMode);
    }
    _timerDurationSeconds = _storage.loadTimerDurationSeconds();
    _perQuestionSeconds = _storage.loadPerQuestionSeconds();
    _timerDurations = _storage.loadTimerDurations();

    _loadActiveUserProgress();
    _dailySpotlights = selectDailySpotlights();
    _isHydrated = true;
    notifyListeners();
  }

  void _loadActiveUserProgress() {
    final String? uid = _activeUserId;
    if (uid == null) {
      _bookmarks = <String>{};
      _studiedTopics = <String>{};
      _quizAttempts = const <QuizAttempt>[];
      _mistakeIds = <String>{};
      _xp = 0;
      _streak = LearningStreak.empty;
      _badges = evaluateHeritageBadges(
        xp: 0,
        studiedTopicsCount: 0,
        bookmarksCount: 0,
        attempts: const <QuizAttempt>[],
        streak: LearningStreak.empty,
        evaluationTime: _clock(),
      );
      return;
    }

    _bookmarks = _storage.loadBookmarks(userId: uid).toSet();
    _studiedTopics = _storage.loadStudiedTopics(userId: uid).toSet();
    _quizAttempts = _storage.loadQuizAttempts(userId: uid);
    _mistakeIds = _storage.loadMistakes(userId: uid).toSet();
    _xp = _storage.loadXp(userId: uid);
    _streak = _storage.loadStreak(userId: uid);
    _recomputeBadges();
  }

  void _recomputeBadges() {
    final Set<String> previouslyEarned =
        activeProfile?.earnedBadgeIds.toSet() ?? const <String>{};
    _badges = evaluateHeritageBadges(
      xp: _xp,
      studiedTopicsCount: _studiedTopics.length,
      bookmarksCount: _bookmarks.length,
      attempts: _quizAttempts,
      streak: _streak,
      previouslyEarnedIds: previouslyEarned,
      evaluationTime: _clock(),
    );
  }

  // ---------------------------------------------------------------------------
  // Authentication, Registration & Guest Mode
  // ---------------------------------------------------------------------------

  /// Registers a new [LearnerProfile] with [displayName], [avatar], and an
  /// optional 4-digit [pin], then signs in as the active profile.
  Future<AuthActionResult> registerProfile({
    required String displayName,
    required HeritageAvatar avatar,
    String? pin,
  }) async {
    final String trimmedName = displayName.trim();
    if (trimmedName.isEmpty) {
      return const AuthActionResult.error('Display name cannot be empty.');
    }
    final String? normalizedPin =
        pin == null || pin.trim().isEmpty ? null : pin.trim();
    if (normalizedPin != null && !LearnerProfile.isValidPin(normalizedPin)) {
      return const AuthActionResult.error(
        'Optional PIN must be exactly 4 numeric digits.',
      );
    }

    final DateTime now = _clock().toUtc();
    final String id = 'user-${now.microsecondsSinceEpoch}';
    final LearnerProfile profile = LearnerProfile(
      id: id,
      displayName: trimmedName,
      avatar: avatar,
      pin: normalizedPin,
      createdAt: now,
      lastActiveAt: now,
    );

    await _storage.upsertProfile(profile);
    await _storage.saveActiveUserId(profile.id);
    _profiles = _storage.loadProfiles();
    _activeUserId = profile.id;
    _loadActiveUserProgress();
    notifyListeners();
    return AuthActionResult.ok(profile);
  }

  /// Signs in to an existing profile by [profileId], verifying [pin] if set.
  Future<AuthActionResult> loginWithProfile({
    required String profileId,
    String? pin,
  }) async {
    final LearnerProfile? target = _storage.getProfileById(profileId);
    if (target == null) {
      return const AuthActionResult.error('Selected profile was not found.');
    }
    if (target.hasPin && !target.verifyPin((pin ?? '').trim())) {
      return const AuthActionResult.error('Incorrect 4-digit PIN.');
    }

    final LearnerProfile updated = target.copyWith(
      lastActiveAt: _clock().toUtc(),
    );
    await _storage.upsertProfile(updated);
    await _storage.saveActiveUserId(updated.id);
    _profiles = _storage.loadProfiles();
    _activeUserId = updated.id;
    _loadActiveUserProgress();
    notifyListeners();
    return AuthActionResult.ok(updated);
  }

  /// Starts or resumes a guest learner session without requiring a PIN.
  Future<AuthActionResult> continueAsGuest({
    String displayName = 'Guest Explorer',
    HeritageAvatar avatar = HeritageAvatar.antiqueCompass,
  }) async {
    const String guestId = 'guest-session';
    final DateTime now = _clock().toUtc();
    final LearnerProfile? existing = _storage.getProfileById(guestId);
    final LearnerProfile guest = (existing ??
            LearnerProfile.guest(
              id: guestId,
              displayName: displayName,
              avatar: avatar,
              createdAt: now,
            ))
        .copyWith(
      displayName: displayName.trim().isEmpty ? 'Guest Explorer' : displayName.trim(),
      avatar: avatar,
      isGuest: true,
      lastActiveAt: now,
    );

    await _storage.upsertProfile(guest);
    await _storage.saveActiveUserId(guest.id);
    _profiles = _storage.loadProfiles();
    _activeUserId = guest.id;
    _loadActiveUserProgress();
    notifyListeners();
    return AuthActionResult.ok(guest);
  }

  /// Signs out the active learner while keeping saved profiles intact.
  Future<void> logout() async {
    await _storage.saveActiveUserId(null);
    _activeUserId = null;
    _loadActiveUserProgress();
    notifyListeners();
  }

  /// Deletes [profileId] and its scoped progress from storage.
  Future<void> deleteProfile(String profileId) async {
    await _storage.clearUserProgress(profileId);
    await _storage.deleteProfile(profileId);
    _profiles = _storage.loadProfiles();
    _activeUserId = _storage.loadActiveUserId();
    _loadActiveUserProgress();
    notifyListeners();
  }

  // ---------------------------------------------------------------------------
  // Topic Filtering & Daily Spotlights
  // ---------------------------------------------------------------------------

  /// Sets the active heritage region filter (`null` shows all regions).
  void setRegionFilter(String? region) {
    final String? normalized =
        region == null || region.trim().isEmpty ? null : region.trim();
    if (_selectedRegion == normalized) {
      return;
    }
    _selectedRegion = normalized;
    notifyListeners();
  }

  /// Sets the active tag filter (`null` shows all tags).
  void setTagFilter(String? tag) {
    final String? normalized =
        tag == null || tag.trim().isEmpty ? null : tag.trim();
    if (_selectedTag == normalized) {
      return;
    }
    _selectedTag = normalized;
    notifyListeners();
  }

  /// Updates the topic search query.
  void setSearchQuery(String query) {
    if (_searchQuery == query) {
      return;
    }
    _searchQuery = query;
    notifyListeners();
  }

  /// Toggles filtering to bookmarked topics only.
  void setBookmarkedOnly(bool value) {
    if (_bookmarkedOnly == value) {
      return;
    }
    _bookmarkedOnly = value;
    notifyListeners();
  }

  /// Resets all topic filters and search criteria.
  void clearTopicFilters() {
    _selectedRegion = null;
    _selectedTag = null;
    _searchQuery = '';
    _bookmarkedOnly = false;
    notifyListeners();
  }

  /// Deterministically selects [count] daily spotlight topics across distinct
  /// heritage regions for [date] (defaults to today's date).
  List<HeritageTopic> selectDailySpotlights({
    DateTime? date,
    int count = 3,
  }) {
    if (count <= 0 || heritageTopics.isEmpty) {
      return const <HeritageTopic>[];
    }
    final DateTime target = (date ?? _clock()).toUtc();
    final int daySeed = target.year * 10000 + target.month * 100 + target.day;
    final math.Random rng = math.Random(daySeed);

    final List<HeritageDomain> shuffledDomains =
        List<HeritageDomain>.of(heritageDomains)..shuffle(rng);

    final List<HeritageTopic> selected = <HeritageTopic>[];
    final Set<String> usedTopicIds = <String>{};

    for (final HeritageDomain domain in shuffledDomains) {
      if (selected.length >= count) {
        break;
      }
      final List<HeritageTopic> regionTopics = topicsForRegion(domain.region);
      if (regionTopics.isEmpty) {
        continue;
      }
      final HeritageTopic pick = regionTopics[rng.nextInt(regionTopics.length)];
      if (usedTopicIds.add(pick.id)) {
        selected.add(pick);
      }
    }

    if (selected.length < count) {
      final List<HeritageTopic> remaining = List<HeritageTopic>.of(heritageTopics)
        ..shuffle(rng);
      for (final HeritageTopic topic in remaining) {
        if (selected.length >= count) {
          break;
        }
        if (usedTopicIds.add(topic.id)) {
          selected.add(topic);
        }
      }
    }

    return List<HeritageTopic>.unmodifiable(selected);
  }

  /// Refreshes [dailySpotlights] for [date] (or current clock time).
  void refreshDailySpotlights([DateTime? date]) {
    _dailySpotlights = selectDailySpotlights(date: date);
    notifyListeners();
  }

  // ---------------------------------------------------------------------------
  // Study Progress, Quiz Completion, and Preferences
  // ---------------------------------------------------------------------------

  /// Toggles bookmark status for [topicId] and updates badge unlock state.
  Future<bool> toggleBookmark(String topicId) async {
    final String? uid = _activeUserId;
    final bool added = await _storage.toggleBookmark(topicId, userId: uid);
    if (added) {
      _bookmarks.add(topicId);
    } else {
      _bookmarks.remove(topicId);
    }
    await _syncBadgesAndProfile();
    notifyListeners();
    return added;
  }

  /// Marks [topicId] as studied, records daily activity, and updates badges.
  Future<void> markTopicStudied(String topicId) async {
    final String? uid = _activeUserId;
    await _storage.markTopicStudied(topicId, userId: uid);
    _studiedTopics.add(topicId);
    _streak = await _storage.recordDailyActivity(
      date: _clock(),
      userId: uid,
    );
    await _syncBadgesAndProfile();
    notifyListeners();
  }

  /// Awards [flashcardDeckBonusXp] (+15 XP) on completing a flashcard deck,
  /// records daily study activity, and updates badges.
  Future<int> completeFlashcardDeck({int bonusXp = flashcardDeckBonusXp}) async {
    final String? uid = _activeUserId;
    final DateTime now = _clock().toUtc();
    _xp = await _storage.addXp(bonusXp, userId: uid);
    _streak = await _storage.recordDailyActivity(date: now, userId: uid);
    await _syncBadgesAndProfile(lastActiveAt: now);
    notifyListeners();
    return _xp;
  }

  /// Evaluates and persists a completed quiz session, awarding XP, updating
  /// streaks, syncing mistakes, and unlocking newly earned badges.
  Future<QuizScoreSummary> recordCompletedQuiz({
    required QuizMode mode,
    required List<QuizQuestion> questions,
    required List<QuizAnswer> answers,
    required DateTime startedAt,
    QuizDifficulty? difficulty,
    int? timeLimitSeconds,
    int elapsedSeconds = 0,
  }) async {
    final DateTime completedAt = _clock().toUtc();
    final QuizScoreSummary summary = _quizEngine.evaluateSession(
      answers: answers,
      questions: questions,
      mode: mode,
    );
    final QuizAttempt attempt = _quizEngine.buildAttempt(
      id: 'attempt-${completedAt.microsecondsSinceEpoch}',
      mode: mode,
      questions: questions,
      answers: answers,
      startedAt: startedAt,
      completedAt: completedAt,
      difficulty: difficulty,
      timeLimitSeconds: timeLimitSeconds,
      elapsedSeconds: elapsedSeconds,
    );

    final String? uid = _activeUserId;
    await _storage.recordQuizAttempt(attempt, userId: uid);
    _quizAttempts = _storage.loadQuizAttempts(userId: uid);
    _mistakeIds = _storage.loadMistakes(userId: uid).toSet();

    if (summary.xpReward.totalXp > 0) {
      _xp = await _storage.addXp(summary.xpReward.totalXp, userId: uid);
    }
    _streak = await _storage.recordDailyActivity(
      date: completedAt,
      userId: uid,
    );

    await _syncBadgesAndProfile(lastActiveAt: completedAt);
    notifyListeners();
    return summary;
  }

  Future<void> _syncBadgesAndProfile({DateTime? lastActiveAt}) async {
    _recomputeBadges();
    final LearnerProfile? current = activeProfile;
    if (current == null) {
      return;
    }
    final List<String> earnedIds = unlockedBadges
        .map((HeritageBadge badge) => badge.id)
        .toList(growable: false);
    final LearnerProfile updated = current.copyWith(
      totalPoints: _xp,
      earnedBadgeIds: earnedIds,
      lastActiveAt: lastActiveAt ?? _clock().toUtc(),
    );
    await _storage.upsertProfile(updated);
    _profiles = _storage.loadProfiles();
  }

  /// Updates and persists [ThemeMode], keeping any attached [ThemeController]
  /// synchronized.
  Future<void> setThemeMode(ThemeMode mode) async {
    _themeMode = mode;
    await _storage.saveThemeMode(mode);
    if (_themeController != null) {
      await _themeController.setThemeMode(mode);
    }
    notifyListeners();
  }

  /// Updates and persists the default timed-quiz duration in seconds.
  Future<void> setTimerDurationSeconds(int seconds) async {
    await _storage.saveTimerDurationSeconds(seconds);
    _timerDurationSeconds = _storage.loadTimerDurationSeconds();
    notifyListeners();
  }

  /// Updates and persists the timed seconds-per-question setting.
  Future<void> setPerQuestionSeconds(int seconds) async {
    await _storage.savePerQuestionSeconds(seconds);
    _perQuestionSeconds = _storage.loadPerQuestionSeconds();
    notifyListeners();
  }

  /// Clears all study and quiz progress for the active learner while keeping
  /// their profile and theme settings intact.
  Future<void> resetActiveUserProgress() async {
    final String? uid = _activeUserId;
    if (uid != null) {
      await _storage.clearUserProgress(uid);
      final LearnerProfile? current = activeProfile;
      if (current != null) {
        await _storage.upsertProfile(
          current.copyWith(
            totalPoints: 0,
            earnedBadgeIds: const <String>[],
            lastActiveAt: _clock().toUtc(),
          ),
        );
        _profiles = _storage.loadProfiles();
      }
    }
    _loadActiveUserProgress();
    notifyListeners();
  }

  /// Updates and persists the timer duration for a specific [difficulty].
  Future<void> setDifficultyTimerDuration(
    QuizDifficulty difficulty,
    int seconds,
  ) async {
    final Map<QuizDifficulty, int> next =
        Map<QuizDifficulty, int>.of(_timerDurations)..[difficulty] = seconds;
    await _storage.saveTimerDurations(next);
    _timerDurations = _storage.loadTimerDurations();
    notifyListeners();
  }
}
